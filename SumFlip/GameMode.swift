import Foundation

enum GameMode: String, CaseIterable, Identifiable, Codable {
    case singlePlayer
    case twoPlayer

    var id: Self { self }

    var title: String {
        switch self {
        case .singlePlayer:
            return "Single Player"

        case .twoPlayer:
            return "Two Player"
        }
    }
}
