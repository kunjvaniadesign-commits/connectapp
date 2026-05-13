import Foundation
import SwiftUI

// MARK: - Date Helpers
extension Date {
    func timeString() -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }

    func relativeDateLabel() -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(self) { return "Today" }
        if calendar.isDateInYesterday(self) { return "Yesterday" }
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: self)
    }

    func fullDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter.string(from: self)
    }
}

// MARK: - Greeting helper
func timeBasedGreeting() -> String {
    let hour = Calendar.current.component(.hour, from: Date())
    if hour < 12 { return "Good morning" }
    if hour < 17 { return "Good afternoon" }
    return "Good evening"
}

// MARK: - Haptic feedback
func lightHaptic() {
    let generator = UIImpactFeedbackGenerator(style: .light)
    generator.impactOccurred()
}

func mediumHaptic() {
    let generator = UIImpactFeedbackGenerator(style: .medium)
    generator.impactOccurred()
}

func successHaptic() {
    let generator = UINotificationFeedbackGenerator()
    generator.notificationOccurred(.success)
}

// MARK: - View Extension: Conditional modifier
extension View {
    @ViewBuilder
    func `if`<Transform: View>(_ condition: Bool, transform: (Self) -> Transform) -> some View {
        if condition { transform(self) }
        else { self }
    }
}

// MARK: - Chat response engine
struct ChatResponseEngine {
    static func generateResponse(for message: String, mood: PartnerMood) -> String {
        let msg = message.lowercased()
        var response = pickResponse(for: msg)
        return adjustForMood(response, mood: mood)
    }

    private static func pickResponse(for msg: String) -> String {
        if msg.contains("good morning") || msg.contains("morning") {
            return ["morning sunshine ☀️ hope you slept well",
                    "good morning beautiful 💕",
                    "morniiing 🌅 love waking up to your messages"].randomElement()!
        }
        if msg.contains("good night") || msg.contains("night") {
            return ["good night, dream of me 💤",
                    "sweet dreams love 💕",
                    "night night beautiful ✨ sleep tight"].randomElement()!
        }
        if msg.contains("hi") || msg.contains("hey") || msg.contains("hello") {
            return ["hey gorgeous 💕", "hi baby! missed you",
                    "hey you ✨ how's your day?", "hiiii 🥰"].randomElement()!
        }
        if msg.contains("how are you") || msg.contains("how r u") {
            return ["I'm okay, just tired today. you?",
                    "doing better now that I'm talking to you 💕",
                    "it's one of those days I wish we were together 😌"].randomElement()!
        }
        if msg.contains("miss you") || msg.contains("missing you") {
            return ["miss you more 💖 counting down the days",
                    "I know... this distance is hard but we got this 💪",
                    "miss you too baby... 12 more days!"].randomElement()!
        }
        if msg.contains("love you") {
            return ["love you more 💖 always",
                    "love you to the moon and back babe",
                    "I love you too... so so much 🥰"].randomElement()!
        }
        if msg.contains("hug") {
            return ["sending a big virtual hug 🫶",
                    "hugging you back so tight right now",
                    "wish I could give you a real hug 🤗"].randomElement()!
        }
        if msg.contains("movie") || msg.contains("watch") {
            return ["we should finish that episode tonight 🎬",
                    "movie night soon? I have some ideas 🍿",
                    "SyncPlay date this weekend?"].randomElement()!
        }
        if Bool.random() {
            return ["you're too cute when you try to sound serious 😂",
                    "come here, I'll fix that mood 💕",
                    "stop being so adorable, I can't handle it"].randomElement()!
        }
        return ["we'll be together soon, promise",
                "everything's going to be okay baby",
                "I'm here for you, always 💕"].randomElement()!
    }

    private static func adjustForMood(_ response: String, mood: PartnerMood) -> String {
        switch mood {
        case .tired:   return response.replacingOccurrences(of: "!", with: "...")
        case .playful: return response + " 😜"
        case .loving:  return response + " 💖💖"
        default:       return response
        }
    }
}
