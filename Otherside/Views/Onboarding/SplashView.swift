import SwiftUI

struct SplashView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var userProfile: UserProfile
    @State private var logoOpacity: Double = 0
    @State private var logoOffset: CGFloat = 20
    @State private var taglineOpacity: Double = 0
    @State private var buttonsOpacity: Double = 0
    @State private var starOpacity: Double = 0

    var body: some View {
        ZStack {
            // Background
            backgroundColor
                .ignoresSafeArea()

            // Stars (dark only)
            if userProfile.theme == .dark {
                StarsBackground()
                    .opacity(starOpacity)
            }

            // Nebula blobs
            NebulaBackground(theme: userProfile.theme)

            // Content
            VStack(spacing: 0) {
                Spacer()

                // Logo group
                VStack(spacing: 6) {
                    BranchLogoMark(theme: userProfile.theme)
                        .frame(width: 64, height: 64)

                    Text("otherside")
                        .font(ODS.Font.sacramento(52))
                        .foregroundColor(textColor)

                    Text("her karar bir evren açar")
                        .font(ODS.Font.inter(10, weight: .light))
                        .tracking(3)
                        .textCase(.uppercase)
                        .foregroundColor(accentColor.opacity(0.55))
                        .opacity(taglineOpacity)
                }
                .opacity(logoOpacity)
                .offset(y: logoOffset)

                Spacer()

                // Buttons
                VStack(spacing: 8) {
                    Button("Başla") {
                        withAnimation(.easeInOut(duration: 0.4)) {
                            appState.route = .onboarding
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle(theme: userProfile.theme))

                    Button("giriş yap") {
                        withAnimation(.easeInOut(duration: 0.4)) {
                            appState.route = .onboarding
                        }
                    }
                    .buttonStyle(GhostButtonStyle(theme: userProfile.theme))
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 52)
                .opacity(buttonsOpacity)
            }
        }
        .onAppear { animate() }
    }

    private func animate() {
        withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
            logoOpacity = 1
            logoOffset = 0
            starOpacity = 1
        }
        withAnimation(.easeOut(duration: 0.6).delay(0.5)) {
            taglineOpacity = 1
        }
        withAnimation(.easeOut(duration: 0.6).delay(0.8)) {
            buttonsOpacity = 1
        }
    }

    private var backgroundColor: Color {
        userProfile.theme == .dark ? ODS.Dark.background : ODS.Light.background
    }
    private var textColor: Color {
        userProfile.theme == .dark ? ODS.Dark.textPrimary : ODS.Light.textPrimary
    }
    private var accentColor: Color {
        userProfile.theme == .dark ? ODS.Dark.accent : ODS.Light.accent
    }
}

// MARK: - Branch Logo Mark
struct BranchLogoMark: View {
    let theme: AppTheme

    var body: some View {
        Canvas { context, size in
            let cx = size.width / 2
            let cy = size.height / 2

            // Outer circle
            let outerCircle = Path(ellipseIn: CGRect(x: 2, y: 2, width: size.width - 4, height: size.height - 4))
            context.stroke(outerCircle, with: .color(accentColor.opacity(0.18)), lineWidth: 0.5)

            // Inner dashed circle
            var innerCircle = Path(ellipseIn: CGRect(x: 10, y: 10, width: size.width - 20, height: size.height - 20))
            context.stroke(innerCircle, with: .color(accentColor.opacity(0.08)), style: StrokeStyle(lineWidth: 0.5, dash: [2, 4]))

            // Main stem
            var stem = Path()
            stem.move(to: CGPoint(x: cx, y: cy * 0.35))
            stem.addLine(to: CGPoint(x: cx, y: cy))
            context.stroke(stem, with: .color(stemColor.opacity(0.55)), lineWidth: 0.8)

            // Left branch
            var leftBranch = Path()
            leftBranch.move(to: CGPoint(x: cx, y: cy))
            leftBranch.addLine(to: CGPoint(x: cx * 0.45, y: size.height * 0.82))
            context.stroke(leftBranch, with: .color(leftColor.opacity(0.8)), lineWidth: 0.8)

            // Right branch
            var rightBranch = Path()
            rightBranch.move(to: CGPoint(x: cx, y: cy))
            rightBranch.addLine(to: CGPoint(x: cx * 1.55, y: size.height * 0.82))
            context.stroke(rightBranch, with: .color(rightColor.opacity(0.65)), lineWidth: 0.8)

            // Center dot
            let centerDot = Path(ellipseIn: CGRect(x: cx - 3, y: cy - 3, width: 6, height: 6))
            context.fill(centerDot, with: .color(.white.opacity(0.9)))

            // Branch end dots
            let leftDot = Path(ellipseIn: CGRect(x: cx * 0.45 - 2.5, y: size.height * 0.82 - 2.5, width: 5, height: 5))
            context.fill(leftDot, with: .color(leftColor.opacity(0.7)))

            let rightDot = Path(ellipseIn: CGRect(x: cx * 1.55 - 2.5, y: size.height * 0.82 - 2.5, width: 5, height: 5))
            context.fill(rightDot, with: .color(rightColor.opacity(0.6)))
        }
    }

