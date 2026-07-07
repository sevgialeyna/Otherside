import SwiftUI
import Combine

class UserProfile: ObservableObject {
    @Published var name: String {
        didSet { save() }
    }
    @Published var birthYear: String {
        didSet { save() }
    }
    @Published var city: String {
        didSet { save() }
    }
    @Published var interests: [Interest] {
        didSet { save() }
    }
    @Published var theme: AppTheme {
        didSet { save() }
    }
    @Published var notificationsEnabled: Bool {
        didSet { save() }
    }
    @Published var quantumCredits: Int {
        didSet { save() }
    }
    @Published var simulations: [Simulation] {
        didSet { save() }
    }

    init() {
        let defaults = UserDefaults.standard
        self.name = defaults.string(forKey: "profile_name") ?? ""
        self.birthYear = defaults.string(forKey: "profile_birth_year") ?? ""
        self.city = defaults.string(forKey: "profile_city") ?? ""
        self.theme = AppTheme(rawValue: defaults.string(forKey: "profile_theme") ?? "dark") ?? .dark
        self.notificationsEnabled = defaults.bool(forKey: "profile_notifications")
        self.quantumCredits = defaults.integer(forKey: "profile_quantum_credits") == 0
            ? 1
            : defaults.integer(forKey: "profile_quantum_credits")

        let interestRaws = defaults.stringArray(forKey: "profile_interests") ?? []
        self.interests = interestRaws.compactMap { Interest(rawValue: $0) }

        if let data = defaults.data(forKey: "profile_simulations"),
           let decoded = try? JSONDecoder().decode([Simulation].self, from: data) {
            self.simulations = decoded
        } else {
            self.simulations = []
        }
    }

    func save() {
        let defaults = UserDefaults.standard
        defaults.set(name, forKey: "profile_name")
        defaults.set(birthYear, forKey: "profile_birth_year")
        defaults.set(city, forKey: "profile_city")
        defaults.set(theme.rawValue, forKey: "profile_theme")
        defaults.set(notificationsEnabled, forKey: "profile_notifications")
        defaults.set(quantumCredits, forKey: "profile_quantum_credits")
        defaults.set(interests.map { $0.rawValue }, forKey: "profile_interests")
        if let encoded = try? JSONEncoder().encode(simulations) {
            defaults.set(encoded, forKey: "profile_simulations")
        }
    }

    func addSimulation(_ simulation: Simulation) {
        simulations.insert(simulation, at: 0)
        if simulations.count > 50 { simulations = Array(simulations.prefix(50)) }
    }

    func useQuantumCredit() -> Bool {
        guard quantumCredits > 0 else { return false }
        quantumCredits -= 1
        return true
    }

    func resetDailyCredits() {
        quantumCredits = 1
    }

    // MARK: - Analytics
    var toneCounts: [UniverseTone: Int] {
        var counts: [UniverseTone: Int] = [:]
        for sim in simulations {
            if let tone = sim.selectedTone {
                counts[tone, default: 0] += 1
            }
        }
        return counts
    }

    var dominantTone: UniverseTone? {
        toneCounts.max(by: { $0.value < $1.value })?.key
    }

    // MARK: - AI Prompt Context
    var aiContext: String {
        var parts: [String] = []
        if !birthYear.isEmpty {
            let age = (Calendar.current.component(.year, from: Date())) - (Int(birthYear) ?? 2000)
            parts.append("Kullanıcı yaklaşık \(age) yaşında")
        }
        if !city.isEmpty { parts.append("\(city)'de yaşıyor") }
        if !interests.isEmpty {
            let interestNames = interests.map { $0.rawValue }.joined(separator: ", ")
            parts.append("İlgi alanları: \(interestNames)")
        }
        if !name.isEmpty { parts.append("Adı: \(name)") }
        return parts.joined(separator: ". ")
    }
}
