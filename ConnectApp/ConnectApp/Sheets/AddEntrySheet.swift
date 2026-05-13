import SwiftUI

struct AddEntrySheet: View {
    @Environment(\.dismiss) var dismiss
    let onSave: (JournalEntry) -> Void

    @State private var title = ""
    @State private var content = ""
    @State private var selectedMood = "🥰"
    @State private var location = ""
    @State private var selectedType: JournalEntryType = .meetup

    let moods = ["🥰", "😊", "😌", "🎉", "😔", "💕", "😂", "🤗"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Mood picker
                    VStack(spacing: 8) {
                        Text("How was it?")
                            .font(.connectCaption)
                            .foregroundStyle(.connectTextSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(moods, id: \.self) { mood in
                                    Button {
                                        selectedMood = mood
                                        lightHaptic()
                                    } label: {
                                        Text(mood)
                                            .font(.system(size: 28))
                                            .frame(width: 52, height: 52)
                                            .background(selectedMood == mood ? Color.connectPinkLight : Color.gray.opacity(0.08))
                                            .cornerRadius(14)
                                            .scaleEffect(selectedMood == mood ? 1.15 : 1.0)
                                    }
                                }
                            }
                        }
                    }

                    // Type picker
                    VStack(spacing: 8) {
                        Text("Entry type")
                            .font(.connectCaption)
                            .foregroundStyle(.connectTextSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        HStack(spacing: 10) {
                            ForEach(JournalEntryType.allCases, id: \.self) { type in
                                Button {
                                    selectedType = type
                                } label: {
                                    HStack(spacing: 4) {
                                        Text(type.emoji)
                                        Text(type.rawValue)
                                            .font(.connectCaption)
                                    }
                                    .foregroundStyle(selectedType == type ? .connectPink : .connectTextSecondary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(selectedType == type ? Color.connectPinkLight : Color.gray.opacity(0.08))
                                    .cornerRadius(12)
                                }
                            }
                        }
                    }

                    // Title
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Title *")
                            .font(.connectCaption)
                            .foregroundStyle(.connectTextSecondary)
                        TextField("Give this memory a title...", text: $title)
                            .font(.connectBody)
                            .padding(14)
                            .background(Color.gray.opacity(0.06))
                            .cornerRadius(14)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.gray.opacity(0.2)))
                    }

                    // Location
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Location (optional)")
                            .font(.connectCaption)
                            .foregroundStyle(.connectTextSecondary)
                        HStack {
                            Image(systemName: "mappin.circle.fill")
                                .foregroundStyle(.connectPink)
                            TextField("Where did this happen?", text: $location)
                                .font(.connectBody)
                        }
                        .padding(14)
                        .background(Color.gray.opacity(0.06))
                        .cornerRadius(14)
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.gray.opacity(0.2)))
                    }

                    // Content
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Your memory *")
                            .font(.connectCaption)
                            .foregroundStyle(.connectTextSecondary)
                        TextEditor(text: $content)
                            .font(.connectBody)
                            .frame(minHeight: 140)
                            .padding(12)
                            .background(Color.gray.opacity(0.06))
                            .cornerRadius(14)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.gray.opacity(0.2)))
                    }
                }
                .padding(24)
            }
            .navigationTitle("New Entry 📔")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let entry = JournalEntry(
                            title: title, content: content, mood: selectedMood,
                            location: location.isEmpty ? nil : location, entryType: selectedType
                        )
                        onSave(entry)
                        successHaptic()
                        dismiss()
                    }
                    .disabled(title.isEmpty || content.isEmpty)
                    .foregroundStyle(title.isEmpty || content.isEmpty ? .gray : .connectPink)
                }
            }
        }
    }
}

#Preview { AddEntrySheet { _ in } }
