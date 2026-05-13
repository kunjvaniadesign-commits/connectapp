import SwiftUI

// MARK: - Connect Brand Colors
extension Color {
    static let connectPink       = Color(hex: "#E91E63")
    static let connectPinkLight  = Color(hex: "#F8BBD9")
    static let connectOrange     = Color(hex: "#FF9800")
    static let connectPurple     = Color(hex: "#9C27B0")
    static let connectIndigo     = Color(hex: "#3F51B5")
    static let connectTextPrimary   = Color(hex: "#2D1B1E")
    static let connectTextSecondary = Color(hex: "#8B6B71")
    static let connectWarmBg     = Color(hex: "#FEF7F4")
    static let connectCardBg     = Color(hex: "#FFFFFF")
    static let connectPinkLighter = Color(hex: "#FCE4EC")

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Gradient Presets
extension LinearGradient {
    static let connectPinkToPurple = LinearGradient(
        colors: [.connectPink, .connectPurple],
        startPoint: .leading, endPoint: .trailing
    )
    static let connectPinkToRed = LinearGradient(
        colors: [.connectPink, Color(hex: "#EF5350")],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let connectPurpleToIndigo = LinearGradient(
        colors: [.connectPurple, .connectIndigo],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let connectOrangeToYellow = LinearGradient(
        colors: [.connectOrange, Color(hex: "#FDD835")],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let connectWarmSplash = LinearGradient(
        colors: [Color(hex: "#FCE4EC"), Color(hex: "#F3E5F5"), Color(hex: "#FFF3E0")],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let connectGreenToEmerald = LinearGradient(
        colors: [Color(hex: "#66BB6A"), Color(hex: "#26A69A")],
        startPoint: .leading, endPoint: .trailing
    )
    static let connectPinkToOrange = LinearGradient(
        colors: [Color(hex: "#F48FB1"), Color(hex: "#FFCC80")],
        startPoint: .leading, endPoint: .trailing
    )
}
