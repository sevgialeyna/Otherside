import SwiftUI

struct UniverseDetailView: View {
    let universe: Universe
    @ObservedObject var vm: SimulationViewModel
    @EnvironmentObject var userProfile: UserProfile
    @State private var appeared = false
    @State private var showShareSheet = false
    @State private var showButterflyAlert = false

    var body: some View {
        ZStack {
            // Background
            (userProfile.theme == .dark ? ODS.Dark.background : ODS.Light.background)
                .ignoresSafeArea()

            // Tone-colored blob
            Circle()
                .fill(
                    RadialGradient(
                        colors: [blobColor, .clear],
                        center: .center, startRadius: 0, endRadius: 180
                    )
                )
                .frame(width: 360, height: 360)
                .position(x: 80, y: -60)
                .blur(radius: 30)

            if userProfile.theme == .dark {
                StarsBackground().opacity(0.4)
            }

            VStack(spacing: 0) {
                // Scrollable content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Back button
                        Button("← geri") {
                            withAnimation(.spring(response: 0.4)) { vm.showDetail = false }
                        }
                        .font(ODS.Font.bodoni(14))
                        .foregroundColor(textTertiary)
                        .padding(.top, 60)
                        .padding(.bottom, 16)

                        // Tone
                        HStack(spacing: 8) {
                            Text(universe.tone.icon)
                                .font(.system(size: 16))
                            Text(universe.tone.displayName + " Evren")
                                .font(ODS.Font.inter(8, weight: .ultraLight))
                                .tracking(2)
                                .foregroundColor(textTertiary)
                                .textCase(.uppercase)
                        }
                        .padding(.bottom, 10)

                        // Title
                        Text(universe.title)
                            .font(ODS.Font.bodoni(28))
                            .foregroundColor(textPrimary)
                            .lineSpacing(4)
                            .padding(.bottom, 24)

                        // Body — sinematik, book-like
                        Text(universe.fullBody)
                            .font(ODS.Font.playfair(15, italic: true))
                            .foregroundColor(textSecondary)
                            .lineSpacing(10)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        // Year
                        Text(universe.year)
                            .font(ODS.Font.inter(9, weight: .ultraLight))
                            .tracking(2)
                            .foregroundColor(textTertiary)
                            .textCase(.uppercase)
                            .padding(.top, 28)
                            .padding(.bottom, 40)
                    }
                    .padding(.horizontal, 28)
                }

                // Bottom action bar
                HStack(spacing: 8) {
                    // Butterfly (Premium)
                    Button {
                        showButterflyAlert = true
                    } label: {
                        HStack(spacing: 4) {
                            Text("🦋")
                                .font(.system(size: 13))
                            VStack(alignment: .leading, spacing: 1) {
                                Text("Kelebek Etkisi")
                                    .font(ODS.Font.inter(8, weight: .light))
                                Text("PRO")
                                    .font(ODS.Font.inter(6, weight: .ultraLight))
                                    .tracking(1)
                                    .foregroundColor(.yellow.opacity(0.7))
                            }
                        }
                        .foregroundColor(.yellow.opacity(0.85))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: ODS.Radius.md)
                                .stroke(Color.yellow.opacity(0.28), lineWidth: 0.5)
                        )
                    }

                    // Share
                    Button {
                        showShareSheet = true
                    } label: {
                        HStack(spacing: 4) {
                            Text("📤")
                                .font(.system(size: 13))
                            Text("Paylaş")
                                .font(ODS.Font.inter(9, weight: .light))
                        }
                        .foregroundColor(accentColor)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: ODS.Radius.md)
                                .stroke(accentColor.opacity(0.28), lineWidth: 0.5)
                        )
                    }

                    // Back
                    Button {
                        withAnimation(.spring(response: 0.4)) { vm.showDetail = false }
                    } label: {
                        Text("← Geri")
                            .font(ODS.Font.bodoni(13))
                            .foregroundColor(textTertiary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: ODS.Radius.md)
                                    .stroke(textTertiary.opacity(0.2), lineWidth: 0.5)
                            )
                    }
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 14)
                .background(
                    (userProfile.theme == .dark ? ODS.Dark.tabBg : ODS.Light.tabBg)
                        .overlay(alignment: .top) {
                            Rectangle()
                                .fill(userProfile.theme == .dark ? ODS.Dark.border : ODS.Light.border)
                                .frame(height: 0.5)
                        }
                )
                .padding(.bottom, 20)
            }
        }
        .opacity(appeared ? 1 : 0)
        .onAppear { withAnimation(.easeOut(duration: 0.4)) { appeared = true } }
        .alert("🦋 Kelebek Etkisi", isPresented: $showButterflyAlert) {
            Button("Premium'a Geç") {}
            Button("Kapat", role: .cancel) {}
        } message: {
            Text("Bu özellik Premium üyeler için! Bu kararın 10 yıl sonrasını görmek ister misin?")
        }
        .sheet(isPresented: $showShareSheet) {
            ShareActivityView(universe: universe)
        }
    }

    private var textPrimary: Color { userProfile.theme == .dark ? ODS.Dark.textPrimary : ODS.Light.textPrimary }
    private var textSecondary: Color { userProfile.theme == .dark ? ODS.Dark.textSecondary : ODS.Light.textSecondary }
    private var textTertiary: Color { userProfile.theme == .dark ? ODS.Dark.textTertiary : ODS.Light.textTertiary }
    private var accentColor: Color { userProfile.theme == .dark ? ODS.Dark.accentSoft : ODS.Light.accent }
    private var blobColor: Color {
        userProfile.theme == .dark
            ? universe.tone.darkCardBackground
            : universe.tone.lightCardBackground.opacity(0.5)
    }
}

// MARK: - Share Activity View
struct ShareActivityView: UIViewControllerRepresentable {
    let universe: Universe

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let text = """
        \(universe.tone.icon) \(universe.tone.displayName) Evren
        
        "\(universe.title)"
        
        \(universe.teaser)
        
        — otherside ✦
        her karar bir evren açar
        """

        let controller = UIActivityViewController(
            activityItems: [text],
            applicationActivities: nil
        )
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
