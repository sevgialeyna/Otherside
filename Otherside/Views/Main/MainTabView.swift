import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var userProfile: UserProfile
    @StateObject private var simulationVM = SimulationViewModel()
    @State private var selectedTab: Int = 0

    var body: some View {
        ZStack {
            // Background
            (userProfile.theme == .dark ? ODS.Dark.background : ODS.Light.background)
                .ignoresSafeArea()

            NebulaBackground(theme: userProfile.theme)

            if userProfile.theme == .dark {
                StarsBackground().opacity(0.5)
            }

            // Content
            VStack(spacing: 0) {
                Group {
                    if selectedTab == 0 {
                        DecisionInputView(vm: simulationVM)
                            .transition(.opacity)
                    } else {
                        ProfileView()
                            .transition(.opacity)
                    }
                }
                .animation(.easeInOut(duration: 0.25), value: selectedTab)

                // Tab Bar
                CustomTabBar(selectedTab: $selectedTab, theme: userProfile.theme)
            }
        }
        .environmentObject(simulationVM)
    }
}

// MARK: - Custom Tab Bar
struct CustomTabBar: View {
    @Binding var selectedTab: Int
    let theme: AppTheme

    var body: some View {
        HStack {
            tabItem(icon: "✦", label: "Karar", index: 0)
            tabItem(icon: "◎", label: "Profil", index: 1)
        }
        .padding(.top, 8)
        .padding(.bottom, 24)
        .background(
            (theme == .dark ? ODS.Dark.tabBg : ODS.Light.tabBg)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(theme == .dark ? ODS.Dark.border : ODS.Light.border)
                        .frame(height: 0.5)
                }
        )
    }

    @ViewBuilder
    private func tabItem(icon: String, label: String, index: Int) -> some View {
        Button {
            withAnimation(.spring(response: 0.3)) { selectedTab = index }
        } label: {
            VStack(spacing: 3) {
                Text(icon)
                    .font(.system(size: 18))
                Text(label)
                    .font(ODS.Font.inter(9, weight: .ultraLight))
                    .tracking(0.8)
                    .foregroundColor(selectedTab == index ? accentColor : textTertiary)
            }
            .frame(maxWidth: .infinity)
            .opacity(selectedTab == index ? 1 : 0.32)
        }
        .animation(.spring(response: 0.3), value: selectedTab)
    }

    private var accentColor: Color { theme == .dark ? ODS.Dark.accentSoft : ODS.Light.accent }
    private var textTertiary: Color { theme == .dark ? ODS.Dark.textTertiary : ODS.Light.textTertiary }
}

// MARK: - Decision Input View
struct DecisionInputView: View {
    @ObservedObject var vm: SimulationViewModel
    @EnvironmentObject var userProfile: UserProfile
    @FocusState private var inputFocused: Bool

