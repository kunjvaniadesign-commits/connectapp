import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        if !appState.hasCompletedOnboarding {
            OnboardingView()
                .transition(.opacity)
        } else {
            MainTabView()
                .transition(.opacity)
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    @State private var navigateToSettings = false

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $appState.currentTab) {
                HomeView()
                    .tag(AppTab.home)

                ChatView()
                    .tag(AppTab.chat)

                ActivitiesView()
                    .tag(AppTab.activities)

                ProfileView(onNavigateToSettings: { navigateToSettings = true })
                    .tag(AppTab.profile)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.spring(response: 0.35, dampingFraction: 0.75), value: appState.currentTab)

            // Custom Bottom Navigation Bar
            BottomTabBar()

            // Notifications Overlay
            if appState.showNotificationsOverlay {
                NotificationsOverlay()
                    .zIndex(100)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .sheet(isPresented: $navigateToSettings) {
            SettingsView()
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: appState.showNotificationsOverlay)
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
}
