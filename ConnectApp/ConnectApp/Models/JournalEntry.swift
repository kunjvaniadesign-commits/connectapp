import Foundation

struct JournalEntry: Identifiable, Equatable {
    let id: String
    var title: String
    var content: String
    var date: Date
    var mood: String
    var location: String?
    var entryType: JournalEntryType
    var isFavorite: Bool
    var photoCount: Int

    init(id: String = UUID().uuidString, title: String, content: String, date: Date = Date(),
         mood: String = "🥰", location: String? = nil, entryType: JournalEntryType = .meetup,
         isFavorite: Bool = false, photoCount: Int = 0) {
        self.id = id
        self.title = title
        self.content = content
        self.date = date
        self.mood = mood
        self.location = location
        self.entryType = entryType
        self.isFavorite = isFavorite
        self.photoCount = photoCount
    }
}

enum JournalEntryType: String, CaseIterable {
    case meetup = "Meetup"
    case call = "Call"
    case milestone = "Milestone"
    case memory = "Memory"

    var emoji: String {
        switch self {
        case .meetup: return "🤝"
        case .call: return "📞"
        case .milestone: return "🎉"
        case .memory: return "💝"
        }
    }
}

// Sample data
extension JournalEntry {
    static let samples: [JournalEntry] = [
        JournalEntry(
            title: "Weekend in NYC",
            content: "Best weekend ever — explored Central Park, had amazing pizza at that little spot near Times Square, and just walked around talking for hours. Time flies when we're together.",
            date: Calendar.current.date(byAdding: .day, value: -14, to: Date())!,
            mood: "🥰",
            location: "New York, NY",
            entryType: .meetup,
            isFavorite: true,
            photoCount: 12
        ),
        JournalEntry(
            title: "Late night FaceTime",
            content: "Couldn't sleep and called on a whim — we ended up talking for 3 hours about everything and nothing. These are the moments I treasure most.",
            date: Calendar.current.date(byAdding: .day, value: -3, to: Date())!,
            mood: "😊",
            entryType: .call,
            photoCount: 0
        ),
        JournalEntry(
            title: "6 month anniversary 🎉",
            content: "Half a year of making this work across the distance. Sent each other care packages and had a virtual dinner date. So proud of us.",
            date: Calendar.current.date(byAdding: .month, value: -1, to: Date())!,
            mood: "🎉",
            entryType: .milestone,
            isFavorite: true,
            photoCount: 5
        )
    ]
}
