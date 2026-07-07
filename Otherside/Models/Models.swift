import SwiftUI

// MARK: - Theme
enum AppTheme: String, CaseIterable {
    case dark = "dark"
    case light = "light"
}

// MARK: - Universe Tone
enum UniverseTone: String, CaseIterable, Codable {
    case hopeful = "hopeful"
    case melancholic = "melancholic"
    case absurd = "absurd"
    case chaotic = "chaotic"
    case realistic = "realistic"

    var displayName: String {
        switch self {
        case .hopeful: return "Umutlu"
        case .melancholic: return "Melankolik"
        case .absurd: return "Absürt"
        case .chaotic: return "Kaotik"
        case .realistic: return "Gerçekçi"
        }
    }

    var icon: String {
        switch self {
        case .hopeful: return "🌟"
        case .melancholic: return "🌧️"
        case .absurd: return "🎲"
        case .chaotic: return "🌀"
        case .realistic: return "💡"
        }
    }

    var loadingMessage: String {
        switch self {
        case .hopeful: return "Umutlu evren aranıyor..."
        case .melancholic: return "Melankolik dalga hesaplanıyor..."
        case .absurd: return "Absürt olasılıklar yükleniyor..."
        case .chaotic: return "Kaotik zaman çizgisi taranıyor..."
        case .realistic: return "Gerçekçi senaryo oluşturuluyor..."
        }
    }

    // Dark theme colors
    var darkCardBackground: Color {
        switch self {
        case .hopeful: return Color(red: 0.31, green: 0.27, blue: 0.9).opacity(0.1)
        case .melancholic: return Color(red: 0.05, green: 0.12, blue: 0.35).opacity(0.18)
        case .absurd: return Color(red: 0.02, green: 0.16, blue: 0.08).opacity(0.22)
        case .chaotic: return Color(red: 0.39, green: 0.08, blue: 0.08).opacity(0.2)
        case .realistic: return Color(red: 0.1, green: 0.1, blue: 0.1).opacity(0.5)
        }
    }

    var darkCardBorder: Color {
        switch self {
        case .hopeful: return Color(red: 0.39, green: 0.4, blue: 0.95).opacity(0.22)
        case .melancholic: return Color(red: 0.23, green: 0.51, blue: 0.96).opacity(0.18)
        case .absurd: return Color(red: 0.13, green: 0.77, blue: 0.37).opacity(0.14)
        case .chaotic: return Color(red: 0.94, green: 0.27, blue: 0.27).opacity(0.15)
        case .realistic: return Color.white.opacity(0.08)
        }
    }

    var darkTextColor: Color {
        switch self {
        case .hopeful: return Color(red: 0.78, green: 0.82, blue: 1.0)
        case .melancholic: return Color(red: 0.75, green: 0.86, blue: 1.0)
        case .absurd: return Color(red: 0.73, green: 0.97, blue: 0.82)
        case .chaotic: return Color(red: 1.0, green: 0.8, blue: 0.8)
        case .realistic: return Color.white.opacity(0.7)
        }
    }

    // Light theme colors
    var lightCardBackground: Color {
        switch self {
        case .hopeful: return Color(red: 0.996, green: 0.953, blue: 0.78).opacity(0.7)
        case .melancholic: return Color(red: 0.859, green: 0.918, blue: 0.996).opacity(0.6)
        case .absurd: return Color(red: 0.863, green: 0.988, blue: 0.906).opacity(0.6)
        case .chaotic: return Color(red: 0.996, green: 0.886, blue: 0.886).opacity(0.6)
        case .realistic: return Color(red: 0.953, green: 0.957, blue: 0.965).opacity(0.8)
        }
    }

    var lightTextColor: Color {
        switch self {
        case .hopeful: return Color(red: 0.573, green: 0.251, blue: 0.055)
        case .melancholic: return Color(red: 0.118, green: 0.227, blue: 0.373)
        case .absurd: return Color(red: 0.082, green: 0.325, blue: 0.173)
        case .chaotic: return Color(red: 0.498, green: 0.114, blue: 0.114)
        case .realistic: return Color(red: 0.216, green: 0.255, blue: 0.318)
        }
    }
}

// MARK: - Decision Type
enum DecisionType: String, CaseIterable {
    case past = "past"
    case future = "future"

    var displayName: String {
        switch self {
        case .past: return "Geçmiş"
        case .future: return "Gelecek"
        }
    }
}

// MARK: - Universe
struct Universe: Identifiable, Codable {
    var id = UUID()
    let tone: UniverseTone
    let title: String
    let teaser: String
    let fullBody: String
    let year: String
}

// MARK: - Simulation
struct Simulation: Identifiable, Codable {
    var id = UUID()
    let decision: String
    let decisionType: DecisionType
    let universes: [Universe]
    let selectedTone: UniverseTone?
    let createdAt: Date

    var formattedDate: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.unitsStyle = .short
        return formatter.localizedString(for: createdAt, relativeTo: Date())
    }
}

// MARK: - Interest
enum Interest: String, CaseIterable {
    case career = "Kariyer"
    case art = "Sanat"
    case adventure = "Macera"
    case love = "Aşk"
    case health = "Sağlık"
    case money = "Para"
    case knowledge = "Bilgi"
    case world = "Dünya"

    var emoji: String {
        switch self {
        case .career: return "🚀"
        case .art: return "🎨"
        case .adventure: return "🗺️"
        case .love: return "❤️"
        case .health: return "🌿"
        case .money: return "💰"
        case .knowledge: return "📚"
        case .world: return "🌍"
        }
    }

    var displayName: String { "\(emoji) \(rawValue)" }
}
