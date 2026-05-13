import SwiftUI

enum OnboardingStep {
    case splash, values, authGate, createProfile, signIn, permissions
}

struct ProfileData {
    var name: String = ""
    var email: String = ""
    var password: String = ""
    var partnerNickname: String = ""
}

struct SignInData {
    var email: String = ""
    var password: String = ""
}

struct OnboardingPermissions {
    var camera: Bool = false
    var microphone: Bool = false
    var notifications: Bool = false
    var aiPrompts: Bool = true
}

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @State private var step: OnboardingStep = .splash
    @State private var profileData = ProfileData()
    @State private var signInData = SignInData()
    @State private var permissions = OnboardingPermissions()
    @State private var showPassword = false
    @State private var nameError = ""
    @State private var emailError = ""
    @State private var passwordError = ""

    var body: some View {
        ZStack {
            Color.connectWarmBg.ignoresSafeArea()

            Group {
                switch step {
                case .splash:       SplashScreen(onNext: { withAnim { step = .values } })
                case .values:       ValuesScreen(onNext: { withAnim { step = .authGate } })
                case .authGate:     AuthGateScreen(
                                        onBack: { withAnim { step = .values } },
                                        onCreateProfile: { withAnim { step = .createProfile } },
                                        onSignIn: { withAnim { step = .signIn } }
                                    )
                case .createProfile: CreateProfileScreen(
                                        profileData: $profileData,
                                        showPassword: $showPassword,
                                        nameError: $nameError,
                                        emailError: $emailError,
                                        passwordError: $passwordError,
                                        onBack: { withAnim { step = .authGate } },
                                        onNext: { if validateProfile() { withAnim { step = .permissions } } }
                                    )
                case .signIn:       SignInScreen(
                                        signInData: $signInData,
                                        showPassword: $showPassword,
                                        emailError: $emailError,
                                        passwordError: $passwordError,
                                        onBack: { withAnim { step = .authGate } },
                                        onNext: { if validateSignIn() { withAnim { step = .permissions } } }
                                    )
                case .permissions:  PermissionsScreen(
                                        permissions: $permissions,
                                        onNext: {
                                            withAnimation(.easeInOut(duration: 0.4)) {
                                                appState.hasCompletedOnboarding = true
                                            }
                                        }
                                    )
                }
            }
            .transition(.asymmetric(
                insertion: .move(edge: .trailing).combined(with: .opacity),
                removal: .move(edge: .leading).combined(with: .opacity)
            ))
        }
    }

    private func withAnim(_ action: @escaping () -> Void) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { action() }
    }

    private func validateProfile() -> Bool {
        nameError = profileData.name.trimmingCharacters(in: .whitespaces).isEmpty ? "Name is required" : ""
        let emailRegex = #"^\S+@\S+\.\S+$"#
        emailError = profileData.email.trimmingCharacters(in: .whitespaces).isEmpty
            ? "Email is required"
            : (!NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: profileData.email) ? "Enter a valid email" : "")
        passwordError = profileData.password.isEmpty ? "Password is required"
            : (profileData.password.count < 8 ? "At least 8 characters" : "")
        return nameError.isEmpty && emailError.isEmpty && passwordError.isEmpty
    }

    private func validateSignIn() -> Bool {
        emailError = signInData.email.trimmingCharacters(in: .whitespaces).isEmpty ? "Email is required" : ""
        passwordError = signInData.password.isEmpty ? "Password is required" : ""
        return emailError.isEmpty && passwordError.isEmpty
    }
}

// MARK: - Splash Screen
struct SplashScreen: View {
    let onNext: () -> Void
    @State private var appeared = false

    var body: some View {
        ZStack {
            LinearGradient.connectWarmSplash.ignoresSafeArea()

            VStack(spacing: 24) {
                // Animated logo
                ZStack {
                    RoundedRectangle(cornerRadius: 28)
                        .fill(LinearGradient.connectPinkToPurple)
                        .frame(width: 96, height: 96)
                        .shadow(color: .connectPink.opacity(0.4), radius: 20, x: 0, y: 10)
                    Image(systemName: "heart.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(.white)
                }
                .scaleEffect(appeared ? 1 : 0.5)
                .rotationEffect(.degrees(appeared ? 0 : -10))
                .animation(.spring(response: 0.7, dampingFraction: 0.6).delay(0.2), value: appeared)

                Text("Connect")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(LinearGradient.connectPinkToPurple)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.5), value: appeared)

                Text("For long-distance couples")
                    .font(.connectSubheading)
                    .foregroundStyle(.connectTextSecondary)
                    .opacity(appeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.5).delay(0.8), value: appeared)
            }
        }
        .onAppear {
            appeared = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { onNext() }
        }
    }
}

