import SwiftUI

struct HugAnimationView: View {
    let isVisible: Bool
    let onComplete: () -> Void
    @State private var showHearts = false
    @State private var mainScale: CGFloat = 0
    @State private var rippleScale: [CGFloat] = [1, 1, 1]
    @State private var messageOffset: CGFloat = 50

    var body: some View {
        ZStack {
            // Backdrop
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .blur(radius: 4)

            VStack {
                Spacer()

                ZStack {
                    // Ripple rings
                    ForEach(0..<3) { i in
                        Circle()
                            .stroke(Color.connectPink.opacity(0.4), lineWidth: 3)
                            .frame(width: 192, height: 192)
                            .scaleEffect(rippleScale[i])
                            .opacity(2 - rippleScale[i])
                    }

                    // Main circle
                    Circle()
                        .fill(LinearGradient.connectPinkToPurple)
                        .frame(width: 192, height: 192)
                        .shadow(color: .connectPink.opacity(0.5), radius: 30)
                        .scaleEffect(mainScale)

                    // Hug emoji
                    Text("🤗")
                        .font(.system(size: 72))
                        .scaleEffect(mainScale)

                    // Floating hearts
                    if showHearts {
                        ForEach(0..<12) { i in
                            FloatingHeart(index: i)
                        }
                    }
                }

                Spacer()

                // Message card
                VStack {
                    Text("💕 Sending you a warm hug!")
                        .font(.connectSubheading)
                        .foregroundStyle(.connectTextPrimary)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 16)
                        .background(.ultraThinMaterial)
                        .cornerRadius(20)
                        .shadow(radius: 10)
                }
                .offset(y: messageOffset)
                .padding(.bottom, 80)
            }
        }
        .onAppear { startAnimation() }
    }

    private func startAnimation() {
        showHearts = true
        withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
            mainScale = 1.0
        }
        withAnimation(.spring(response: 0.5).delay(0.4)) {
            messageOffset = 0
        }
        // Ripple rings
        for i in 0..<3 {
            withAnimation(.easeOut(duration: 2).repeatForever(autoreverses: false).delay(Double(i) * 0.4)) {
                rippleScale[i] = 2.5
            }
        }
        // Auto-dismiss after 3 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            withAnimation(.easeOut(duration: 0.3)) { onComplete() }
        }
    }
}

struct FloatingHeart: View {
    let index: Int
    @State private var offset: CGSize = .zero
    @State private var opacity: Double = 0
    @State private var scale: CGFloat = 0

    var angle: Double { Double(index) * (360.0 / 12.0) }
    var radius: CGFloat = 90

    var body: some View {
        Image(systemName: "heart.fill")
            .font(.system(size: 20))
            .foregroundStyle(Color.connectPink.opacity(0.8))
            .scaleEffect(scale)
            .opacity(opacity)
            .offset(offset)
            .onAppear {
                let delay = Double(index) * 0.1
                withAnimation(.easeOut(duration: 2.5).repeatForever(autoreverses: false).delay(delay)) {
                    offset = CGSize(
                        width: radius * cos(angle * .pi / 180),
                        height: radius * sin(angle * .pi / 180)
                    )
                    opacity = 0
                    scale = 0.6
                }
                withAnimation(.easeIn(duration: 0.3).delay(delay)) {
                    opacity = 1
                    scale = 1.0
                }
            }
    }
}

#Preview {
    HugAnimationView(isVisible: true) {}
}
