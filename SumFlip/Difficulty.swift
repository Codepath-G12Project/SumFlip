import Foundation

enum Difficulty: String, CaseIterable, Identifiable, Codable {
    case easy
    case medium
    case hard

    var id: Self { self }

    var title: String {
        rawValue.capitalized
    }

    var numberRange: ClosedRange<Int> {
        switch self {
        case .easy:
            return 1...10

        case .medium:
            return 1...20

        case .hard:
            return 1...50
        }
    }

    var cardCount: Int {
        switch self {
        case .easy:
            return 8

        case .medium:
            return 12

        case .hard:
            return 16
        }
    }

    var gameDuration: Int {
        switch self {
        case .easy:
            return 90

        case .medium:
            return 60

        case .hard:
            return 45
        }
    }

    var pointsPerMatch: Int {
        switch self {
        case .easy:
            return 10

        case .medium:
            return 15

        case .hard:
            return 25
        }
    }
}