// MARK: - Values Screen
struct ValuesScreen: View {
    let onNext: () -> Void
    @State private var appeared = false

    let values: [(icon: String, text: String, gradient: LinearGradient)] = [
        ("globe",         "Stay close anywhere",  .connectPinkToRed),
        ("message.fill",  "Fresh conversations",   .connectOrangeToYellow),
        ("heart.fill",    "Save memories",         .connectPurpleToIndigo)
    ]

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                Text("Perfect for couples")
                    .font(.connectLargeHeading)
                    .foregroundStyle(.connectTextPrimary)
                Text("Stay connected no matter the distance")
                    .font(.connectBody)
                    .foregroundStyle(.connectTextSecondary)
            }
            .padding(.top, 80)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : -20)
            .animation(.spring(response: 0.6).delay(0.1), value: appeared)

            Spacer()

            VStack(spacing: 28) {
                ForEach(Array(values.enumerated()), id: \.offset) { index, val in
                    HStack(spacing: 20) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(val.gradient)
                                .frame(width: 64, height: 64)
                                .shadow(color: .black.opacity(0.1), radius: 8)
                            Image(systemName: val.icon)
                                .font(.system(size: 26, weight: .medium))
                                .foregroundStyle(.white)
                        }
                        Text(val.text)
                            .font(.connectSubheading)
                            .foregroundStyle(.connectTextPrimary)
                        Spacer()
                    }
                    .opacity(appeared ? 1 : 0)
                    .offset(x: appeared ? 0 : -50)
                    .animation(.spring(response: 0.6).delay(0.3 + Double(index) * 0.15), value: appeared)
                }
            }
            .padding(.horizontal, 28)

            Spacer()

            Button(action: onNext) {
                HStack {
                    Text("Let's Connect 💞")
                        .font(.connectButton)
                }
            }
            .connectPrimaryButton()
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 30)
            .animation(.spring(response: 0.6).delay(0.9), value: appeared)
        }
        .onAppear { appeared = true }
    }
}

// MARK: - Auth Gate Screen
struct AuthGateScreen: View {
    let onBack: () -> Void
    let onCreateProfile: () -> Void
    let onSignIn: () -> Void
    @State private var appeared = false
    @State private var pulse = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: onBack) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                    .foregroundStyle(.connectTextSecondary)
                }
                Spacer()
            }
            .padding(.top, 12)
            .padding(.horizontal, 24)

            Spacer()

            // Logo animation
            ZStack {
                Circle()
                    .stroke(Color.connectPink.opacity(0.2), lineWidth: 2)
                    .frame(width: 140, height: 140)
                    .scaleEffect(pulse ? 1.15 : 1.0)
                    .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: pulse)

                RoundedRectangle(cornerRadius: 28)
                    .fill(LinearGradient.connectPinkToRed)
                    .frame(width: 96, height: 96)
                    .shadow(color: .connectPink.opacity(0.5), radius: 20)
                Image(systemName: "heart.fill")
                    .font(.system(size: 38))
                    .foregroundStyle(.white)
            }
            .padding(.bottom, 32)

            VStack(spacing: 8) {
                Text("Welcome to Connect 💞")
                    .font(.connectHeading)
                    .foregroundStyle(.connectTextPrimary)
                Text("Start fresh or jump back in")
                    .font(.connectBody)
                    .foregroundStyle(.connectTextSecondary)
            }
            .opacity(appeared ? 1 : 0)
            .animation(.easeOut(duration: 0.5).delay(0.2), value: appeared)

            Spacer()

            VStack(spacing: 16) {
                Button(action: onCreateProfile) {
                    HStack {
                        Image(systemName: "person.badge.plus")
                        Text("Create Profile")
                    }
                }
                .connectPrimaryButton()

                Button(action: onSignIn) {
                    HStack {
                        Image(systemName: "person.fill")
                        Text("Sign In")
                    }
                    .font(.connectButton)
                    .foregroundStyle(.connectPink)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.connectPink, lineWidth: 2)
                    )
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 30)
            .animation(.spring(response: 0.6).delay(0.4), value: appeared)
        }
        .onAppear { appeared = true; pulse = true }
    }
}

