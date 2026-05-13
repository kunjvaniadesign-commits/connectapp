import SwiftUI

struct NotificationsOverlay: View {
    @EnvironmentObject var appState: AppState

    struct NotificationItem: Identifiable {
        let id = UUID()
        let emoji: String; let title: String; let body: String; let timeAgo: String
    }

    let notifications: [NotificationItem] = [
        NotificationItem(emoji: "🤗", title: "Alex sent you a hug!", body: "Tap to respond with a hug back", timeAgo: "2 min ago"),
        NotificationItem(emoji: "✨", title: "New Smart Prompt", body: "What's something you've been thinking about?", timeAgo: "1 hr ago"),
        NotificationItem(emoji: "💌", title: "You have a Love Note", body: "Alex wrote you a message — tap to read", timeAgo: "3 hrs ago"),
        NotificationItem(emoji: "📔", title: "Journal Reminder", body: "You haven't added an entry in a while", timeAgo: "Yesterday"),
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation { appState.showNotificationsOverlay = false }
                }

            VStack(spacing: 0) {
                // Handle bar
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.gray.opacity(0.4))
                    .frame(width: 40, height: 5)
                    .padding(.top, 12)

                // Title row
                HStack {
                    Text("Notifications")
                        .font(.connectHeading)
                        .foregroundStyle(.connectTextPrimary)
                    Spacer()
                    Button {
                        withAnimation { appState.showNotificationsOverlay = false }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(.gray.opacity(0.5))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 12)

                // List
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(notifications) { item in
                            notificationRow(item)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
            .background(Color.connectWarmBg)
            .cornerRadius(28, corners: [.topLeft, .topRight])
            .frame(maxHeight: UIScreen.main.bounds.height * 0.65)
        }
    }

    private func notificationRow(_ item: NotificationItem) -> some View {
        HStack(spacing: 14) {
            Text(item.emoji)
                .font(.system(size: 22))
                .frame(width: 48, height: 48)
                .background(Color.connectPinkLight.opacity(0.4))
                .cornerRadius(14)

            VStack(alignment: .leading, spacing: 3) {
                Text(item.title)
                    .font(.connectBodyMedium)
                    .foregroundStyle(.connectTextPrimary)
                Text(item.body)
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
        .shadow(color: .black.opacity(0.04), radius: 4)
    }
}

// MARK: - Corner radius helper
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners,
                                cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

#Preview {
    NotificationsOverlay()
        .environmentObject(AppState())
}