    private var accentColor: Color { theme == .dark ? ODS.Dark.accent : ODS.Light.accent }
    private var stemColor: Color { theme == .dark ? .white : ODS.Light.textPrimary }
    private var leftColor: Color { theme == .dark ? ODS.Dark.accent : ODS.Light.accent }
    private var rightColor: Color { theme == .dark ? ODS.Dark.gold : ODS.Light.gold }
}

// MARK: - Stars Background
struct StarsBackground: View {
    let stars: [(CGFloat, CGFloat, CGFloat, Double)] = (0..<30).map { _ in
        (CGFloat.random(in: 0...1),
         CGFloat.random(in: 0...1),
         CGFloat.random(in: 1...2.5),
         Double.random(in: 2...5))
    }

    var body: some View {
        GeometryReader { geo in
            ForEach(0..<stars.count, id: \.self) { i in
                let star = stars[i]
                Circle()
                    .fill(Color.white)
                    .frame(width: star.2, height: star.2)
                    .position(x: star.0 * geo.size.width, y: star.1 * geo.size.height)
                    .opacity(Double.random(in: 0.3...0.9))
            }
        }
    }
}

// MARK: - Nebula Background
struct NebulaBackground: View {
    let theme: AppTheme

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if theme == .dark {
                    // Dark nebulas
                    Circle()
                        .fill(RadialGradient(
                            colors: [Color(red: 0.31, green: 0.27, blue: 0.9).opacity(0.22), .clear],
                            center: .center, startRadius: 0, endRadius: 120
                        ))
                        .frame(width: 240, height: 240)
                        .position(x: -40, y: -60)

                    Circle()
                        .fill(RadialGradient(
                            colors: [Color(red: 0.55, green: 0.36, blue: 0.78).opacity(0.14), .clear],
                            center: .center, startRadius: 0, endRadius: 90
                        ))
                        .frame(width: 180, height: 180)
                        .position(x: geo.size.width + 40, y: geo.size.height * 0.6)
                } else {
                    // Light nebulas
                    Circle()
                        .fill(RadialGradient(
                            colors: [Color(red: 0.984, green: 0.749, blue: 0.141).opacity(0.22), .clear],
                            center: .center, startRadius: 0, endRadius: 130
                        ))
                        .frame(width: 260, height: 200)
                        .position(x: geo.size.width + 50, y: -50)
                        .blur(radius: 20)

                    Circle()
                        .fill(RadialGradient(
                            colors: [Color(red: 0.918, green: 0.345, blue: 0.047).opacity(0.1), .clear],
                            center: .center, startRadius: 0, endRadius: 100
                        ))
                        .frame(width: 200, height: 180)
                        .position(x: -40, y: geo.size.height * 0.75)
                        .blur(radius: 18)
                }
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Button Styles
struct PrimaryButtonStyle: ButtonStyle {
    let theme: AppTheme

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(ODS.Font.bodoni(22))
            .foregroundColor(theme == .dark ? .white : ODS.Light.textPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: ODS.Radius.md)
                    .fill(buttonBg)
                    .overlay(
                        RoundedRectangle(cornerRadius: ODS.Radius.md)
                            .stroke(borderColor, lineWidth: 0.5)
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
    }

    private var buttonBg: Color {
        theme == .dark
            ? ODS.Dark.accent.opacity(0.07)
            : ODS.Light.accent.opacity(0.06)
    }
    private var borderColor: Color {
        theme == .dark
            ? ODS.Dark.accent.opacity(0.3)
            : ODS.Light.accent.opacity(0.26)
    }
}

struct GhostButtonStyle: ButtonStyle {
    let theme: AppTheme

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(ODS.Font.bodoni(16))
            .foregroundColor(theme == .dark
                ? .white.opacity(0.3)
                : ODS.Light.textPrimary.opacity(0.28))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
    }
}