    var body: some View {
        ZStack {
            switch vm.simulationState {
            case .idle, .error:
                inputView
                    .transition(.opacity)

            case .loading:
                PortalLoadingView(vm: vm, theme: userProfile.theme)
                    .transition(.opacity)

            case .success(let universes):
                UniverseCarouselView(universes: universes, vm: vm)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: stateKey)
        // Detail overlay
        .overlay {
            if vm.showDetail, let universe = vm.selectedUniverse {
                UniverseDetailView(universe: universe, vm: vm)
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.96).combined(with: .opacity),
                        removal: .scale(scale: 0.96).combined(with: .opacity)
                    ))
            }
        }
    }

    private var stateKey: Int {
        switch vm.simulationState {
        case .idle: return 0
        case .loading: return 1
        case .success: return 2
        case .error: return 3
        }
    }

    @ViewBuilder
    private var inputView: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("otherside")
                    .font(ODS.Font.sacramento(32))
                    .foregroundColor(textPrimary)

                Spacer()

                // Quantum counter
                QuantumCounterView(credits: userProfile.quantumCredits, theme: userProfile.theme)
            }
            .padding(.horizontal, 24)
            .padding(.top, 54)
            .padding(.bottom, 28)

            Spacer()

            // Input area
            VStack(alignment: .leading, spacing: 0) {
                Text("kararını yaz")
                    .font(ODS.Font.inter(9, weight: .ultraLight))
                    .tracking(2.2)
                    .foregroundColor(textTertiary)
                    .textCase(.uppercase)
                    .padding(.bottom, 12)

                TextEditor(text: $vm.decision)
                    .font(ODS.Font.playfair(20, italic: true))
                    .foregroundColor(textPrimary)
                    .focused($inputFocused)
                    .frame(minHeight: 90, maxHeight: 120)
                    .scrollContentBackground(.hidden)
                    .background(Color.clear)
                    .overlay(alignment: .topLeading) {
                        if vm.decision.isEmpty {
                            Text("O teklifi reddettim...")
                                .font(ODS.Font.playfair(20, italic: true))
                                .foregroundColor(textTertiary.opacity(0.5))
                                .allowsHitTesting(false)
                                .padding(.top, 8)
                        }
                    }

                Rectangle()
                    .fill(dividerColor)
                    .frame(height: 0.5)
                    .padding(.vertical, 18)

                // Decision type chips
                Text("ne tür bir karar?")
                    .font(ODS.Font.inter(9, weight: .ultraLight))
                    .tracking(2.2)
                    .foregroundColor(textTertiary)
                    .textCase(.uppercase)
                    .padding(.bottom, 10)

                HStack(spacing: 10) {
                    ForEach(DecisionType.allCases, id: \.self) { type in
                        DecisionTypeChip(
                            type: type,
                            isSelected: vm.decisionType == type,
                            theme: userProfile.theme
                        ) {
                            withAnimation(.spring(response: 0.3)) {
                                vm.decisionType = type
                            }
                        }
                    }
                    Spacer()
                }
            }
            .padding(.horizontal, 24)

            Spacer()

            // Error message
            if case .error(let msg) = vm.simulationState {
                Text(msg)
                    .font(ODS.Font.inter(11, weight: .light))
                    .foregroundColor(.red.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 8)
            }

            // Simulate button
            Button {
                inputFocused = false
                Task { await vm.simulate(userProfile: userProfile) }
            } label: {
                Text("Evrenleri Simüle Et")
                    .font(ODS.Font.bodoni(20))
                    .foregroundColor(textPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: ODS.Radius.lg)
                            .fill(buttonBg)
                            .overlay(
                                RoundedRectangle(cornerRadius: ODS.Radius.lg)
                                    .stroke(buttonBorder, lineWidth: 0.5)
                            )
                    )
            }
            .disabled(!vm.canSimulate)
            .opacity(vm.canSimulate ? 1 : 0.28)
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
    }

    private var textPrimary: Color { userProfile.theme == .dark ? ODS.Dark.textPrimary : ODS.Light.textPrimary }
    private var textTertiary: Color { userProfile.theme == .dark ? ODS.Dark.textTertiary : ODS.Light.textTertiary }
    private var dividerColor: Color { userProfile.theme == .dark ? ODS.Dark.border : ODS.Light.border }
    private var buttonBg: Color { userProfile.theme == .dark ? ODS.Dark.accent.opacity(0.07) : ODS.Light.accent.opacity(0.06) }
    private var buttonBorder: Color { userProfile.theme == .dark ? ODS.Dark.borderAccent : ODS.Light.borderAccent }
}

// MARK: - Quantum Counter
struct QuantumCounterView: View {
    let credits: Int
    let theme: AppTheme

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(dotColor)
                .frame(width: 5, height: 5)
            Text("\(credits) Kuantum Geçiş Hakkı")
                .font(ODS.Font.inter(9, weight: .ultraLight))
                .tracking(0.5)
                .foregroundColor(textColor)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            Capsule()
                .fill(bgColor)
                .overlay(Capsule().stroke(borderColor, lineWidth: 0.5))
        )
    }

    private var dotColor: Color { theme == .dark ? ODS.Dark.accent : ODS.Light.accentSoft }
    private var textColor: Color { theme == .dark ? ODS.Dark.accent.opacity(0.7) : ODS.Light.accent.opacity(0.7) }
    private var bgColor: Color { theme == .dark ? ODS.Dark.accent.opacity(0.07) : ODS.Light.accent.opacity(0.06) }
    private var borderColor: Color { theme == .dark ? ODS.Dark.accent.opacity(0.2) : ODS.Light.accent.opacity(0.18) }
}

// MARK: - Decision Type Chip
struct DecisionTypeChip: View {
    let type: DecisionType
    let isSelected: Bool
    let theme: AppTheme
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(type.displayName)
                .font(ODS.Font.inter(10, weight: .ultraLight))
                .tracking(0.5)
                .foregroundColor(isSelected ? accentColor : textMuted)
                .padding(.horizontal, 16)
                .padding(.vertical, 7)
                .background(
                    Capsule()
                        .fill(isSelected ? accentColor.opacity(0.06) : Color.clear)
                        .overlay(
                            Capsule()
                                .stroke(isSelected ? accentColor.opacity(0.4) : borderColor, lineWidth: 0.5)
                        )
                )
        }
        .animation(.spring(response: 0.3), value: isSelected)
    }

    private var accentColor: Color { theme == .dark ? ODS.Dark.accentSoft : ODS.Light.accent }
    private var textMuted: Color { theme == .dark ? ODS.Dark.textTertiary : ODS.Light.textTertiary }
    private var borderColor: Color { theme == .dark ? ODS.Dark.border : ODS.Light.border }
}
