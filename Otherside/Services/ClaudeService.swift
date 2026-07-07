import Foundation

struct ClaudeMessage: Codable {
    let role: String
    let content: String
}

struct ClaudeRequest: Codable {
    let model: String
    let maxTokens: Int
    let system: String
    let messages: [ClaudeMessage]

    enum CodingKeys: String, CodingKey {
        case model
        case maxTokens = "max_tokens"
        case system
        case messages
    }
}

struct ClaudeContentBlock: Codable {
    let type: String
    let text: String?
}

struct ClaudeResponse: Codable {
    let content: [ClaudeContentBlock]
}

struct UniverseResponse: Codable {
    let universes: [UniverseData]
}

struct UniverseData: Codable {
    let tone: String
    let title: String
    let teaser: String
    let body: String
    let year: String
}

enum ClaudeError: Error, LocalizedError {
    case invalidURL
    case noAPIKey
    case decodingFailed
    case networkError(Error)
    case apiError(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Geçersiz URL"
        case .noAPIKey: return "API anahtarı bulunamadı"
        case .decodingFailed: return "Yanıt çözümlenemedi"
        case .networkError(let e): return "Ağ hatası: \(e.localizedDescription)"
        case .apiError(let msg): return "API hatası: \(msg)"
        }
    }
}

class ClaudeService {
    static let shared = ClaudeService()

    // API anahtarını Info.plist veya environment'dan al
    private var apiKey: String {
        Bundle.main.infoDictionary?["CLAUDE_API_KEY"] as? String
        ?? ProcessInfo.processInfo.environment["CLAUDE_API_KEY"]
        ?? ""
    }

    private let baseURL = "https://api.anthropic.com/v1/messages"
    private let model = "claude-sonnet-4-20250514"

    private init() {}

    func generateUniverses(
        decision: String,
        decisionType: DecisionType,
        userContext: String
    ) async throws -> [Universe] {

        let systemPrompt = """
        Sen "Otherside" uygulamasının AI motorusun. Kullanıcının kararına göre 5 farklı paralel evren senaryosu üretirsin.
        Her evren farklı bir tonda olmalı: hopeful, melancholic, absurd, chaotic, realistic.
        Yanıtlar Türkçe, sinematik ve duygusal olmalı.
        Kullanıcı bağlamını hikayeye gizlice yansıt — direkt bahsetme.
        SADECE geçerli JSON döndür, başka hiçbir şey yazma.
        """

        let userPrompt = """
        Kullanıcı bilgisi: \(userContext.isEmpty ? "Bilinmiyor" : userContext)
        Karar: "\(decision)"
        Karar türü: \(decisionType == .past ? "Geçmişte verilen bir karar" : "Gelecekte verilebilecek bir karar")

        5 paralel evren yaz. Her biri 3-4 cümle, Türkçe, sinematik.

        Yanıt formatı (sadece JSON):
        {
          "universes": [
            {
              "tone": "hopeful",
              "title": "Max 5 kelime başlık",
              "teaser": "İlk 2 cümle - merak uyandıran",
              "body": "Tüm hikaye 3-4 cümle - sinematik anlatı",
              "year": "X yıl sonra"
            }
          ]
        }

        Tonlar sırasıyla: hopeful, melancholic, absurd, chaotic, realistic
        """

        guard !apiKey.isEmpty else { throw ClaudeError.noAPIKey }
        guard let url = URL(string: baseURL) else { throw ClaudeError.invalidURL }

        let request = ClaudeRequest(
            model: model,
            maxTokens: 1500,
            system: systemPrompt,
            messages: [ClaudeMessage(role: "user", content: userPrompt)]
        )

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        urlRequest.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        urlRequest.httpBody = try JSONEncoder().encode(request)

        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
            let errorText = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw ClaudeError.apiError(errorText)
        }

        let claudeResponse = try JSONDecoder().decode(ClaudeResponse.self, from: data)
        guard let text = claudeResponse.content.first(where: { $0.type == "text" })?.text else {
            throw ClaudeError.decodingFailed
        }

        let cleanText = text
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let jsonData = cleanText.data(using: .utf8) else {
            throw ClaudeError.decodingFailed
        }

        let universeResponse = try JSONDecoder().decode(UniverseResponse.self, from: jsonData)

        return universeResponse.universes.compactMap { data in
            guard let tone = UniverseTone(rawValue: data.tone) else { return nil }
            return Universe(
                tone: tone,
                title: data.title,
                teaser: data.teaser,
                fullBody: data.body,
                year: data.year
            )
        }
    }
}
