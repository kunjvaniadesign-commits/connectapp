import SwiftUI

struct EntryDetailSheet: View {
    let entry: JournalEntry
    let onUpdate: (JournalEntry) -> Void
    @Environment(\.dismiss) var dismiss
    @State private var isFavorite: Bool
    @State private var showEdit = false

    init(entry: JournalEntry, onUpdate: @escaping (JournalEntry) -> Void) {
        self.entry = entry
        self.onUpdate = onUpdate
        _isFavorite = State(initialValue: entry.isFavorite)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Hero card
                    VStack(spacing: 12) {
                        Text(entry.mood)
                            .font(.system(size: 64))
                        Text(entry.title)
                            .font(.connectHeading)
                            .foregroundStyle(.connectTextPrimary)
                            .multilineTextAlignment(.center)
                        Text(entry.date.fullDateString())
                            .font(.connectCaption)
                            .foregroundStyle(.connectTextSecondary)

                        HStack(spacing: 8) {
                            Text(entry.entryType.emoji)
                            Text(entry.entryType.rawValue)
                                .font(.connectCaption)
                                .foregroundStyle(.connectPink)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(Color.connectPinkLight.opacity(0.5))
                        .cornerRadius(20)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(24)
                    .background(LinearGradient.connectWarmSplash)
                    .cornerRadius(24)

                    // Location
                    if let loc = entry.location {
                        HStack(spacing: 8) {
                            Image(systemName: "mappin.circle.fill")
                                .foregroundStyle(.connectPink)
                            Text(loc)
                                .font(.connectBody)
                                .foregroundStyle(.connectTextSecondary)
                            Spacer()
                        }
                        .padding(14)
                        .background(Color.white)
                        .cornerRadius(14)
                        .shadow(color: .black.opacity(0.04), radius: 4)
                    }

                    // Content
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Memory")
                            .font(.connectCaption)
                            .foregroundStyle(.connectTextSecondary)
                        Text(entry.content)
                            .font(.connectBody)
                            .foregroundStyle(.connectTextPrimary)
                            .lineSpacing(6)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.04), radius: 6)

                    // Photos section
                    if entry.photoCount > 0 {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("\(entry.photoCount) Photos")
                                .font(.connectCaption)
                                .foregroundStyle(.connectTextSecondary)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(0..<entry.photoCount, id: \.self) { _ in
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color.gray.opacity(0.15))
                                            .frame(width: 80, height: 80)
                                            .overlay(
                                                Image(systemName: "photo.fill")
                                                    .foregroundStyle(.gray.opacity(0.4))
                                            )
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(20)
                .padding(.bottom, 40)
            }
            .navigationTitle("Memory")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        var updated = entry
                        updated.isFavorite = !isFavorite
                        isFavorite.toggle()
                        onUpdate(updated)
                        lightHaptic()
                    } label: {
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                            .foregroundStyle(isFavorite ? .connectPink : .gray)
                    }
                }
            }
        }
    }
}

#Preview {
    EntryDetailSheet(entry: JournalEntry.samples[0]) { _ in }
}
