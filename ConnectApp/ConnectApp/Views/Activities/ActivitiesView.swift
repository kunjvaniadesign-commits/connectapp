import SwiftUI

struct ActivitiesView: View {
    @EnvironmentObject var appState: AppState
    @State private var appeared = false

    struct ActivityItem: Identifiable {
        let id = UUID()
        let emoji: String; let title: String; let description: String
        let timeAgo: String; let color: Color
    }

    let activityFeed: [ActivityItem] = [
        ActivityItem(emoji: "💕", title: "Alex sent you a hug!", description: "Double tap their avatar to send one back", timeAgo: "2 min ago", color: .connectPink),
        ActivityItem(emoji: "✨", title: "New prompt available", description: "\"What's something you've been thinking about?\"", timeAgo: "1 hr ago", color: .connectPurple),
        ActivityItem(emoji: "📔", title: "You added a journal entry", description: "Late night FaceTime — 3 hours!", timeAgo: "Yesterday", color: Color(hex: "#5C6BC0")),
        ActivityItem(emoji: "🎬", title: "SyncPlay session ended", description: "Watched The Notebook together", timeAgo: "2 days ago", color: Color(hex: "#EF5350")),
        ActivityItem(emoji: "💌", title: "Alex sent a Love Note", description: "Tap to read their message", timeAgo: "3 days ago", color: .connectOrange),
    ]

    let upcomingItems = [
        ("🗓️", "Christmas vacation", "12 days away"),
        ("📱", "Weekly check-in call", "Tomorrow 8pm"),
        ("🎁", "Their birthday", "23 days away")
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 6) {
                    Text("Activities ⚡️")
                        .font(.connectLargeHeading)
                        .foregroundStyle(.connectTextPrimary)
                    Text("What's happening between you two")
                        .font(.connectBody)
                        .foregroundStyle(.connectTextSecondary)
                }
                .padding(.top, 24)
                .padding(.bottom, 20)

                // Upcoming Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Upcoming")
                        .font(.connectSubheading)
                        .foregroundStyle(.connectTextPrimary)
                        .padding(.horizontal, 20)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(Array(upcomingItems.enumerated()), id: \.offset) { _, item in
                                upcomingCard(emoji: item.0, title: item.1, subtitle: item.2)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.bottom, 24)

                // Activity Feed
                VStack(alignment: .leading, spacing: 12) {
                    Text("Recent Activity")
                        .font(.connectSubheading)
                        .foregroundStyle(.connectTextPrimary)
                        .padding(.horizontal, 20)

                    ForEach(Array(activityFeed.enumerated()), id: \.element.id) { index, item in
                        activityRow(item: item)
                            .padding(.horizontal, 20)
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 20)
                            .animation(.spring(response: 0.5).delay(Double(index) * 0.08), value: appeared)
                    }
                }
                .padding(.bottom, 100)
            }
        }
        .background(Color.connectWarmBg)
        .onAppear { withAnimation { appeared = true } }
    }

    private func upcomingCard(emoji: String, title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(emoji).font(.system(size: 24))
            Text(title)
                .font(.connectBodyMedium)
                .foregroundStyle(.connectTextPrimary)
                .lineLimit(1)
            Text(subtitle)
                .font(.connectCaption)
                .foregroundStyle(.connectTextSecondary)
        }
        .padding(16)
        .frame(width: 150)
        .background(Color.white)
        .cornerRadius(18)
        .shadow(color: .black.opacity(0.06), radius: 8)
    }

    private func activityRow(item: ActivityItem) -> some View {
        HStack(spacing: 14) {
            Text(item.emoji)
                .font(.system(size: 22))
                .frame(width: 48, height: 48)
                .background(item.color.opacity(0.12))
                .cornerRadius(14)

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.connectBodyMedium)
                    .foregroundStyle(.connectTextPrimary)
                Text(item.description)
                    .font(.connectCaption)
                    .foregroundStyle(.connectTextSecondary)
                    .lineLimit(2)
            }
            Spacer()
            Text(item.timeAgo)
                .font(.system(size: 10))
                .foregroundStyle(.connectTextSecondary)
        }
        .padding(14)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.04), radius: 6)
    }
}

#Preview {
    ActivitiesView()
        .environmentObject(AppState())
}
