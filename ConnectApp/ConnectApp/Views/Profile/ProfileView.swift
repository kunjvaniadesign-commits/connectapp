import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    let onNavigateToSettings: () -> Void
    @State private var appeared = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                // Profile Header
                profileHeader

                // Stats Row
                statsRow
                    .padding(.horizontal, 20)
                    .padding(.top, 20)

                // Menu Items
                VStack(spacing: 10) {
                    menuSection(title: "Account") {
                        menuRow(icon: "person.fill", label: "Edit Profile", color: .connectPink) {}
                        menuRow(icon: "bell.fill", label: "Notifications", color: .connectOrange) {}
                        menuRow(icon: "lock.fill", label: "Privacy", color: .connectPurple) {}
                    }

                    menuSection(title: "App") {
                        menuRow(icon: "heart.fill", label: "Relationship Settings", color: .connectPink) {}
                        menuRow(icon: "clock.fill", label: "Timezone", color: Color(hex: "#5C6BC0")) {}
                        menuRow(icon: "paintpalette.fill", label: "Appearance", color: Color(hex: "#26A69A")) {}
                    }

                    menuSection(title: "More") {
                        menuRow(icon: "questionmark.circle.fill", label: "Help & Support", color: .gray) {}
                        menuRow(icon: "star.fill", label: "Rate Connect", color: .connectOrange) {}
                        menuRow(icon: "gearshape.fill", label: "Settings", color: .gray) {
                            onNavigateToSettings()
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)

                Spacer(minLength: 100)
            }
        }
        .background(Color.connectWarmBg)
        .opacity(appeared ? 1 : 0)
        .onAppear { withAnimation(.easeOut(duration: 0.4)) { appeared = true } }
    }

    // MARK: - Profile Header
    private var profileHeader: some View {
        ZStack {
            LinearGradient.connectWarmSplash.ignoresSafeArea(edges: .top)

            VStack(spacing: 12) {
                // Avatar
                ZStack(alignment: .bottomTrailing) {
                    Circle()
                        .fill(LinearGradient.connectPinkToPurple)
                        .frame(width: 96, height: 96)
                        .shadow(color: .connectPink.opacity(0.4), radius: 16)
                        .overlay(
                            Text("Y")
                                .font(.system(size: 40, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white)
                        )
                    Circle()
                        .fill(.white)
                        .frame(width: 30, height: 30)
                        .overlay(
                            Image(systemName: "camera.fill")
                                .font(.system(size: 14))
                                .foregroundStyle(.connectPink)
                        )
                        .shadow(radius: 4)
                }

                Text("You")
                    .font(.connectHeading)
                    .foregroundStyle(.connectTextPrimary)
                Text("@yourhandle")
                    .font(.connectBody)
                    .foregroundStyle(.connectTextSecondary)

                // Partner badge
                HStack(spacing: 8) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(.connectPink)
                    Text("In a relationship with \(appState.partnerName)")
                        .font(.connectCaption)
                        .foregroundStyle(.connectTextSecondary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.8))
                .cornerRadius(20)
            }
            .padding(.vertical, 32)
        }
    }

    // MARK: - Stats
    private var statsRow: some View {
        HStack(spacing: 0) {
            statItem("42", label: "Days\ntogether")
            Divider().frame(height: 36)
            statItem("12", label: "Journal\nentries")
            Divider().frame(height: 36)
            statItem("8", label: "SyncPlay\nsessions")
        }
        .padding(.vertical, 16)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.06), radius: 8)
    }

    private func statItem(_ value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(.connectPink)
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.connectTextSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Menu Section
    private func menuSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.connectCaption)
                .foregroundStyle(.connectTextSecondary)
                .padding(.horizontal, 4)
            VStack(spacing: 0) {
                content()
            }
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.04), radius: 6)
        }
    }

    private func menuRow(icon: String, label: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(color.opacity(0.12))
                        .frame(width: 38, height: 38)
                    Image(systemName: icon)
                        .font(.system(size: 16))
                        .foregroundStyle(color)
                }
                Text(label)
                    .font(.connectBody)
                    .foregroundStyle(.connectTextPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundStyle(.connectTextSecondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 13)
            .overlay(Rectangle().fill(Color.gray.opacity(0.08)).frame(height: 0.5), alignment: .bottom)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ProfileView(onNavigateToSettings: {})
        .environmentObject(AppState())
}