// MARK: - Create Profile Screen
struct CreateProfileScreen: View {
    @Binding var profileData: ProfileData
    @Binding var showPassword: Bool
    @Binding var nameError: String
    @Binding var emailError: String
    @Binding var passwordError: String
    let onBack: () -> Void
    let onNext: () -> Void
    @State private var appeared = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                HStack {
                    Button(action: onBack) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                            Text("Back")
                        }
                        .foregroundStyle(.connectTextSecondary)
                    }
                    Spacer()
                }

                VStack(spacing: 8) {
                    Text("Create your profile")
                        .font(.connectHeading)
                        .foregroundStyle(.connectTextPrimary)
                    Text("Tell us a bit about yourself")
                        .font(.connectBody)
                        .foregroundStyle(.connectTextSecondary)
                }

                // Avatar placeholder
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [Color.connectPinkLight, Color(hex: "#E1BEE7")],
                                            startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 80, height: 80)
                    Image(systemName: "camera.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(.connectPink)
                }
                .shadow(color: .black.opacity(0.1), radius: 8)

                // Form
                VStack(spacing: 16) {
                    ConnectTextField(label: "Name *", placeholder: "What should we call you?",
                                     text: $profileData.name, error: $nameError)
                    ConnectTextField(label: "Email *", placeholder: "your.email@example.com",
                                     text: $profileData.email, error: $emailError, keyboardType: .emailAddress)
                    ConnectSecureField(label: "Password *", placeholder: "Create a secure password",
                                       text: $profileData.password, showPassword: $showPassword, error: $passwordError)
                    ConnectTextField(label: "Partner nickname (optional)", placeholder: "What do you call them?",
                                     text: $profileData.partnerNickname, error: .constant(""))

                    HStack(spacing: 10) {
                        Image(systemName: "globe")
                            .foregroundStyle(.connectTextSecondary)
                        Text("Auto-detected: Your Local Timezone")
                            .font(.connectCaption)
                            .foregroundStyle(.connectTextSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(Color.gray.opacity(0.08))
                    .cornerRadius(12)
                }

                Button(action: onNext) {
                    HStack {
                        Text("Continue")
                        Image(systemName: "chevron.right")
                    }
                }
                .connectPrimaryButton(isDisabled: profileData.name.isEmpty || profileData.email.isEmpty || profileData.password.isEmpty)
                .disabled(profileData.name.isEmpty || profileData.email.isEmpty || profileData.password.isEmpty)
                .padding(.bottom, 32)
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
        }
        .opacity(appeared ? 1 : 0)
        .onAppear { withAnimation(.easeOut(duration: 0.4)) { appeared = true } }
    }
}

// MARK: - Sign In Screen
struct SignInScreen: View {
    @Binding var signInData: SignInData
    @Binding var showPassword: Bool
    @Binding var emailError: String
    @Binding var passwordError: String
    let onBack: () -> Void
    let onNext: () -> Void
    @State private var appeared = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                HStack {
                    Button(action: onBack) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                            Text("Back")
                        }
                        .foregroundStyle(.connectTextSecondary)
                    }
                    Spacer()
                }

                VStack(spacing: 8) {
                    Text("Welcome back")
                        .font(.connectHeading)
                        .foregroundStyle(.connectTextPrimary)
                    Text("Sign in to your account")
                        .font(.connectBody)
                        .foregroundStyle(.connectTextSecondary)
                }
                .padding(.top, 16)

                VStack(spacing: 16) {
                    ConnectTextField(label: "Email", placeholder: "your.email@example.com",
                                     text: $signInData.email, error: $emailError, keyboardType: .emailAddress)
                    ConnectSecureField(label: "Password", placeholder: "Enter your password",
                                       text: $signInData.password, showPassword: $showPassword, error: $passwordError)
                }

                // Divider
                HStack {
                    Rectangle().fill(Color.gray.opacity(0.2)).frame(height: 1)
                    Text("or continue with").font(.connectCaption).foregroundStyle(.connectTextSecondary).padding(.horizontal, 8)
                    Rectangle().fill(Color.gray.opacity(0.2)).frame(height: 1)
                }

                HStack(spacing: 16) {
                    ssoButton(title: "Google", icon: "g.circle.fill")
                    ssoButton(title: "Apple", icon: "apple.logo")
                }

                Button(action: onNext) {
                    HStack {
                        Text("Sign In")
                        Image(systemName: "chevron.right")
                    }
                }
                .connectPrimaryButton(isDisabled: signInData.email.isEmpty || signInData.password.isEmpty)
                .disabled(signInData.email.isEmpty || signInData.password.isEmpty)
                .padding(.bottom, 32)
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
        }
        .opacity(appeared ? 1 : 0)
        .onAppear { withAnimation(.easeOut(duration: 0.4)) { appeared = true } }
    }

    private func ssoButton(title: String, icon: String) -> some View {
        Button(action: {}) {
            HStack {
                Image(systemName: icon)
                Text(title).font(.connectBodyMedium)
            }
            .foregroundStyle(.connectTextPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1.5)
            )
        }
    }
}

