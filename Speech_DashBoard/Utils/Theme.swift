import SwiftUI

/// Centralised colour palette that matches a health-app aesthetic.
/// Extend or tweak these to fit TopSpeech's exact brand colours.
enum Theme {
    // MARK: - Primary / Accent
    static let primary      = Color(hex: "#4A90D9")   // Calm blue
    static let primaryDark  = Color(hex: "#2E6DA4")
    static let accent       = Color(hex: "#FF6B6B")   // Coral for CTAs
    static let accentWarm   = Color(hex: "#FF9F45")   // Orange for streaks

    // MARK: - Streak colours
    static let streakFire   = Color(hex: "#FF6B35")
    static let streakGold   = Color(hex: "#FFD700")
    
    // MARK: - Status
    static let success      = Color(hex: "#4CAF50")
    static let warning      = Color(hex: "#FF9800")
    static let danger       = Color(hex: "#F44336")
    static let info         = Color(hex: "#2196F3")
    
    // MARK: - Neutrals
    static let background   = Color(hex: "#F7F9FC")
    static let cardBg       = Color.white
    static let cardShadow   = Color(hex: "#000000").opacity(0.06)
    static let textPrimary  = Color(hex: "#1A1A2E")
    static let textSecondary = Color(hex: "#6B7280")
    static let divider      = Color(hex: "#E5E7EB")
    
    // MARK: - Freeze
    static let freezeBlue   = Color(hex: "#64B5F6")
}

// MARK: - Hex initialiser
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (r, g, b, a) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            red:   Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
