import SwiftUI

// MARK: - Font Styles
extension Font {
    static let connectLargeHeading  = Font.system(size: 28, weight: .semibold, design: .rounded)
    static let connectHeading       = Font.system(size: 22, weight: .semibold, design: .rounded)
    static let connectSubheading    = Font.system(size: 18, weight: .medium,   design: .rounded)
    static let connectBody          = Font.system(size: 14, weight: .regular,  design: .rounded)
    static let connectBodyMedium    = Font.system(size: 14, weight: .medium,   design: .rounded)
    static let connectCaption       = Font.system(size: 12, weight: .regular,  design: .rounded)
    static let connectButton        = Font.system(size: 16, weight: .semibold, design: .rounded)
    static let connectButtonSmall   = Font.system(size: 14, weight: .medium,   design: .rounded)
}

// MARK: - View Modifiers
struct ConnectCardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.connectCardBg)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

struct ConnectPrimaryButton: ViewModifier {
    var isDisabled: Bool = false
    func body(content: Content) -> some View {
        content
            .font(.connectButton)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                isDisabled
                    ? LinearGradient(colors: [.gray.opacity(0.4), .gray.opacity(0.4)], startPoint: .leading, endPoint: .trailing)
                    : LinearGradient.connectPinkToPurple
            )
            .cornerRadius(16)
            .shadow(color: .connectPink.opacity(isDisabled ? 0 : 0.3), radius: 8, x: 0, y: 4)
    }
}

extension View {
    func connectCard() -> some View {
        modifier(ConnectCardStyle())
    }

    func connectPrimaryButton(isDisabled: Bool = false) -> some View {
        modifier(ConnectPrimaryButton(isDisabled: isDisabled))
    }
}
