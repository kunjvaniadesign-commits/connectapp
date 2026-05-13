import SwiftUI

struct SyncPlayView: View {
    @Environment(\.dismiss) var dismiss
    @State private var isPlaying = false
    @State private var progress: Double = 0.52
    @State private var chatMessages: [SyncChatMessage] = [
        SyncChatMessage(text: "this part is so good 😍", sender: .partner),
        SyncChatMessage(text: "I know right! 🎬", sender: .you),
        SyncChatMessage(text: "wish we were watching together for real", sender: .partner)
    ]
    @State private var newMessage = ""
    @State private var selectedReaction: String? = nil
    @State private var showReactionBurst = false
    @FocusState private var inputFocused: Bool

    let reactions = ["❤️", "😂", "😮", "😢", "👏", "🔥"]

    var body: some View {
        VStack(spacing: 0) {
            // Header
            header

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Media Player Card
                    playerCard
                        .padding(.horizontal, 20)
                        .padding(.top, 8)

                    // Reactions Row
                    reactionsRow
                        .padding(.horizontal, 20)

                    // Chat Section
                    chatSection
                        .padding(.horizontal, 20)

                    Spacer(minLength: 100)
                }
            }
        }
        .background(Color.connectWarmBg)
    }

    // MARK: - Header
    private var header: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.connectTextPrimary)
            }
            Spacer()
            Text("SyncPlay 🎬")
                .font(.connectSubheading)
                .foregroundStyle(.connectTextPrimary)
            Spacer()
            Circle()
                .fill(Color(hex: "#4CAF50"))
                .frame(width: 10, height: 10)
                .overlay(
                    Text("LIVE")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(.white)
                        .offset(x: 14)
                )
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(.ultraThinMaterial)
    }

    // MARK: - Media Player
    private var playerCard: some View {
        VStack(spacing: 16) {
            // Album Art / Thumbnail
            RoundedRectangle(cornerRadius: 16)
                .fill(LinearGradient(
                    colors: [Color(hex: "#1A1A2E"), Color(hex: "#16213E")],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
                .frame(height: 180)
                .overlay(
                    VStack(spacing: 8) {
                        Image(systemName: "film")
                            .font(.system(size: 48))
                            .foregroundStyle(.white.opacity(0.3))
                        Text("Movie Night 🍿")
                            .font(.connectBodyMedium)
                            .foregroundStyle(.white.opacity(0.6))
                    }
                )

            // Song / Movie Info
            VStack(spacing: 4) {
                Text("The Notebook")
                    .font(.connectHeading)
                    .foregroundStyle(.connectTextPrimary)
                Text("2004 • Romance • Drama")
                    .font(.connectCaption)
                    .foregroundStyle(.connectTextSecondary)
            }

            // Progress Bar
            VStack(spacing: 6) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 6)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(LinearGradient.connectPinkToPurple)
                            .frame(width: geo.size.width * progress, height: 6)
                        Circle()
                            .fill(.white)
                            .frame(width: 14, height: 14)
                            .shadow(radius: 2)
                            .offset(x: geo.size.width * progress - 7)
                    }
                    .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                        progress = min(max(value.location.x / geo.size.width, 0), 1)
                    })
                }
                .frame(height: 14)

                HStack {
                    Text(formattedTime(progress * 123 * 60))
                        .font(.connectCaption)
                        .foregroundStyle(.connectTextSecondary)
                    Spacer()
                    Text("2:03:00")
                        .font(.connectCaption)
                        .foregroundStyle(.connectTextSecondary)
                }
            }

            // Controls
            HStack(spacing: 32) {
                Button {
                    progress = max(0, progress - 0.03)
                } label: {
                    Image(systemName: "backward.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(.connectTextPrimary)
                }

                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        isPlaying.toggle()
                    }
                    mediumHaptic()
                } label: {
                    ZStack {
                        Circle()
                            .fill(LinearGradient.connectPinkToPurple)
                            .frame(width: 64, height: 64)
                            .shadow(color: .connectPink.opacity(0.4), radius: 12)
                        Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 26))
                            .foregroundStyle(.white)
                    }
                }

                Button {
                    progress = min(1, progress + 0.03)
                } label: {
                    Image(systemName: "forward.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(.connectTextPrimary)
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: 6)
    }

    // MARK: - Reactions Row
    private var reactionsRow: some View {
        HStack(spacing: 12) {
            ForEach(reactions, id: \.self) { emoji in
                Button {
                    selectedReaction = emoji
                    lightHaptic()
                    withAnimation(.spring(response: 0.3)) {
                        showReactionBurst = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                        showReactionBurst = false
                    }
                } label: {
                    Text(emoji)
                        .font(.system(size: 22))
                        .frame(width: 44, height: 44)
                        .background(selectedReaction == emoji ? Color.connectPinkLight : Color.white)
                        .cornerRadius(14)
                        .shadow(color: .black.opacity(0.06), radius: 4)
                        .scaleEffect(showReactionBurst && selectedReaction == emoji ? 1.3 : 1.0)
                }
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.06), radius: 8)
    }

    // MARK: - Chat Section
    private var chatSection: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "message.fill")
                    .foregroundStyle(.connectPink)
                Text("Chat")
                    .font(.connectBodyMedium)
                    .foregroundStyle(.connectTextPrimary)
                Spacer()
            }

            ForEach(chatMessages) { msg in
                HStack(alignment: .bottom, spacing: 8) {
                    if msg.sender == .partner {
                        Circle()
                            .fill(LinearGradient.connectPinkToRed)
                            .frame(width: 28, height: 28)
                            .overlay(Image(systemName: "heart.fill").font(.system(size: 10)).foregroundStyle(.white))
                    }
                    Text(msg.text)
                        .font(.connectBody)
                        .foregroundStyle(msg.sender == .you ? .white : .connectTextPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(msg.sender == .you ? Color.connectPink : Color.gray.opacity(0.12))
                        .cornerRadius(14)
                    if msg.sender == .you { Spacer() }
                }
                .frame(maxWidth: .infinity, alignment: msg.sender == .you ? .trailing : .leading)
            }

            // Input
            HStack(spacing: 10) {
                TextField("Message...", text: $newMessage)
                    .focused($inputFocused)
                    .padding(.horizontal, 14)
                    .frame(height: 38)
                    .background(Color.gray.opacity(0.08))
                    .cornerRadius(19)
                    .onSubmit { sendSyncMessage() }

                Button(action: sendSyncMessage) {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(.white)
                        .frame(width: 38, height: 38)
                        .background(newMessage.isEmpty ? Color.gray.opacity(0.3) : Color.connectPink)
                        .clipShape(Circle())
                }
                .disabled(newMessage.isEmpty)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.06), radius: 8)
    }

    private func sendSyncMessage() {
        let text = newMessage.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        chatMessages.append(SyncChatMessage(text: text, sender: .you))
        newMessage = ""
    }

    private func formattedTime(_ seconds: Double) -> String {
        let total = Int(seconds)
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 { return String(format: "%d:%02d:%02d", h, m, s) }
        return String(format: "%d:%02d", m, s)
    }
}

struct SyncChatMessage: Identifiable {
    let id = UUID()
    var text: String
    var sender: MessageSender
}

#Preview {
    SyncPlayView()
}
