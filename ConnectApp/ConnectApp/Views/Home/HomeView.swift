import SwiftUI

struct HomeView: View {
    @EnvironmentObject var appState: AppState
    @State private var showMoodModal = false
    @State private var showLoveNoteModal = false
    @State private var showLoveLetterModal = false
    @State private var showHugAnimation = false
    @State private var currentPromptIndex = 0
    @State private var appeared = false
    @State private var tapCount = 0

    let timer = Timer.publish(every: 4, on: .main, in: .common).autoconnect()

    struct PromptSuggestion {
        let text: String
        let gradient: LinearGradient
        let icon: String
    }

    let promptSuggestions: [PromptSuggestion] = [
        PromptSuggestion(text: "Ask about their goals 🌱",
                         gradient: LinearGradient(colors: [Color(hex: "#66BB6A"), Color(hex: "#26A69A")], startPoint: .leading, endPoint: .trailing),
                         icon: "lightbulb.fill"),
        PromptSuggestion(text: "Share something you're grateful for 💖",
                         gradient: LinearGradient(colors: [Color(hex: "#F48FB1"), Color(hex: "#EF9A9A")], startPoint: .leading, endPoint: .trailing),
                         icon: "heart.fill"),
        PromptSuggestion(text: "Tell them your fave thing about them 💌",
                         gradient: LinearGradient(colors: [Color(hex: "#CE93D8"), Color(hex: "#9FA8DA")], startPoint: .leading, endPoint: .trailing),
                         icon: "paperplane.fill")
    ]

    var meetupGradient: LinearGradient {
        let days = appState.daysUntilMeetup
        if days <= 7  { return LinearGradient(colors: [Color(hex: "#66BB6A"), Color(hex: "#26A69A")], startPoint: .leading, endPoint: .trailing) }
        if days <= 14 { return LinearGradient(colors: [Color(hex: "#F48FB1"), Color(hex: "#FFCC80")], startPoint: .leading, endPoint: .trailing) }
        return LinearGradient(colors: [Color(hex: "#EF5350"), Color(hex: "#F48FB1")], startPoint: .leading, endPoint: .trailing)
    }

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Notification Bell Header
                    headerBar

                    // Hero: Avatar + Greeting + Meetup Counter
                    heroSection

                    // Recommended Prompts
                    promptsSection

                    // For You
                    forYouSection

                    // Activities Grid
                    activitiesGrid

                    // Quick Actions
                    quickActions

