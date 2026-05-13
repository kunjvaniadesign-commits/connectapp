import SwiftUI

struct ChatView: View {
    @EnvironmentObject var appState: AppState
    @State private var messages: [Message] = [
        Message(id: "1", text: "hey love 💕 just finished a long day", sender: .partner,
                timestamp: Date(timeIntervalSinceNow: -3600)),
        Message(id: "2", text: "Aww, how was work? Hope it wasn't too stressful", sender: .you,
                timestamp: Date(timeIntervalSinceNow: -3300)),
        Message(id: "3", text: "it was okay... just tired today. you?", sender: .partner,
                timestamp: Date(timeIntervalSinceNow: -3000))
    ]
    @State private var newMessage = ""
    @State private var isPartnerTyping = false
    @State private var partnerMood: PartnerMood = .tired
    @State private var showPromptPicker = false
    @State private var showAttachmentBar = false
    @FocusState private var inputFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            // Header
            chatHeader
                .background(.ultraThinMaterial)

            // Messages
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(messages) { message in
                            messageBubble(message)
                                .id(message.id)
                        }
                        if isPartnerTyping { typingIndicator }
                        Color.clear.frame(height: 1).id("bottom")
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
                .onChange(of: messages.count) {
                    withAnimation { proxy.scrollTo("bottom") }
                }
                .onChange(of: isPartnerTyping) {
                    withAnimation { proxy.scrollTo("bottom") }
                }
            }

            // Composer
            composerBar
                .background(.ultraThinMaterial)
        }
        .background(Color.white)
        .sheet(isPresented: $showPromptPicker) {
            PromptPickerSheet { prompt in
                newMessage = prompt
                showPromptPicker = false
                inputFocused = true
            }
        }
        .onAppear {
            if !appState.pendingPrompt.isEmpty {
                newMessage = appState.pendingPrompt
                appState.pendingPrompt = ""
                inputFocused = true
            }
        }
    }

    // MARK: - Header
    private var chatHeader: some View {
        HStack(spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                Circle()
                    .fill(LinearGradient.connectPinkToRed)
                    .frame(width: 42, height: 42)
                    .overlay(
                        Image(systemName: "heart.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(.white)
                    )
                    .scaleEffect(isPartnerTyping ? 1.05 : 1.0)
                    .animation(.easeInOut(duration: 0.5).repeatWhile(isPartnerTyping), value: isPartnerTyping)
                Circle()
                    .fill(Color(hex: "#4CAF50"))
                    .frame(width: 12, height: 12)
                    .overlay(Circle().stroke(Color.white, lineWidth: 2))
            }

            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 6) {
                    Text("Alex")
                        .font(.connectBodyMedium)
                        .foregroundStyle(.connectTextPrimary)
                    Text(partnerMood.emoji)
                        .font(.system(size: 14))
                }
                Text(isPartnerTyping ? "typing..." : "Online now")
                    .font(.connectCaption)
                    .foregroundStyle(isPartnerTyping ? .connectPink : .connectTextSecondary)
                    .animation(.easeInOut(duration: 0.2), value: isPartnerTyping)
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    // MARK: - Message Bubble
    @ViewBuilder
    private func messageBubble(_ message: Message) -> some View {
        HStack(alignment: .bottom, spacing: 8) {
            if message.sender == .partner {
                Circle()
                    .fill(LinearGradient.connectPinkToRed)
                    .frame(width: 32, height: 32)
                    .overlay(Image(systemName: "heart.fill").font(.system(size: 12)).foregroundStyle(.white))
            }

            VStack(alignment: message.sender == .you ? .trailing : .leading, spacing: 2) {
                if message.type == .heart {
                    Text(message.text)
                        .font(.system(size: 28))
                        .padding(10)
                        .background(message.sender == .you ? Color.connectPink : Color.gray.opacity(0.12))
                        .cornerRadius(16)
                } else {
                    Text(message.text)
                        .font(.connectBody)
                        .foregroundStyle(message.sender == .you ? .white : .connectTextPrimary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(message.sender == .you ? Color.connectPink : Color.gray.opacity(0.12))
                        .cornerRadius(16)
                        .if(message.isFromPrompt) { v in
                            v.overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.blue.opacity(0.4), lineWidth: 1.5)
                            )
                        }

                    if message.isFromPrompt {
                        HStack(spacing: 4) {
                            Image(systemName: "sparkles")
                            Text("Smart Prompt")
                        }
                        .font(.system(size: 10))
                        .foregroundStyle(.blue.opacity(0.7))
                    }
                }

                Text(message.timestamp.timeString())
                    .font(.system(size: 10))
                    .foregroundStyle(.gray.opacity(0.6))
            }
            .frame(maxWidth: 280, alignment: message.sender == .you ? .trailing : .leading)

            if message.sender == .you { Spacer(minLength: 0) }
        }
        .frame(maxWidth: .infinity, alignment: message.sender == .you ? .trailing : .leading)
        .transition(.asymmetric(
            insertion: .move(edge: message.sender == .you ? .trailing : .leading).combined(with: .opacity),
            removal: .opacity
        ))
    }

    // MARK: - Typing Indicator
    private var typingIndicator: some View {
        HStack(alignment: .bottom, spacing: 8) {
            Circle()
                .fill(LinearGradient.connectPinkToRed)
                .frame(width: 32, height: 32)
                .overlay(Image(systemName: "heart.fill").font(.system(size: 12)).foregroundStyle(.white))

            HStack(spacing: 4) {
                ForEach(0..<3) { i in
                    TypingDot(delay: Double(i) * 0.2)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Color.gray.opacity(0.12))
            .cornerRadius(16)

            Spacer()
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    // MARK: - Composer
    private var composerBar: some View {
        VStack(spacing: 0) {
            if showAttachmentBar {
                HStack(spacing: 16) {
                    attachmentButton(icon: "heart.fill", color: .pink) { sendHeart() }
                    attachmentButton(icon: "face.smiling.fill", color: .yellow) {}
                    attachmentButton(icon: "note.text", color: .purple) {}
                    attachmentButton(icon: "camera.fill", color: .blue) {}
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            HStack(spacing: 10) {
                // Plus button
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        showAttachmentBar.toggle()
                    }
                } label: {
                    Image(systemName: showAttachmentBar ? "xmark" : "plus")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(showAttachmentBar ? Color.connectPink : Color.gray.opacity(0.5))
                        .clipShape(Circle())
                }

                // Text input
                ZStack(alignment: .trailing) {
                    TextField("Type a message...", text: $newMessage)
                        .focused($inputFocused)
                        .padding(.horizontal, 14)
                        .padding(.trailing, 72)
                        .frame(height: 40)
                        .background(Color.gray.opacity(0.08))
                        .cornerRadius(20)
                        .onSubmit { sendMessage() }

                    HStack(spacing: 4) {
                        // Prompt button
                        Button { showPromptPicker = true } label: {
                            Image(systemName: "lightbulb.fill")
                                .font(.system(size: 14))
                                .foregroundStyle(.white)
                                .frame(width: 30, height: 30)
                                .background(Color.connectOrange)
                                .clipShape(Circle())
                        }

                        // Send button
                        Button(action: sendMessage) {
                            Image(systemName: "paperplane.fill")
                                .font(.system(size: 14))
                                .foregroundStyle(.white)
                                .frame(width: 30, height: 30)
                                .background(newMessage.trimmingCharacters(in: .whitespaces).isEmpty
                                            ? Color.gray.opacity(0.3) : Color.connectPink)
                                .clipShape(Circle())
                        }
                        .disabled(newMessage.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    .padding(.trailing, 6)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
        }
    }

    private func attachmentButton(icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: { action(); lightHaptic() }) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(color)
                .frame(width: 38, height: 38)
                .background(color.opacity(0.12))
                .clipShape(Circle())
        }
    }

    // MARK: - Actions
    private func sendMessage() {
        let text = newMessage.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        lightHaptic()

        let msg = Message(text: text, sender: .you, isFromPrompt: false)
        withAnimation { messages.append(msg) }
        newMessage = ""

        isPartnerTyping = true
        let delay = Double.random(in: 1.0...2.5)
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            isPartnerTyping = false
            let response = ChatResponseEngine.generateResponse(for: text, mood: partnerMood)
            withAnimation { messages.append(Message(text: response, sender: .partner)) }
        }
    }

    private func sendHeart() {
        let msg = Message(text: "💝", sender: .you, type: .heart)
        withAnimation { messages.append(msg) }
        showAttachmentBar = false
        successHaptic()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            let hearts = ["💖", "🥰", "😘", "💕"]
            let response = Message(text: hearts.randomElement()!, sender: .partner, type: .heart)
            withAnimation { messages.append(response) }
        }
    }
}

// MARK: - Typing Dot Animation
struct TypingDot: View {
    let delay: Double
    @State private var scale: CGFloat = 1.0

    var body: some View {
        Circle()
            .fill(Color.gray.opacity(0.5))
            .frame(width: 8, height: 8)
            .scaleEffect(scale)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true).delay(delay)) {
                    scale = 1.3
                }
            }
    }
}

// MARK: - Prompt Picker Sheet
struct PromptPickerSheet: View {
    let onSelect: (String) -> Void
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            List(Prompt.samples) { prompt in
                Button {
                    onSelect(prompt.text)
                    dismiss()
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(prompt.categoryEmoji)
                            Text(prompt.category)
                                .font(.connectCaption)
                                .foregroundStyle(.connectPink)
                        }
                        Text(prompt.text)
                            .font(.connectBody)
                            .foregroundStyle(.connectTextPrimary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Smart Prompts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Animation extension
extension Animation {
    func repeatWhile(_ condition: Bool) -> Animation {
        condition ? self.repeatForever(autoreverses: true) : self
    }
}

#Preview {
    ChatView()
        .environmentObject(AppState())
}
