import SwiftUI

class AppState: ObservableObject {
    @Published var hasCompletedOnboarding: Bool = false
    @Published var currentTab: AppTab = .home
    @Published var showNotificationsOverlay: Bool = false
    @Published var pendingPrompt: String = ""

    // Partner info (mock data)
    let partnerName: String = "Alex"
    let isPartnerOnline: Bool = true
    let partnerMoodEmoji: String = "🥰"
    let daysUntilMeetup: Int = 12
}

enum AppTab: Hashable {
    case home, chat, activities, profile
}
