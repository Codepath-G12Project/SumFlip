import Foundation

struct NumberCard: Identifiable, Equatable, Hashable {
    let id: UUID
    let value: Int
    var isFaceUp: Bool
    var isMatched: Bool
    var feedback: CardFeedback

    init(
        id: UUID = UUID(),
        value: Int,
        isFaceUp: Bool = false,
        isMatched: Bool = false,
        feedback: CardFeedback = .none
    ) {
        self.id = id
        self.value = value
        self.isFaceUp = isFaceUp
        self.isMatched = isMatched
        self.feedback = feedback
    }
}

enum CardFeedback: Hashable {
    case none
    case correct
    case incorrect
}
