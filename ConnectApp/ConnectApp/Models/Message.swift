import Foundation

struct Message: Identifiable, Equatable {
    let id: String
    var text: String
    var sender: MessageSender
    var timestamp: Date
    var type: MessageType
    var isFromPrompt: Bool

    init(id: String = UUID().uuidString, text: String, sender: MessageSender,
         timestamp: Date = Date(), type: MessageType = .text, isFromPrompt: Bool = false) {
        self.id = id
        self.text = text
        self.sender = sender
        self.timestamp = timestamp
        self.type = type
        self.isFromPrompt = isFromPrompt
    }
}

enum MessageSender: String {
    case you, partner
}

enum MessageType: String {
    case text, heart, prompt
}

enum PartnerMood: String, CaseIterable {
    case happy, tired, busy, sad, playful, loving

    var emoji: String {
        switch self {
        case .happy: return "😊"
        case .tired: return "😴"
        case .busy: return "💼"
        case .sad: return "🥺"
        case .playful: return "😜"
        case .loving: return "🥰"
        }
    }
}
