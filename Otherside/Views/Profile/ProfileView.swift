import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var userProfile: UserProfile

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                // Header
                HStack {
                    Text("otherside")
                        .font(ODS.Font.sacramento(30))
                        .foregroundColor(textPrimary)
                    Spacer()
                    QuantumCounterView(credits: userProfile.quantumCredits, theme: userProfile.theme)
                }
                .padding(.top, 54)
                .padding(.bottom, 20)

                // User info
                Text(userProfile.name.isEmpty ? "Evren Gezgini" : userProfile.name)
                    .font(ODS.Font.playfair(22, italic: true))
                    .foregroundColor(textPrimary)
                    .padding(.bottom, 4)

                Text(profileMeta)
                    .font(ODS.Font.inter(9, weight: .ultraLight))
                    .tracking(1)
                    .foregroundColor(accentColor.opacity(0.42))
                    .padding(.bottom, 22)

                // Stats
                HStack(spacing: 10) {
                    StatCard(value: userProfile.simulations.count, label: "Simülasyon", theme: userProfile.theme)
                    StatCard(value: userProfile.simulations.count * 5, label: "Evren Açıldı", theme: userProfile.theme)
                    StatCard(value: currentStreak, label: "Gün Serisi", theme: userProfile.theme)
                }
                .padding(.bottom, 24)

                // Tone pie chart
                if !userProfile.simulations.isEmpty {
                    ToneChartSection(profile: userProfile, theme: userProfile.theme)
                        .padding(.bottom, 24)
                }

                // Archive
                if !userProfile.simulations.isEmpty {
                    Text("Son Kararlar")
                        .font(ODS.Font.inter(8, weight: .ultraLight))
                        .tracking(2.2)
                        .foregroundColor(textTertiary)
                        .textCase(.uppercase)
                        .padding(.bottom, 10)

                    VStack(spacing: 0) {
                        ForEach(userProfile.simulations.prefix(10)) { simulation in
                            ArchiveRow(simulation: simulation, theme: userProfile.theme)
                        }
                    }
                } else {
                    EmptyArchiveView(theme: userProfile.theme)
                }

                Spacer().frame(height: 32)
            }
            .padding(.horizontal, 24)
        }
    }

    private var profileMeta: String {
        var parts: [String] = []
        if !userProfile.birthYear.isEmpty { parts.append(userProfile.birthYear) }
        if !userProfile.city.isEmpty { parts.append(userProfile.city) }
        if !userProfile.interests.isEmpty {
            parts.append(userProfile.interests.prefix(3).map { $0.rawValue }.joined(separator: ", "))
        }
        return parts.joined(separator: " · ")
    }

    private var currentStreak: Int {
        guard !userProfile.simulations.isEmpty else { return 0 }
        return min(userProfile.simulations.count, 7)
    }

    private var textPrimary: Color { userProfile.theme == .dark ? ODS.Dark.textPrimary : ODS.Light.textPrimary }
    private var textTertiary: Color { userProfile.theme == .dark ? ODS.Dark.textTertiary : ODS.Light.textTertiary }
    private var accentColor: Color { userProfile.theme == .dark ? ODS.Dark.accent : ODS.Light.accent }
}

// MARK: - Stat Card
struct StatCard: View {
    let value: Int
    let label: String
    let theme: AppTheme

    var body: some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(ODS.Font.bodoni(24))
                .foregroundColor(theme == .dark ? ODS.Dark.accentSoft : ODS.Light.accent)
            Text(label)
                .font(ODS.Font.inter(7, weight: .ultraLight))
                .tracking(0.6)
                .foregroundColor(theme == .dark ? ODS.Dark.textTertiary : ODS.Light.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: ODS.Radius.md)
                .fill(cardBg)
                .overlay(
                    RoundedRectangle(cornerRadius: ODS.Radius.md)
                        .stroke(borderColor, lineWidth: 0.5)
                )
        )
    }

    private var cardBg: Color { theme == .dark ? ODS.Dark.accent.opacity(0.05) : ODS.Light.accent.opacity(0.05) }
    private var borderColor: Color { theme == .dark ? ODS.Dark.accent.opacity(0.12) : ODS.Light.accent.opacity(0.12) }
}

// MARK: - Tone Chart Section
struct ToneChartSection: View {
    @ObservedObject var profile: UserProfile
    let theme: AppTheme

