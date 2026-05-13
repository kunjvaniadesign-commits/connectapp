import SwiftUI

struct SmartPromptsView: View {
    @EnvironmentObject var appState: AppState
    @State private var prompts = Prompt.samples
    @State private var currentIndex = 0
    @State private var usedToday = 2
    @State private var appeared = false
    @State private var cardOffset: CGFloat = 0
    @State private var cardOpacity: Double = 1

    var currentPrompt: Prompt { prompts[currentIndex % prompts.count] }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 6) {
                    Text("Smart Prompts ✨")
                        .font(.connectLargeHeading)
                        .foregroundStyle(.connectTextPrimary)
                    Text("Conversation starters tailored for you")
                        .font(.connectBody)
                        .foregroundStyle(.connectTextSecondary)
                }
                .padding(.top, 24)

                // Stats Row
                HStack(spacing: 0) {
                    statItem(number: "\(usedToday)", label: "Used today", color: .connectOrange)
                    Divider().frame(height: 40)
                    statItem(number: "\(prompts.count - usedToday)", label: "Available", color: .connectPurple)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .background(Color.white)
                .cornerRadius(20)
                .shadow(color: .black.opacity(0.06), radius: 8)
                .padding(.horizontal, 20)

                // Main Prompt Card
                mainPromptCard
                    .padding(.horizontal, 20)

                // All Prompts List
                VStack(alignment: .leading, spacing: 12) {
                    Text("More Prompts")
                        .font(.connectSubheading)
                        .foregroundStyle(.connectTextPrimary)
                        .padding(.horizontal, 20)

                    ForEach(prompts.indices, id: \.self) { i in
                        promptListRow(prompt: prompts[i], index: i)
                    }
                }
                .padding(.bottom, 100)
            }
        }
        .background(Color.connectWarmBg)
        .opacity(appeared ? 1 : 0)
        .onAppear { withAnimation(.easeOut(duration: 0.5)) { appeared = true } }
    }

    private func statItem(number: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(number)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(color)
            Text(label)
                .font(.connectCaption)
                .foregroundStyle(.connectTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Main Prompt Card
    private var mainPromptCard: some View {
        VStack(spacing: 20) {
            // Category badge
            HStack {
                Text(currentPrompt.categoryEmoji)
                Text(currentPrompt.category)
                    .font(.connectCaption)
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(.white.opacity(0.25))
            .cornerRadius(20)
            .frame(maxWidth: .infinity, alignment: .leading)

            // Prompt text
            Text(currentPrompt.text)
                .font(.system(size: 20, weight: .medium, design: .rounded))
                .foregroundStyle(.white)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .lineSpacing(6)

            // Action Buttons
            HStack(spacing: 12) {
                Button { skipPrompt() } label: {
                    Text("Skip")
                        .font(.connectButtonSmall)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(.white.opacity(0.25))
                        .cornerRadius(14)
                }

                Button { usePrompt() } label: {
                    Text("Use this 💬")
                        .font(.connectButtonSmall)
                        .foregroundStyle(.connectPurple)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(.white)
                        .cornerRadius(14)
                        .shadow(color: .black.opacity(0.08), radius: 4)
                }
            }
        }
        .padding(24)
        .background(
            LinearGradient(
                colors: [Color(hex: "#CE93D8"), Color(hex: "#9FA8DA")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        )
        .cornerRadius(24)
        .shadow(color: .connectPurple.opacity(0.3), radius: 16, x: 0, y: 8)
        .offset(x: cardOffset)
        .opacity(cardOpacity)
    }

    // MARK: - Prompt List Row
    private func promptListRow(prompt: Prompt, index: Int) -> some View {
        Button {
            withAnimation {
                currentIndex = index
                scrollToTop()
            }
            appState.pendingPrompt = prompt.text
            appState.currentTab = .chat
        } label: {
            HStack(spacing: 14) {
                Text(prompt.categoryEmoji)
                    .font(.system(size: 22))
                    .frame(width: 44, height: 44)
                    .background(Color.connectPinkLight.opacity(0.4))
                    .cornerRadius(14)

                VStack(alignment: .leading, spacing: 4) {
                    Text(prompt.category)
                        .font(.connectCaption)
                        .foregroundStyle(.connectPink)
                    Text(prompt.text)
                        .font(.connectBody)
                        .foregroundStyle(.connectTextPrimary)
                        .lineLimit(2)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundStyle(.connectTextSecondary)
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.04), radius: 6)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 20)
    }

    private func skipPrompt() {
        lightHaptic()
        withAnimation(.easeOut(duration: 0.2)) {
            cardOffset = -50
            cardOpacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            currentIndex = (currentIndex + 1) % prompts.count
            cardOffset = 50
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                cardOffset = 0
                cardOpacity = 1
            }
        }
    }

    private func usePrompt() {
        mediumHaptic()
        usedToday += 1
        appState.pendingPrompt = currentPrompt.text
        appState.currentTab = .chat
    }

    private func scrollToTop() {}
}

#Preview {
    SmartPromptsView()
        .environmentObject(AppState())
}
