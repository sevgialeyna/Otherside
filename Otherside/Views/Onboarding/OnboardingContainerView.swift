import SwiftUI

struct OnboardingContainerView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var userProfile: UserProfile
    @State private var currentPage: Int = 0

    var body: some View {
        ZStack {
            // Background
            (userProfile.theme == .dark ? ODS.Dark.background : ODS.Light.background)
                .ignoresSafeArea()

            NebulaBackground(theme: userProfile.theme)

            if userProfile.theme == .dark {
                StarsBackground().opacity(0.6)
            }

            // Pages
            switch currentPage {
            case 0:
                OnboardingPhilosophyView(theme: userProfile.theme) {
                    withAnimation(.easeInOut(duration: 0.4)) { currentPage = 1 }
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))

            case 1:
                OnboardingProfileView(theme: userProfile.theme, profile: userProfile) {
                    withAnimation(.easeInOut(duration: 0.4)) { currentPage = 2 }
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))

            case 2:
                OnboardingThemeView(profile: userProfile) {
                    withAnimation(.easeInOut(duration: 0.4)) { currentPage = 3 }
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))

            default:
                OnboardingNotificationView(theme: userProfile.theme) {
                    appState.completeOnboarding()
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
            }
        }
        .animation(.easeInOut(duration: 0.4), value: currentPage)
    }
}

// MARK: - Page 1: Philosophy
struct OnboardingPhilosophyView: View {
    let theme: AppTheme
    let onContinue: () -> Void
    @State private var appeared = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer().frame(height: 80)

            VStack(alignment: .leading, spacing: 0) {
                Text("01 — 03")
                    .font(ODS.Font.inter(9, weight: .ultraLight))
                    .tracking(2.5)
                    .foregroundColor(textTertiary)
                    .padding(.bottom, 14)
                    .opacity(appeared ? 1 : 0)

                Text("Bir karar hayatını kaç farklı yöne ")
                    .font(ODS.Font.playfair(20, italic: true))
                    .foregroundColor(textPrimary)
                + Text("bölebilir?")
                    .font(ODS.Font.playfair(20, italic: true))
                    .foregroundColor(accentColor)

                Rectangle()
                    .fill(accentColor.opacity(0.28))
                    .frame(width: 24, height: 0.5)
                    .padding(.top, 14)

                Text("Sağa gidersen bir şey olur. Sola gidersen başka bir şey. İkisini de görmek ister misin?")
                    .font(ODS.Font.inter(12, weight: .ultraLight))
                    .foregroundColor(textSecondary)
                    .lineSpacing(6)
                    .padding(.top, 12)
                    .opacity(appeared ? 1 : 0)

                HStack(spacing: 6) {
                    ForEach(0..<3) { i in
                        Capsule()
                            .fill(i == 0 ? accentColor.opacity(0.65) : textTertiary.opacity(0.4))
                            .frame(width: i == 0 ? 16 : 5, height: 5)
                    }
                }
                .padding(.top, 22)
                .opacity(appeared ? 1 : 0)
            }
            .padding(.horizontal, 28)

            Spacer()

            Button("Devam") { onContinue() }
                .buttonStyle(PrimaryButtonStyle(theme: theme))
                .padding(.horizontal, 28)
                .padding(.bottom, 52)
                .opacity(appeared ? 1 : 0)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.7).delay(0.1)) { appeared = true }
        }
    }

    private var textPrimary: Color { theme == .dark ? ODS.Dark.textPrimary : ODS.Light.textPrimary }
    private var textSecondary: Color { theme == .dark ? ODS.Dark.textSecondary : ODS.Light.textSecondary }
    private var textTertiary: Color { theme == .dark ? ODS.Dark.textTertiary : ODS.Light.textTertiary }
    private var accentColor: Color { theme == .dark ? ODS.Dark.accentSoft : ODS.Light.accent }
}

// MARK: - Page 2: Profile
struct OnboardingProfileView: View {
    let theme: AppTheme
    @ObservedObject var profile: UserProfile
    let onContinue: () -> Void
    @State private var appeared = false
    @FocusState private var focusedField: Field?

    enum Field { case name, birthYear, city }

    var canContinue: Bool {
        !profile.name.isEmpty &&
        !profile.birthYear.isEmpty &&
        !profile.city.isEmpty &&
        profile.interests.count == 3
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: 80)

                Text("02 — 03")
                    .font(ODS.Font.inter(9, weight: .ultraLight))
                    .tracking(2.5)
                    .foregroundColor(textTertiary)
                    .padding(.bottom, 14)

                (Text("Seni biraz ").font(ODS.Font.playfair(20, italic: true))
                + Text("tanıyalım.").font(ODS.Font.playfair(20, italic: true)).foregroundColor(accentColor))
                    .foregroundColor(textPrimary)

                Rectangle()
                    .fill(accentColor.opacity(0.28))
                    .frame(width: 24, height: 0.5)
                    .padding(.vertical, 14)

                // Name
                profileField(label: "adın", placeholder: "Aleyna...", text: $profile.name, field: .name)