                    Spacer(minLength: 100) // Bottom nav clearance
                }
            }

            // Overlays
            if showHugAnimation {
                HugAnimationView(isVisible: showHugAnimation) {
                    showHugAnimation = false
                }
                .zIndex(10)
            }
        }
        .sheet(isPresented: $showMoodModal)     { MoodCheckSheet() }
        .sheet(isPresented: $showLoveNoteModal) { LoveNoteSheet() }
        .sheet(isPresented: $showLoveLetterModal) { LoveLetterSheet() }
        .onReceive(timer) { _ in
            withAnimation(.easeInOut(duration: 0.4)) {
                currentPromptIndex = (currentPromptIndex + 1) % promptSuggestions.count
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) { appeared = true }
        }
    }

    // MARK: - Header
    private var headerBar: some View {
        HStack {
            Button {
                withAnimation { appState.showNotificationsOverlay = true }
            } label: {
                ZStack(alignment: .topTrailing) {
                    Circle()
                        .fill(.white)
                        .frame(width: 46, height: 46)
                        .shadow(color: .black.opacity(0.08), radius: 8)
                    Image(systemName: "bell.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(.gray.opacity(0.7))
                    Circle()
                        .fill(Color.connectPink)
                        .frame(width: 10, height: 10)
                        .offset(x: 2, y: -2)
                }
            }
            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : -20)
        .animation(.spring(response: 0.6).delay(0.1), value: appeared)
    }

    // MARK: - Hero Section
    private var heroSection: some View {
        VStack(spacing: 20) {
            // Greeting
            VStack(spacing: 4) {
                Text("\(timeBasedGreeting()) 💞")
                    .font(.connectHeading)
                    .foregroundStyle(.connectTextPrimary)
                Text(appState.isPartnerOnline
                     ? "\(appState.partnerName) is online now"
                     : "\(appState.partnerName) was last seen 2 min ago")
                    .font(.connectBody)
                    .foregroundStyle(.connectTextSecondary)
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : -20)
            .animation(.spring(response: 0.7).delay(0.2), value: appeared)

            // Avatar
            avatarButton
                .opacity(appeared ? 1 : 0)
                .animation(.spring(response: 0.7).delay(0.3), value: appeared)

            // Meetup Counter
            Button {
                withAnimation { appState.currentTab = .activities }
            } label: {
                Text("\(appState.daysUntilMeetup) days till next meet 💗")
                    .font(.connectBodyMedium)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(meetupGradient)
                    .cornerRadius(30)
                    .shadow(color: .connectPink.opacity(0.3), radius: 10)
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 20)
            .animation(.spring(response: 0.7).delay(0.5), value: appeared)
        }
        .padding(.vertical, 20)
    }

    @State private var avatarScale: CGFloat = 1.0
    @State private var glowPulse = false

    private var avatarButton: some View {
        Button {
            handleAvatarTap()
        } label: {
            ZStack {
                // Glow ring
                Circle()
                    .fill(LinearGradient(colors: [.connectPink.opacity(0.3), .connectPurple.opacity(0.3)],
                                        startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 148, height: 148)
                    .blur(radius: 10)
                    .scaleEffect(glowPulse ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: glowPulse)

                // Avatar circle
                Circle()
                    .fill(LinearGradient.connectPinkToPurple)
                    .frame(width: 128, height: 128)
                    .shadow(color: .connectPink.opacity(0.4), radius: 16)
                    .overlay(
                        Text(String(appState.partnerName.prefix(1)))
                            .font(.system(size: 48, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                    )

                // Online indicator
                if appState.isPartnerOnline {
                    Circle()
                        .fill(Color(hex: "#4CAF50"))
                        .frame(width: 24, height: 24)
                        .overlay(Circle().stroke(Color.white, lineWidth: 3))
                        .offset(x: 44, y: 44)
                }

                // Mood indicator
                Text(appState.partnerMoodEmoji)
                    .font(.system(size: 22))
                    .background(Circle().fill(.white).frame(width: 40, height: 40).shadow(color: .black.opacity(0.1), radius: 4))
                    .offset(x: 48, y: -48)
            }
        }
        .buttonStyle(.plain)
        .scaleEffect(avatarScale)
        .onAppear { glowPulse = true }
    }

    private func handleAvatarTap() {
        lightHaptic()
        let newCount = tapCount + 1
        tapCount = newCount
        if newCount == 2 {
            tapCount = 0
            showHugAnimation = true
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                if tapCount == 1 { showLoveLetterModal = true }
                tapCount = 0
            }
        }
    }

    // MARK: - Prompts
    private var promptsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recommended Prompts")
                .font(.connectSubheading)
                .foregroundStyle(.connectTextPrimary)
                .padding(.horizontal, 24)

            let prompt = promptSuggestions[currentPromptIndex]
            Button {
                appState.pendingPrompt = prompt.text
                appState.currentTab = .chat
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: prompt.icon)
                        .font(.system(size: 18))
                        .foregroundStyle(.white)
                    Text(prompt.text)
                        .font(.connectBodyMedium)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                    Spacer()
                }
                .padding(20)
                .frame(maxWidth: .infinity)
                .background(prompt.gradient)
                .cornerRadius(20)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
            }
            .padding(.horizontal, 24)
            .id(currentPromptIndex)
            .transition(.asymmetric(
                insertion: .move(edge: .trailing).combined(with: .opacity),
                removal: .move(edge: .leading).combined(with: .opacity)
            ))
        }
        .padding(.bottom, 24)
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 30)
        .animation(.spring(response: 0.6).delay(0.5), value: appeared)
    }

    // MARK: - For You Cards
    private var forYouSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("For You")
                .font(.connectSubheading)
                .foregroundStyle(.connectTextPrimary)
                .padding(.horizontal, 24)

            VStack(spacing: 14) {
                featureCard(
                    icon: "play.fill",
                    title: "Start a SyncPlay session 🎬",
                    subtitle: "Watch something together tonight",
                    gradient: LinearGradient(colors: [.connectPink, Color(hex: "#EF5350")], startPoint: .leading, endPoint: .trailing),
                    action: { /* Navigate to SyncPlay */ }
                )
                featureCard(
                    icon: "book.fill",
                    title: "Document your last meeting 📔",
                    subtitle: "Add to your Meet Journal",
                    gradient: LinearGradient.connectPurpleToIndigo,
                    action: { /* Navigate to Journal */ }
                )
            }
            .padding(.horizontal, 24)
        }
        .padding(.bottom, 24)
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 30)
        .animation(.spring(response: 0.6).delay(0.7), value: appeared)
    }

    private func featureCard(icon: String, title: String, subtitle: String,
                             gradient: LinearGradient, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.2))
                        .frame(width: 48, height: 48)
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.connectBodyMedium)
                        .foregroundStyle(.white)
                    Text(subtitle)
                        .font(.connectCaption)
                        .foregroundStyle(.white.opacity(0.85))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.7))
            }
            .padding(20)
            .background(gradient)
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.12), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Activities Grid
    struct Activity {
        let name: String; let icon: String; let gradient: LinearGradient
        let isEnabled: Bool; let tab: AppTab?
    }

    private let activities: [Activity] = [
        Activity(name: "SyncPlay", icon: "play.fill",
                 gradient: LinearGradient(colors: [Color(hex: "#F06292"), Color(hex: "#EF5350")], startPoint: .topLeading, endPoint: .bottomTrailing),
                 isEnabled: true, tab: nil),
        Activity(name: "Smart Prompts", icon: "lightbulb.fill",
                 gradient: LinearGradient(colors: [Color(hex: "#FFA726"), Color(hex: "#FDD835")], startPoint: .topLeading, endPoint: .bottomTrailing),
                 isEnabled: true, tab: nil),
        Activity(name: "Meet Journal", icon: "book.fill",
                 gradient: LinearGradient(colors: [Color(hex: "#AB47BC"), Color(hex: "#5C6BC0")], startPoint: .topLeading, endPoint: .bottomTrailing),
                 isEnabled: true, tab: nil),
        Activity(name: "Daily Question", icon: "questionmark.circle.fill",
                 gradient: LinearGradient(colors: [Color.gray.opacity(0.4), Color.gray.opacity(0.4)], startPoint: .leading, endPoint: .trailing),
                 isEnabled: false, tab: nil),
        Activity(name: "Shared Goals", icon: "target",
                 gradient: LinearGradient(colors: [Color.gray.opacity(0.4), Color.gray.opacity(0.4)], startPoint: .leading, endPoint: .trailing),
                 isEnabled: false, tab: nil)
    ]

    private var activitiesGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Activities")
                .font(.connectSubheading)
                .foregroundStyle(.connectTextPrimary)
                .padding(.horizontal, 24)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                      spacing: 12) {
                ForEach(Array(activities.prefix(3).enumerated()), id: \.offset) { _, activity in
                    activityCell(activity)
                }
            }
            .padding(.horizontal, 24)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(Array(activities.dropFirst(3).enumerated()), id: \.offset) { _, activity in
                    activityCellDisabled(activity)
                }
            }
            .padding(.horizontal, 24)
        }
        .padding(.bottom, 24)
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 30)
        .animation(.spring(response: 0.6).delay(0.9), value: appeared)
    }

    private func activityCell(_ activity: Activity) -> some View {
        Button(action: { lightHaptic() }) {
            VStack(spacing: 6) {
                Image(systemName: activity.icon)
                    .font(.system(size: 26, weight: .medium))
                    .foregroundStyle(.white)
                Text(activity.name)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 96)
            .background(activity.gradient)
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }

    private func activityCellDisabled(_ activity: Activity) -> some View {
        VStack(spacing: 6) {
            Image(systemName: activity.icon)
                .font(.system(size: 26, weight: .medium))
                .foregroundStyle(.gray.opacity(0.5))
            Text(activity.name)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.gray.opacity(0.5))
                .multilineTextAlignment(.center)
            HStack(spacing: 3) {
                Image(systemName: "clock")
                    .font(.system(size: 9))
                Text("Soon")
                    .font(.system(size: 10))
            }
            .foregroundStyle(.gray.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 96)
        .background(Color.gray.opacity(0.08))
        .cornerRadius(20)
    }

    // MARK: - Quick Actions
    private var quickActions: some View {
        HStack(spacing: 16) {
            quickActionButton(icon: "face.smiling.fill", color: LinearGradient.connectPinkToRed) {
                showMoodModal = true
            }
            quickActionButton(icon: "paperplane.fill", color: LinearGradient.connectOrangeToYellow) {
                showLoveNoteModal = true
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.6).delay(1.0), value: appeared)
    }

    private func quickActionButton(icon: String, color: LinearGradient, action: @escaping () -> Void) -> some View {
        Button(action: { action(); lightHaptic() }) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(color)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HomeView()
        .environmentObject(AppState())
}
