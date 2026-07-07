import SwiftUI

// MARK: - Design Tokens
struct ODS { // Otherside Design System

    // MARK: Fonts
    struct Font {
        static func sacramento(_ size: CGFloat) -> SwiftUI.Font {
            .custom("Sacramento", size: size)
        }
        static func bodoni(_ size: CGFloat, style: SwiftUI.Font.Weight = .regular) -> SwiftUI.Font {
            .custom("BodoniModa-Italic", size: size)
        }
        static func playfair(_ size: CGFloat, italic: Bool = false) -> SwiftUI.Font {
            italic
                ? .custom("PlayfairDisplay-Italic", size: size)
                : .custom("PlayfairDisplay-Regular", size: size)
        }
        static func inter(_ size: CGFloat, weight: SwiftUI.Font.Weight = .regular) -> SwiftUI.Font {
            .system(size: size, weight: weight, design: .default)
        }
    }

    // MARK: Dark Colors
    struct Dark {
        static let background = Color(red: 0.016, green: 0.024, blue: 0.055)
        static let backgroundMid = Color(red: 0.031, green: 0.047, blue: 0.094)
        static let accent = Color(red: 0.576, green: 0.667, blue: 1.0)        // #93AAFF
        static let accentSoft = Color(red: 0.780, green: 0.824, blue: 1.0)    // #C7D2FE
        static let gold = Color(red: 0.984, green: 0.749, blue: 0.141)        // #FBBF24
        static let textPrimary = Color.white
        static let textSecondary = Color.white.opacity(0.55)
        static let textTertiary = Color.white.opacity(0.22)
        static let border = Color.white.opacity(0.08)
        static let borderAccent = Color(red: 0.576, green: 0.667, blue: 1.0).opacity(0.28)
        static let cardBg = Color.white.opacity(0.04)
        static let tabBg = Color(red: 0.016, green: 0.024, blue: 0.055).opacity(0.95)
    }

    // MARK: Light Colors
    struct Light {
        static let background = Color(red: 0.996, green: 0.973, blue: 0.91)   // #FEF8E8
        static let backgroundParchment = Color(red: 0.973, green: 0.941, blue: 0.859) // #F8F0DB
        static let accent = Color(red: 0.706, green: 0.392, blue: 0.0)        // #B46300
        static let accentSoft = Color(red: 0.863, green: 0.549, blue: 0.078)  // #DC8C14
        static let gold = Color(red: 0.851, green: 0.522, blue: 0.043)        // #D98507
        static let textPrimary = Color(red: 0.361, green: 0.176, blue: 0.0)   // #5C2D00
        static let textSecondary = Color(red: 0.361, green: 0.176, blue: 0.0).opacity(0.6)
        static let textTertiary = Color(red: 0.361, green: 0.176, blue: 0.0).opacity(0.25)
        static let border = Color(red: 0.361, green: 0.176, blue: 0.0).opacity(0.08)
        static let borderAccent = Color(red: 0.706, green: 0.392, blue: 0.0).opacity(0.26)
        static let cardBg = Color(red: 0.361, green: 0.176, blue: 0.0).opacity(0.04)
        static let tabBg = Color(red: 0.996, green: 0.973, blue: 0.91).opacity(0.95)
    }

    // MARK: Spacing
    struct Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }

    // MARK: Corner Radius
    struct Radius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 22
        static let full: CGFloat = 100
    }
}

// MARK: - View Extensions
extension View {
    func theme(_ theme: AppTheme) -> some View {
        self.preferredColorScheme(theme == .dark ? .dark : .light)
    }
}

// MARK: - Color Helpers
extension Color {
    static func dynamicColor(dark: Color, light: Color, theme: AppTheme) -> Color {
        theme == .dark ? dark : light
    }
}
