import SwiftUI

struct MoodCheckSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var selectedMood: String? = nil
    @State private var note = ""

    let moods = ["😊", "🥰", "😌", "😔", "😴", "😤", "🤗", "💭", "🎉"]
    let partnerMood = (emoji: "🥰", label: "Loved", time: "30 min ago")

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Partner's current mood
                    VStack(spacing: 8) {
                        Text("Alex is feeling")
                            .font(.connectCaption)
                            .foregroundStyle(.connectTextSecondary)
                        HStack(spacing: 10) {
                            Text(partnerMood.emoji).font(.system(size: 32))
                            VStack(alignment: .leading) {
                                Text(partnerMood.label)
                                    .font(.connectBodyMedium)
                                Text(partnerMood.time)
                                    .font(.connectCaption)
                                    .foregroundStyle(.connectTextSecondary)
                            }
                        }
                        .padding(14)
                        .background(Color.connectPinkLight.opacity(0.3))
                        .cornerRadius(16)
                    }

                    // Mood grid
                    VStack(spacing: 12) {
                        Text("How are you feeling?")
                            .font(.connectSubheading)
                            .foregroundStyle(.connectTextPrimary)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(moods, id: \.self) { mood in
                                Button {
                                    withAnimation(.spring(response: 0.3)) { selectedMood = mood }
                                    lightHaptic()
                                } label: {
                                    Text(mood)
                                        .font(.system(size: 32))
                                        .frame(width: 64, height: 64)
                                        .background(selectedMood == mood
                                                    ? Color.connectPinkLight
                                                    : Color.gray.opacity(0.08))
                                        .cornerRadius(16)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(selectedMood == mood ? Color.connectPink : Color.clear, lineWidth: 2)
                                        )
                                        .scaleEffect(selectedMood == mood ? 1.1 : 1.0)
                                }
                            }
                        }
                    }

                    // Optional note
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Add a note (optional)")
                            .font(.connectCaption)
                            .foregroundStyle(.connectTextSecondary)
                        TextEditor(text: $note)
                            .font(.connectBody)
                            .frame(height: 80)
                            .padding(10)
                            .background(Color.gray.opacity(0.06))
                            .cornerRadius(14)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.gray.opacity(0.2)))
                    }

                    // Actions
                    HStack(spacing: 12) {
                        Button("Cancel") { dismiss() }
                            .font(.connectButton)
                            .foregroundStyle(.connectTextSecondary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(14)

                        Button {
                            successHaptic()
                            dismiss()
                        } label: {
                            Text("Share Mood")
                                .font(.connectButton)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(selectedMood != nil ? Color.connectPink : Color.gray.opacity(0.3))
                                .cornerRadius(14)
                        }
                        .disabled(selectedMood == nil)
                    }
                }
                .padding(24)
            }
            .navigationTitle("Mood Check 😊")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview { MoodCheckSheet() }
