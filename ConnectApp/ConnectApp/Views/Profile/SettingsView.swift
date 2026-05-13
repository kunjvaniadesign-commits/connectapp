import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State private var notificationsEnabled = true
    @State private var aiPromptsEnabled = true
    @State private var darkModeEnabled = false
    @State private var showDeleteAlert = false

    var body: some View {
        NavigationStack {
            List {
                // Notifications
                Section("Notifications") {
                    Toggle(isOn: $notificationsEnabled) {
                        settingLabel(icon: "bell.fill", label: "Push Notifications", color: .connectOrange)
                    }
                    .tint(.connectPink)
                    Toggle(isOn: $aiPromptsEnabled) {
                        settingLabel(icon: "sparkles", label: "AI Prompt Suggestions", color: .connectPurple)
                    }
                    .tint(.connectPink)
                }

                // Appearance
                Section("Appearance") {
                    Toggle(isOn: $darkModeEnabled) {
                        settingLabel(icon: "moon.fill", label: "Dark Mode", color: Color(hex: "#5C6BC0"))
                    }
                    .tint(.connectPink)
                }

                // Account
                Section("Account") {
                    Button {
                        // Export data
                    } label: {
                        settingLabel(icon: "square.and.arrow.up", label: "Export My Data", color: Color(hex: "#26A69A"))
                    }
                    .foregroundStyle(.connectTextPrimary)

                    Button {
                        showDeleteAlert = true
                    } label: {
                        settingLabel(icon: "trash.fill", label: "Delete Account", color: .red)
                    }
                    .foregroundStyle(.red)
                }

                // About
                Section("About") {
                    HStack {
                        settingLabel(icon: "info.circle.fill", label: "Version", color: .gray)
                        Spacer()
                        Text("1.0.0")
                            .font(.connectCaption)
                            .foregroundStyle(.connectTextSecondary)
                    }
                    Button {} label: {
                        settingLabel(icon: "doc.text.fill", label: "Privacy Policy", color: .gray)
                    }
                    .foregroundStyle(.connectTextPrimary)
                    Button {} label: {
                        settingLabel(icon: "doc.fill", label: "Terms of Service", color: .gray)
                    }
                    .foregroundStyle(.connectTextPrimary)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(.connectPink)
                }
            }
            .alert("Delete Account", isPresented: $showDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    appState.hasCompletedOnboarding = false
                    dismiss()
                }
            } message: {
                Text("Are you sure? This will permanently delete your account and all data.")
            }
        }
    }

    private func settingLabel(icon: String, label: String, color: Color) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(0.12))
                    .frame(width: 32, height: 32)
                Image(systemName: icon)
                    .font(.system(size: 15))
                    .foregroundStyle(color)
            }
            Text(label)
                .font(.connectBody)
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppState())
}