                // Birth Year
                profileField(label: "doğum yılın", placeholder: "1998", text: $profile.birthYear, field: .birthYear)
                    .keyboardType(.numberPad)

                // City
                profileField(label: "şehrin", placeholder: "İstanbul...", text: $profile.city, field: .city)

                // Interests
                Text("ilgi alanların (3 seç)")
                    .font(ODS.Font.inter(9, weight: .ultraLight))
                    .tracking(2)
                    .foregroundColor(textTertiary)
                    .textCase(.uppercase)
                    .padding(.top, 18)
                    .padding(.bottom, 10)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(Interest.allCases, id: \.self) { interest in
                        InterestChip(
                            interest: interest,
                            isSelected: profile.interests.contains(interest),
                            theme: theme,
                            canSelect: profile.interests.count < 3 || profile.interests.contains(interest)
                        ) {
                            toggleInterest(interest)
                        }
                    }
                }

                Button("Devam") { onContinue() }
                    .buttonStyle(PrimaryButtonStyle(theme: theme))
                    .disabled(!canContinue)
                    .opacity(canContinue ? 1 : 0.3)
                    .padding(.top, 24)
                    .padding(.bottom, 52)
            }
            .padding(.horizontal, 28)
        }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 20)
        .onAppear {
            withAnimation(.easeOut(duration: 0.7).delay(0.1)) { appeared = true }
        }
    }

    @ViewBuilder
    private func profileField(label: String, placeholder: String, text: Binding<String>, field: Field) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(ODS.Font.inter(8, weight: .ultraLight))
                .tracking(2)
                .foregroundColor(textTertiary)
                .textCase(.uppercase)

            TextField(placeholder, text: text)
                .font(ODS.Font.playfair(18, italic: true))
                .foregroundColor(textPrimary)
                .focused($focusedField, equals: field)
                .padding(.vertical, 8)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(focusedField == field ? accentColor.opacity(0.5) : borderColor)
                        .frame(height: 0.5)
                }
        }
        .padding(.bottom, 16)
    }

    private func toggleInterest(_ interest: Interest) {
        if profile.interests.contains(interest) {
            profile.interests.removeAll { $0 == interest }
        } else if profile.interests.count < 3 {
            profile.interests.append(interest)
        }
    }

    private var textPrimary: Color { theme == .dark ? ODS.Dark.textPrimary : ODS.Light.textPrimary }
    private var textSecondary: Color { theme == .dark ? ODS.Dark.textSecondary : ODS.Light.textSecondary }
    private var textTertiary: Color { theme == .dark ? ODS.Dark.textTertiary : ODS.Light.textTertiary }
    private var accentColor: Color { theme == .dark ? ODS.Dark.accentSoft : ODS.Light.accent }
    private var borderColor: Color { theme == .dark ? ODS.Dark.border : ODS.Light.border }
}

struct InterestChip: View {
    let interest: Interest
    let isSelected: Bool
    let theme: AppTheme
    let canSelect: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(interest.displayName)
                .font(ODS.Font.inter(11, weight: .ultraLight))
                .foregroundColor(isSelected ? accentColor : textSecondary.opacity(canSelect ? 1 : 0.4))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(
                    RoundedRectangle(cornerRadius: ODS.Radius.full)
                        .fill(isSelected ? accentColor.opacity(0.08) : Color.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: ODS.Radius.full)
                                .stroke(isSelected ? accentColor.opacity(0.42) : borderColor, lineWidth: 0.5)
                        )
                )
        }
        .disabled(!canSelect && !isSelected)
        .animation(.spring(response: 0.3), value: isSelected)
    }

    private var accentColor: Color { theme == .dark ? ODS.Dark.accentSoft : ODS.Light.accent }
    private var textSecondary: Color { theme == .dark ? ODS.Dark.textSecondary : ODS.Light.textSecondary }
    private var borderColor: Color { theme == .dark ? ODS.Dark.border : ODS.Light.border }
}

// MARK: - Page 3: Theme
struct OnboardingThemeView: View {
    @ObservedObject var profile: UserProfile
    let onContinue: () -> Void
    @State private var appeared = false

    var body: some View {
        ZStack {
            (profile.theme == .dark ? ODS.Dark.background : ODS.Light.background).ignoresSafeArea()
            NebulaBackground(theme: profile.theme)

            VStack(spacing: 0) {
                Spacer().frame(height: 80)

                VStack(spacing: 6) {
                    Text("temanı seç")
                        .font(ODS.Font.inter(8, weight: .ultraLight))
                        .tracking(2.2)
                        .foregroundColor(textTertiary)
                        .textCase(.uppercase)

                    Text("nasıl hissediyorsun?")
                        .font(ODS.Font.sacramento(36))
                        .foregroundColor(textPrimary)

                    Rectangle()
                        .fill(textTertiary.opacity(0.3))
                        .frame(width: 24, height: 0.5)
                        .padding(.vertical, 12)

                    Text("Her evren farklı bir ışıkta görünür.")
                        .font(ODS.Font.playfair(13, italic: true))
                        .foregroundColor(textSecondary)
                }
                .multilineTextAlignment(.center)

                // Theme cards
                HStack(spacing: 12) {
                    ThemeCard(
                        title: "Ay",
                        subtitle: "lacivert · yıldızlı",
                        icon: "🌙",
                        isSelected: profile.theme == .dark
                    ) { profile.theme = .dark }

                    ThemeCard(
                        title: "Güneş",
                        subtitle: "amber · sıcak",
                        icon: "☀️",
                        isSelected: profile.theme == .light
                    ) { profile.theme = .light }
                }
                .padding(.horizontal, 28)
                .padding(.top, 24)

                Spacer()

                Button("Devam") { onContinue() }
                    .buttonStyle(PrimaryButtonStyle(theme: profile.theme))
                    .padding(.horizontal, 28)
                    .padding(.bottom, 52)
            }
        }
        .opacity(appeared ? 1 : 0)
        .onAppear { withAnimation(.easeOut(duration: 0.7).delay(0.1)) { appeared = true } }
        .animation(.easeInOut(duration: 0.4), value: profile.theme)
    }

