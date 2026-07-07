import SwiftUI

struct UniverseCarouselView: View {
    let universes: [Universe]
    @ObservedObject var vm: SimulationViewModel
    @EnvironmentObject var userProfile: UserProfile
    @State private var currentIndex: Int = 0
    @State private var dragOffset: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("otherside")
                    .font(ODS.Font.sacramento(26))
                    .foregroundColor(textPrimary)
                Spacer()
                Button("← geri") {
                    vm.reset()
                }
                .font(ODS.Font.bodoni(13))
                .foregroundColor(textTertiary)
            }
            .padding(.horizontal, 24)
            .padding(.top, 54)

            // Decision echo
            HStack(spacing: 0) {
                Rectangle()
                    .fill(accentColor.opacity(0.18))
                    .frame(width: 1)
                Text("\"\(vm.decision)\"")
                    .font(ODS.Font.playfair(11, italic: true))
                    .foregroundColor(textTertiary)
                    .lineLimit(2)
                    .padding(.leading, 12)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 14)

            // Cards carousel
            GeometryReader { geo in
                HStack(spacing: 0) {
                    ForEach(Array(universes.enumerated()), id: \.element.id) { index, universe in
                        UniverseCard(
                            universe: universe,
                            theme: userProfile.theme,
                            index: index
                        ) {
                            vm.selectUniverse(universe)
                        }
                        .frame(width: geo.size.width)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 8)
                    }
                }
                .offset(x: -CGFloat(currentIndex) * geo.size.width + dragOffset)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            dragOffset = value.translation.width
                        }
                        .onEnded { value in
                            let threshold = geo.size.width * 0.3
                            withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                                if value.translation.width < -threshold && currentIndex < universes.count - 1 {
                                    currentIndex += 1
                                } else if value.translation.width > threshold && currentIndex > 0 {
                                    currentIndex -= 1
                                }
                                dragOffset = 0
                            }
                        }
                )
                .animation(.spring(response: 0.45, dampingFraction: 0.85), value: currentIndex)
            }

            // Nav dots
            HStack(spacing: 6) {
                ForEach(0..<universes.count, id: \.self) { i in
                    Capsule()
                        .fill(i == currentIndex ? accentColor.opacity(0.6) : textTertiary.opacity(0.3))
                        .frame(width: i == currentIndex ? 20 : 5, height: 5)
                        .animation(.spring(response: 0.3), value: currentIndex)
                        .onTapGesture {
                            withAnimation(.spring(response: 0.45)) { currentIndex = i }
                        }
                }
            }
            .padding(.vertical, 12)

            Text("kaydır · evrenler arasında geç")
                .font(ODS.Font.inter(8, weight: .ultraLight))
                .tracking(1.2)
                .foregroundColor(textTertiary.opacity(0.5))
                .padding(.bottom, 16)
        }
    }

    private var textPrimary: Color { userProfile.theme == .dark ? ODS.Dark.textPrimary : ODS.Light.textPrimary }
    private var textTertiary: Color { userProfile.theme == .dark ? ODS.Dark.textTertiary : ODS.Light.textTertiary }
    private var accentColor: Color { userProfile.theme == .dark ? ODS.Dark.accent : ODS.Light.accent }
}

// MARK: - Universe Card
struct UniverseCard: View {
    let universe: Universe
    let theme: AppTheme
    let index: Int
    let onEnter: () -> Void

    @State private var appeared = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Tone header
            HStack(spacing: 8) {
                Text(universe.tone.icon)
                    .font(.system(size: 20))
                Text(universe.tone.displayName + " Evren")
                    .font(ODS.Font.inter(8, weight: .ultraLight))
                    .tracking(1.8)
                    .foregroundColor(textColor.opacity(0.5))
                    .textCase(.uppercase)
            }

            // Title
            Text(universe.title)
                .font(ODS.Font.bodoni(20))
                .foregroundColor(textColor)
                .lineLimit(2)

            // Teaser (first 2 sentences)
            Text(universe.teaser)
                .font(ODS.Font.playfair(11.5, italic: true))
                .foregroundColor(textColor.opacity(0.75))
                .lineSpacing(5)
                .lineLimit(4)
                .frame(maxWidth: .infinity, alignment: .leading)

            Spacer()

            // Year
            Text(universe.year)
                .font(ODS.Font.inter(8, weight: .ultraLight))
                .tracking(1.5)
                .foregroundColor(textColor.opacity(0.3))
                .textCase(.uppercase)

            // Enter button
            Button {
                onEnter()
            } label: {
                Text("İçeri Adım At →")
                    .font(ODS.Font.bodoni(15))
                    .foregroundColor(textColor)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: ODS.Radius.md)
                            .stroke(textColor.opacity(0.3), lineWidth: 0.5)
                    )
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: ODS.Radius.xl)
                .fill(cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: ODS.Radius.xl)
                        .stroke(cardBorder, lineWidth: 0.5)
                )
        )
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 24)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(Double(index) * 0.08)) {
                appeared = true
            }
        }
    }

    private var textColor: Color {
        theme == .dark ? universe.tone.darkTextColor : universe.tone.lightTextColor
    }
    private var cardBackground: Color {
        theme == .dark ? universe.tone.darkCardBackground : universe.tone.lightCardBackground
    }
    private var cardBorder: Color {
        theme == .dark ? universe.tone.darkCardBorder : universe.tone.darkCardBorder.opacity(0.5)
    }
}
