import Foundation

struct Prompt: Identifiable {
    let id: String
    var text: String
    var category: String
    var categoryEmoji: String
    var upvotes: Int
    var downvotes: Int

    init(id: String = UUID().uuidString, text: String, category: String,
         categoryEmoji: String, upvotes: Int = 0, downvotes: Int = 0) {
        self.id = id
        self.text = text
        self.category = category
        self.categoryEmoji = categoryEmoji
        self.upvotes = upvotes
        self.downvotes = downvotes
    }
}

extension Prompt {
    static let samples: [Prompt] = [
        Prompt(text: "What's the best thing that happened to you today?",
               category: "Daily Check-in", categoryEmoji: "☀️", upvotes: 24, downvotes: 1),
        Prompt(text: "If we could have a perfect date night right now, what would we do?",
               category: "Romantic", categoryEmoji: "💕", upvotes: 18, downvotes: 0),
        Prompt(text: "Tell me something you've been thinking about lately",
               category: "Deep Talk", categoryEmoji: "💭", upvotes: 31, downvotes: 2),
        Prompt(text: "What's something small that made you smile this week?",
               category: "Gratitude", categoryEmoji: "😊", upvotes: 15, downvotes: 0),
        Prompt(text: "What's a memory of us that you replay often?",
               category: "Memories", categoryEmoji: "🌟", upvotes: 42, downvotes: 1),
        Prompt(text: "If you could teleport to me right now, what would you want to do?",
               category: "Fun", categoryEmoji: "✨", upvotes: 28, downvotes: 3),
        Prompt(text: "What's one thing you're looking forward to about our next meetup?",
               category: "Future Plans", categoryEmoji: "🗓️", upvotes: 19, downvotes: 0),
        Prompt(text: "Tell me something you appreciate about me that you don't say often",
               category: "Appreciation", categoryEmoji: "💖", upvotes: 35, downvotes: 0)
    ]
}