    private var textPrimary: Color { profile.theme == .dark ? ODS.Dark.textPrimary : ODS.Light.textPrimary }
    private var textSecondary: Color { profile.theme == .dark ? ODS.Dark.textSecondary : ODS.Light.textSecondary }
    private var textTertiary: Color { profile.theme == .dark ? ODS.Dark.textTertiary : ODS.Light.textTertiary }
}

struct ThemeCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 8, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.trailing, 2)
                } else {
                    Spacer().frame(height: 16)
                }
                Text(icon).font(.system(size: 28))
                Text(title)
                    .font(ODS.Font.bodoni(16))
                    .foregroundColor(title == "Ay" ? Color(red: 0.7, green: 0.78, blue: 1) : Color(red: 0.7, green: 0.39, blue: 0))
                Text(subtitle)
                    .font(ODS.Font.inter(9, weight: .ultraLight))
                    .foregroundColor(title == "Ay" ? Color(red: 0.55, green: 0.63, blue: 0.86).opacity(0.5) : Color(red: 0.59, green: 0.31, blue: 0).opacity(0.45))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: ODS.Radius.lg)
                    .fill(title == "Ay"
                          ? Color(red: 0.04, green: 0.06, blue: 0.16).opacity(0.9)
                          : Color(red: 1, green: 0.78, blue: 0.24).opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: ODS.Radius.lg)
                            .stroke(
                                isSelected
                                    ? (title == "Ay" ? Color(red: 0.576, green: 0.667, blue: 1).opacity(0.5) : Color(red: 0.863, green: 0.549, blue: 0.078).opacity(0.5))
                                    : (title == "Ay" ? Color(red: 0.47, green: 0.59, blue: 1).opacity(0.15) : Color(red: 0.863, green: 0.549, blue: 0.078).opacity(0.18)),
                                lineWidth: isSelected ? 1 : 0.5
                            )
                    )
            )
        }
        .animation(.spring(response: 0.35), value: isSelected)
    }
}

// MARK: - Page 4: Notification
struct OnboardingNotificationView: View {
    let theme: AppTheme
    let onContinue: () -> Void
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 0) {
                Text("🌌")
                    .font(.system(size: 56))
                    .padding(.bottom, 20)

                Text("\"Gelecekteki bir evrenden mesaj geldiğinde haberdar ol.\"")
                    .font(ODS.Font.playfair(17, italic: true))
                    .foregroundColor(textPrimary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                    .padding(.bottom, 14)

                Text("Paralel evrenlerden gelen sinyaller bazen çok güçlü olur. Kaçırmak istemezsin.")
                    .font(ODS.Font.inter(11, weight: .ultraLight))
                    .foregroundColor(textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: ODS.Radius.xl)
                    .fill(cardBg)
                    .overlay(
                        RoundedRectangle(cornerRadius: ODS.Radius.xl)
                            .stroke(borderColor, lineWidth: 0.5)
                    )
            )
            .padding(.horizontal, 28)

            Spacer()

            VStack(spacing: 10) {
                Button("İzin Ver ✦") {
                    // Request notification permission
                    UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in }
                    onContinue()
                }
                .buttonStyle(PrimaryButtonStyle(theme: theme))

                Button("Şimdi değil") { onContinue() }
                    .font(ODS.Font.bodoni(14))
                    .foregroundColor(textTertiary)
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 52)
        }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 20)
        .onAppear { withAnimation(.easeOut(duration: 0.7).delay(0.1)) { appeared = true } }
    }

    private var textPrimary: Color { theme == .dark ? ODS.Dark.textPrimary : ODS.Light.textPrimary }
    private var textSecondary: Color { theme == .dark ? ODS.Dark.textSecondary : ODS.Light.textSecondary }
    private var textTertiary: Color { theme == .dark ? ODS.Dark.textTertiary : ODS.Light.textTertiary }
    private var cardBg: Color { theme == .dark ? ODS.Dark.accent.opacity(0.05) : ODS.Light.accent.opacity(0.05) }
    private var borderColor: Color { theme == .dark ? ODS.Dark.accent.opacity(0.15) : ODS.Light.accent.opacity(0.14) }
}
