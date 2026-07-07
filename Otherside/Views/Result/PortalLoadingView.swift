import SwiftUI

struct PortalLoadingView: View {
    @ObservedObject var vm: SimulationViewModel
    let theme: AppTheme
    @State private var coreScale: CGFloat = 0
    @State private var ringScales: [CGFloat] = [0, 0, 0, 0]
    @State private var particleOpacity: Double = 0

    var loadedTones: [UniverseTone] {
        if case .loading(let tones) = vm.simulationState { return tones }
        return []
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Portal rings
            ZStack {
                ForEach(0..<4, id: \.self) { i in
                    let sizes: [CGFloat] = [60, 110, 170, 240]
                    let opacities: [Double] = [0.55, 0.38, 0.22, 0.1]
                    Circle()
                        .stroke(accentColor.opacity(opacities[i]), lineWidth: 0.5)
                        .frame(width: sizes[i], height: sizes[i])
                        .scaleEffect(ringScales[i])
                }

                // Spinning ring
                Circle()
                    .stroke(accentColor.opacity(0.22), style: StrokeStyle(lineWidth: 0.5, dash: [3, 5]))
                    .frame(width: 90, height: 90)
                    .rotationEffect(.degrees(particleOpacity * 360))
                    .animation(.linear(duration: 3).repeatForever(autoreverses: false), value: particleOpacity)

                // Core glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [accentColor.opacity(0.8), accentColor.opacity(0.3), .clear],
                            center: .center, startRadius: 0, endRadius: 28
                        )
                    )
                    .frame(width: 48, height: 48)
                    .scaleEffect(coreScale)
            }
            .frame(height: 260)

            Spacer()

            // Loading icons list
            VStack(spacing: 0) {
                Text("paralel evrenler taranıyor")
                    .font(ODS.Font.inter(8, weight: .ultraLight))
                    .tracking(2.2)
                    .foregroundColor(accentColor.opacity(0.45))
                    .textCase(.uppercase)
                    .padding(.bottom, 14)

                VStack(spacing: 6) {
                    ForEach(UniverseTone.allCases, id: \.self) { tone in
                        LoadingIconRow(
                            tone: tone,
                            isLit: loadedTones.contains(tone),
                            theme: theme
                        )
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 60)
        }
        .onAppear { animateIn() }
    }

    private func animateIn() {
        // Rings open up one by one
        for i in 0..<4 {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(Double(i) * 0.08)) {
                ringScales[i] = 1
            }
        }
        withAnimation(.spring(response: 0.5).delay(0.1)) {
            coreScale = 1
        }
        withAnimation(.linear(duration: 3).repeatForever(autoreverses: false).delay(0.2)) {
            particleOpacity = 1
        }
    }

    private var accentColor: Color { theme == .dark ? ODS.Dark.accent : ODS.Light.accent }
}

struct LoadingIconRow: View {
    let tone: UniverseTone
    let isLit: Bool
    let theme: AppTheme

    var body: some View {
        HStack(spacing: 10) {
            Text(tone.icon)
                .font(.system(size: 16))
                .frame(width: 24)

            Text(tone.loadingMessage)
                .font(ODS.Font.playfair(11, italic: true))
                .foregroundColor(isLit ? textColor : textColor.opacity(0.3))

            Spacer()

            if isLit {
                Image(systemName: "checkmark")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(accentColor.opacity(0.6))
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: ODS.Radius.sm)
                .fill(isLit ? accentColor.opacity(0.06) : rowBg)
                .overlay(
                    RoundedRectangle(cornerRadius: ODS.Radius.sm)
                        .stroke(isLit ? accentColor.opacity(0.16) : borderColor, lineWidth: 0.5)
                )
        )
        .opacity(isLit ? 1 : 0.22)
        .animation(.spring(response: 0.4), value: isLit)
    }

    private var accentColor: Color { theme == .dark ? ODS.Dark.accent : ODS.Light.accent }
    private var textColor: Color { theme == .dark ? ODS.Dark.textSecondary : ODS.Light.textSecondary }
    private var rowBg: Color { theme == .dark ? Color.white.opacity(0.02) : ODS.Light.cardBg }
    private var borderColor: Color { theme == .dark ? ODS.Dark.border : ODS.Light.border }
}