    var toneCounts: [(tone: UniverseTone, count: Int, percent: Int)] {
        let total = max(profile.simulations.compactMap { $0.selectedTone }.count, 1)
        return UniverseTone.allCases.compactMap { tone in
            let count = profile.toneCounts[tone] ?? 0
            guard count > 0 else { return nil }
            return (tone: tone, count: count, percent: Int((Double(count) / Double(total)) * 100))
        }.sorted { $0.count > $1.count }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Evren Tercihlerin")
                .font(ODS.Font.inter(8, weight: .ultraLight))
                .tracking(2.2)
                .foregroundColor(textTertiary)
                .textCase(.uppercase)
                .padding(.bottom, 14)

            HStack(alignment: .center, spacing: 16) {
                // Simple pie visual
                ZStack {
                    Circle()
                        .fill(Color.clear)
                        .frame(width: 80, height: 80)

                    ForEach(Array(buildPieSegments().enumerated()), id: \.offset) { _, segment in
                        Circle()
                            .trim(from: segment.start, to: segment.end)
                            .stroke(segment.color, lineWidth: 28)
                            .frame(width: 52, height: 52)
                            .rotationEffect(.degrees(-90))
                    }

                    Text("✦")
                        .font(.system(size: 14))
                        .foregroundColor(textTertiary)
                }

                // Legend
                VStack(alignment: .leading, spacing: 5) {
                    ForEach(toneCounts.prefix(5), id: \.tone) { item in
                        HStack(spacing: 6) {
                            Circle()
                                .fill(legendColor(for: item.tone))
                                .frame(width: 6, height: 6)
                            Text("%\(item.percent) \(item.tone.displayName)")
                                .font(ODS.Font.inter(9, weight: .ultraLight))
                                .foregroundColor(textSecondary)
                        }
                    }
                }
            }
        }
    }

    private struct PieSegment {
        let start: CGFloat
        let end: CGFloat
        let color: Color
    }

    private func buildPieSegments() -> [PieSegment] {
        var segments: [PieSegment] = []
        var current: CGFloat = 0
        let total = toneCounts.reduce(0) { $0 + $1.count }
        for item in toneCounts {
            let fraction = CGFloat(item.count) / CGFloat(max(total, 1))
            segments.append(PieSegment(start: current, end: current + fraction, color: legendColor(for: item.tone)))
            current += fraction
        }
        return segments
    }

    private func legendColor(for tone: UniverseTone) -> Color {
        switch tone {
        case .hopeful: return Color(red: 0.576, green: 0.667, blue: 1.0).opacity(0.7)
        case .melancholic: return Color(red: 0.373, green: 0.647, blue: 0.984).opacity(0.6)
        case .absurd: return Color(red: 0.459, green: 0.871, blue: 0.502).opacity(0.55)
        case .chaotic: return Color(red: 0.937, green: 0.267, blue: 0.267).opacity(0.6)
        case .realistic: return Color.white.opacity(0.25)
        }
    }

    private var textSecondary: Color { theme == .dark ? ODS.Dark.textSecondary : ODS.Light.textSecondary }
    private var textTertiary: Color { theme == .dark ? ODS.Dark.textTertiary : ODS.Light.textTertiary }
}

// MARK: - Archive Row
struct ArchiveRow: View {
    let simulation: Simulation
    let theme: AppTheme

    var body: some View {
        HStack(spacing: 10) {
            // Icon
            Text(simulation.selectedTone?.icon ?? "✦")
                .font(.system(size: 14))
                .frame(width: 34, height: 34)
                .background(
                    RoundedRectangle(cornerRadius: 9)
                        .fill(iconBg)
                        .overlay(RoundedRectangle(cornerRadius: 9).stroke(iconBorder, lineWidth: 0.5))
                )

            // Info
            VStack(alignment: .leading, spacing: 2) {
                Text(simulation.decision)
                    .font(ODS.Font.playfair(11, italic: true))
                    .foregroundColor(textSecondary)
                    .lineLimit(1)
                Text("\(simulation.formattedDate) · \(simulation.decisionType.displayName)")
                    .font(ODS.Font.inter(8, weight: .ultraLight))
                    .foregroundColor(textTertiary)
            }

            Spacer()

            // Selected tone
            if let tone = simulation.selectedTone {
                Text(tone.displayName)
                    .font(ODS.Font.bodoni(10))
                    .foregroundColor(toneColor(tone))
            }
        }
        .padding(.vertical, 10)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(dividerColor)
                .frame(height: 0.5)
        }
    }

    private func toneColor(_ tone: UniverseTone) -> Color {
        theme == .dark ? tone.darkTextColor : tone.lightTextColor
    }

    private var textSecondary: Color { theme == .dark ? ODS.Dark.textSecondary : ODS.Light.textSecondary }
    private var textTertiary: Color { theme == .dark ? ODS.Dark.textTertiary : ODS.Light.textTertiary }
    private var iconBg: Color { theme == .dark ? ODS.Dark.accent.opacity(0.07) : ODS.Light.accent.opacity(0.06) }
    private var iconBorder: Color { theme == .dark ? ODS.Dark.border : ODS.Light.border }
    private var dividerColor: Color { theme == .dark ? ODS.Dark.border : ODS.Light.border }
}

// MARK: - Empty Archive
struct EmptyArchiveView: View {
    let theme: AppTheme

    var body: some View {
        VStack(spacing: 12) {
            Text("✦")
                .font(.system(size: 32))
                .foregroundColor(textTertiary)
            Text("Henüz hiç karar simüle etmedin.")
                .font(ODS.Font.playfair(14, italic: true))
                .foregroundColor(textTertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    private var textTertiary: Color { theme == .dark ? ODS.Dark.textTertiary : ODS.Light.textTertiary }
}
