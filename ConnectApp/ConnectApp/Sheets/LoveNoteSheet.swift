import SwiftUI

struct LoveNoteSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var mode: NoteMode = .text
    @State private var noteText = ""
    @State private var selectedTemplate = ""

    enum NoteMode { case text, doodle }

    let templates = ["💕 Thinking of you", "🌙 Good night, love", "☀️ Good morning!", "❤️ Miss you so much", "🥰 Can't wait to see you", "💪 You've got this!", "🎉 So proud of you", "💌 Sending my love"]

    let doodleEmojis = ["💕", "🌹", "🌟", "💫", "🎀", "🌈", "🦋", "🌸", "💝", "✨", "🌺", "💞"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Mode toggle
                HStack(spacing: 0) {
                    modeTab(label: "✍️ Text", selected: mode == .text) { mode = .text }
                    modeTab(label: "🎨 Doodle", selected: mode == .doodle) { mode = .doodle }
                }
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
                .padding(.horizontal, 24)

                if mode == .text {
                    // Text mode
                    VStack(spacing: 16) {
                        TextEditor(text: $noteText)
                            .font(.connectBody)
                            .frame(height: 120)
                            .padding(12)
                            .background(Color.gray.opacity(0.06))
                            .cornerRadius(16)
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.gray.opacity(0.2)))
                            .padding(.horizontal, 24)

                        Text("Quick Templates")
                            .font(.connectCaption)
                            .foregroundStyle(.connectTextSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 24)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ForEach(templates, id: \.self) { t in
                                Button {
                                    noteText = t
                                    lightHaptic()
                                } label: {
                                    Text(t)
                                        .font(.connectCaption)
                                        .foregroundStyle(.connectTextPrimary)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 10)
                                        .frame(maxWidth: .infinity)
                                        .background(noteText == t ? Color.connectPinkLight : Color.gray.opacity(0.08))
                                        .cornerRadius(12)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(noteText == t ? Color.connectPink : Color.clear, lineWidth: 1.5)
                                        )
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                } else {
                    // Doodle (emoji) mode
                    VStack(spacing: 12) {
                        Text("Choose your doodle 🎨")
                            .font(.connectCaption)
                            .foregroundStyle(.connectTextSecondary)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 16) {
                            ForEach(doodleEmojis, id: \.self) { emoji in
                                Button {
                                    selectedTemplate = emoji
                                    lightHaptic()
                                } label: {
                                    Text(emoji)
                                        .font(.system(size: 36))
                                        .frame(width: 64, height: 64)
                                        .background(selectedTemplate == emoji ? Color.connectPinkLight : Color.gray.opacity(0.08))
                                        .cornerRadius(16)
                                        .scaleEffect(selectedTemplate == emoji ? 1.15 : 1.0)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                }

                Spacer()

                // Actions
                HStack(spacing: 12) {
                    Button("Cancel") { dismiss() }
                        .font(.connectButton)
                        .foregroundStyle(.connectTextSecondary)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(14)

                    Button {
                        successHaptic()
                        dismiss()
                    } label: {
                        Text("Send 💕")
                            .font(.connectButton)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .background(Color.connectPink)
                            .cornerRadius(14)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            .padding(.top, 16)
            .navigationTitle("Love Note 💌")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func modeTab(label: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.connectButtonSmall)
                .foregroundStyle(selected ? .connectPink : .connectTextSecondary)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .background(selected ? Color.white : Color.clear)
                .cornerRadius(10)
                .shadow(color: selected ? .black.opacity(0.06) : .clear, radius: 4)
        }
        .padding(4)
    }
}

#Preview { LoveNoteSheet() }
