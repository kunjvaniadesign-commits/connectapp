import SwiftUI

struct BottomTabBar: View {
    @EnvironmentObject var appState: AppState
    @Namespace private var namespace

    struct TabItem {
        let tab: AppTab
        let icon: String
        let label: String
    }

    let tabs: [TabItem] = [
        TabItem(tab: .home,       icon: "house.fill",       label: "Home"),
        TabItem(tab: .chat,       icon: "message.fill",     label: "Chat"),
        TabItem(tab: .activities, icon: "bolt.heart.fill",  label: "Activities"),
        TabItem(tab: .profile,    icon: "person.fill",      label: "Profile"),
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(tabs.enumerated()), id: \.offset) { index, item in
                tabButton(item: item, index: index)
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 12)
        .padding(.bottom, 28) // safe area
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: -4)
                .ignoresSafeArea()
        )
        .overlay(
            Rectangle()
                .frame(height: 0.5)
                .foregroundStyle(Color.connectPink.opacity(0.15)),
            alignment: .top
        )
    }

    @ViewBuilder
    private func tabButton(item: TabItem, index: Int) -> some View {
        let isActive = appState.currentTab == item.tab

        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                appState.currentTab = item.tab
            }
            lightHaptic()
        } label: {
            ZStack {
                if isActive {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.connectPinkLighter)
                        .matchedGeometryEffect(id: "activeTab", in: namespace)
                }
                Image(systemName: item.icon)
                    .font(.system(size: 22, weight: isActive ? .bold : .regular))
                    .foregroundStyle(isActive ? .connectPink : .connectTextSecondary)
                    .scaleEffect(isActive ? 1.1 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isActive)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.35, dampingFraction: 0.75), value: index)
    }
}

#Preview {
    VStack {
        Spacer()
        BottomTabBar()
    }
    .environmentObject(AppState())
}
