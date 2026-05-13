import SwiftUI

struct MeetJournalView: View {
    @State private var entries = JournalEntry.samples
    @State private var showAddEntry = false
    @State private var selectedEntry: JournalEntry? = nil
    @State private var filterFavorites = false
    @State private var appeared = false

    var displayedEntries: [JournalEntry] {
        filterFavorites ? entries.filter { $0.isFavorite } : entries
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            journalHeader

            // Entries
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 14) {
                    ForEach(displayedEntries) { entry in
                        JournalEntryCard(entry: entry) {
                            selectedEntry = entry
                        }
                        .padding(.horizontal, 20)
                    }
                    Spacer(minLength: 100)
                }
                .padding(.top, 8)
            }
        }
        .background(Color.connectWarmBg)
        .sheet(isPresented: $showAddEntry) {
            AddEntrySheet { newEntry in
                withAnimation { entries.insert(newEntry, at: 0) }
            }
        }
        .sheet(item: $selectedEntry) { entry in
            EntryDetailSheet(entry: entry) { updated in
                if let i = entries.firstIndex(where: { $0.id == updated.id }) {
                    entries[i] = updated
                }
            }
        }
        .opacity(appeared ? 1 : 0)
        .onAppear { withAnimation(.easeOut(duration: 0.4)) { appeared = true } }
    }

    private var journalHeader: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Meet Journal 📔")
                        .font(.connectLargeHeading)
                        .foregroundStyle(.connectTextPrimary)
                    Text("\(entries.count) memories together")
                        .font(.connectCaption)
                        .foregroundStyle(.connectTextSecondary)
                }
                Spacer()
                Button {
                    showAddEntry = true
                    lightHaptic()
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(LinearGradient.connectPinkToPurple)
                        .clipShape(Circle())
                        .shadow(color: .connectPink.opacity(0.4), radius: 8)
                }
            }

            // Filter Toggle
            HStack(spacing: 10) {
                filterPill(label: "All", isActive: !filterFavorites) {
                    filterFavorites = false
                }
                filterPill(label: "❤️ Favorites", isActive: filterFavorites) {
                    filterFavorites = true
                }
                Spacer()
            }
        }
        .padding(20)
        .background(Color.white)
        .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
    }

    private func filterPill(label: String, isActive: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.connectCaption)
                .foregroundStyle(isActive ? .white : .connectTextSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isActive ? Color.connectPink : Color.gray.opacity(0.12))
                .cornerRadius(20)
        }
    }
}

// MARK: - Journal Entry Card
struct JournalEntryCard: View {
    let entry: JournalEntry
    let onTap: () -> Void
    @State private var scale: CGFloat = 1.0

    var body: some View {
        Button(action: { onTap(); lightHaptic() }) {
            VStack(alignment: .leading, spacing: 12) {
                // Header row
                HStack(alignment: .top) {
                    HStack(spacing: 10) {
                        Text(entry.mood)
                            .font(.system(size: 26))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.title)
                                .font(.connectBodyMedium)
                                .foregroundStyle(.connectTextPrimary)
                                .lineLimit(1)
                            Text(entry.date.fullDateString())
                                .font(.connectCaption)
                                .foregroundStyle(.connectTextSecondary)
                        }
                    }
                    Spacer()
                    HStack(spacing: 4) {
                        Text(entry.entryType.emoji)
                        Text(entry.entryType.rawValue)
                            .font(.connectCaption)
                            .foregroundStyle(.connectPink)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.connectPinkLight.opacity(0.5))
                    .cornerRadius(10)
                }

                // Location
                if let location = entry.location {
                    HStack(spacing: 4) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(.connectPink)
                        Text(location)
                            .font(.connectCaption)
                            .foregroundStyle(.connectTextSecondary)
                    }
                }

                // Content Preview
                Text(entry.content)
                    .font(.connectBody)
                    .foregroundStyle(.connectTextSecondary)
                    .lineLimit(3)

                // Footer
                HStack {
                    if entry.photoCount > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "photo.fill")
                                .font(.system(size: 11))
                                .foregroundStyle(.connectTextSecondary)
                            Text("\(entry.photoCount) photos")
                                .font(.connectCaption)
                                .foregroundStyle(.connectTextSecondary)
                        }
                    }
                    Spacer()
                    if entry.isFavorite {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 13))
                            .foregroundStyle(.connectPink)
                    }
                }
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(18)
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
        }
        .buttonStyle(.plain)
        .scaleEffect(scale)
        .onLongPressGesture(minimumDuration: 0.1, pressing: { pressing in
            withAnimation(.spring(response: 0.3)) { scale = pressing ? 0.97 : 1.0 }
        }, perform: {})
    }
}

#Preview {
    MeetJournalView()
}
