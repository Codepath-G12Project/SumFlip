import Foundation

struct GameSettings: Hashable, Codable {
    var operation: MathOperation = .addition
    var difficulty: Difficulty = .easy
    var gameMode: GameMode = .singlePlayer
    var playerOneName: String = "Player 1"
    var playerTwoName: String = "Player 2"
    init(operation: MathOperation = .addition, difficulty: Difficulty = .easy, gameMode: GameMode = .singlePlayer, playerOneName: String = "Player 1", playerTwoName: String = "Player 2") {
        self.operation = operation
        self.difficulty = difficulty
        self.gameMode = gameMode
        self.playerOneName = playerOneName
        self.playerTwoName = playerTwoName
    }
}