// MARK: - Permissions Screen
struct PermissionsScreen: View {
    @Binding var permissions: OnboardingPermissions
    let onNext: () -> Void
    @State private var appeared = false

    struct PermItem: Identifiable {
        let id = UUID()
        let icon: String; let title: String; let description: String
        var key: WritableKeyPath<OnboardingPermissions, Bool>
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                Text("Enable features")
                    .font(.connectHeading)
                    .foregroundStyle(.connectTextPrimary)
                Text("We'll need a few permissions for the best experience")
                    .font(.connectBody)
                    .foregroundStyle(.connectTextSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 60)
            .padding(.horizontal, 24)

            Spacer()

            VStack(spacing: 14) {
                permRow(icon: "camera.fill", title: "Camera",
                        description: "Take photos for your shared journal",
                        isOn: $permissions.camera)
                permRow(icon: "mic.fill", title: "Microphone",
                        description: "Send voice messages during SyncPlay",
                        isOn: $permissions.microphone)
                permRow(icon: "bell.fill", title: "Notifications",
                        description: "Get notified when your partner sends you something",
                        isOn: $permissions.notifications)
                permRow(icon: "sparkles", title: "AI Prompts",
                        description: "Get personalized conversation starters",
                        isOn: $permissions.aiPrompts)
            }
            .padding(.horizontal, 24)

            Spacer()

            VStack(spacing: 12) {
                Button(action: onNext) {
                    HStack {
                        Text("Continue")
                        Image(systemName: "chevron.right")
                    }
                }
                .connectPrimaryButton()

                Text("You can change these permissions later in Settings")
                    .font(.connectCaption)
                    .foregroundStyle(.connectTextSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
        .opacity(appeared ? 1 : 0)
        .onAppear { withAnimation(.easeOut(duration: 0.4)) { appeared = true } }
    }

    private func permRow(icon: String, title: String, description: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.connectPinkLight.opacity(0.6))
                    .frame(width: 48, height: 48)
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(.connectPink)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.connectBodyMedium).foregroundStyle(.connectTextPrimary)
                Text(description).font(.connectCaption).foregroundStyle(.connectTextSecondary)
            }
            Spacer()
            Toggle("", isOn: isOn)
                .tint(.connectPink)
                .labelsHidden()
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
    }
}

// MARK: - Shared Form Components
struct ConnectTextField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    @Binding var error: String
    var keyboardType: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.connectCaption).foregroundStyle(.connectTextPrimary)
            TextField(placeholder, text: $text)
                .keyboardType(keyboardType)
                .autocorrectionDisabled()
                .textInputAutocapitalization(keyboardType == .emailAddress ? .never : .words)
                .padding(.horizontal, 14)
                .frame(height: 48)
                .background(Color.white)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(error.isEmpty ? Color.gray.opacity(0.25) : Color.red, lineWidth: 1.5)
                )
            if !error.isEmpty {
                Text(error).font(.connectCaption).foregroundStyle(.red)
            }
        }
    }
}

struct ConnectSecureField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    @Binding var showPassword: Bool
    @Binding var error: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.connectCaption).foregroundStyle(.connectTextPrimary)
            HStack {
                if showPassword {
                    TextField(placeholder, text: $text)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                } else {
                    SecureField(placeholder, text: $text)
                }
                Button {
                    showPassword.toggle()
                } label: {
                    Image(systemName: showPassword ? "eye.slash" : "eye")
                        .foregroundStyle(.connectTextSecondary)
                }
                .padding(.trailing, 4)
            }
            .padding(.horizontal, 14)
            .frame(height: 48)
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(error.isEmpty ? Color.gray.opacity(0.25) : Color.red, lineWidth: 1.5)
            )
            if !error.isEmpty {
                Text(error).font(.connectCaption).foregroundStyle(.red)
            }
        }
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AppState())
}
