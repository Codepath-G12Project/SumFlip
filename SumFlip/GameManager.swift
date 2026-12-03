import Foundation
import Observation

@MainActor
@Observable
final class GameManager {
    let settings: GameSettings
    private(set) var cards: [NumberCard] = []
    private(set) var target = 0
    private(set) var players: [Player] = []
    private(set) var currentPlayerIndex = 0
    private(set) var timeRemaining = 0
    private(set) var isResolvingTurn = false
    private(set) var isGameOver = false
    private(set) var isAwaitingNextPlayer = false
    private(set) var matches: [Int] = []
    private(set) var attempts: [Int] = []
    private(set) var feedback = "Select two cards"
    private(set) var sessionID = UUID()
    private var selectedCardIDs: [UUID] = []
    private var timerTask: Task<Void, Never>?
    private var resolutionTask: Task<Void, Never>?
    private var turnID = UUID()
    private var hasStarted = false
    private let roundGenerator = RoundGenerator()

    init(settings: GameSettings) {
        self.settings = settings
        configurePlayers()
        timeRemaining = settings.difficulty.gameDuration
    }

    var currentPlayer: Player { players[currentPlayerIndex] }
    var correctMatches: Int { matches[currentPlayerIndex] }
    var incorrectAttempts: Int { attempts[currentPlayerIndex] - correctMatches }
    var winnerText: String {
        guard players.count == 2 else { return "Final Score: \(players[0].score)" }
        if players[0].score == players[1].score { return "It's a Tie!" }
        return "\(players[0].score > players[1].score ? players[0].name : players[1].name) Wins!"
    }

    func startIfNeeded() {
        guard !hasStarted else { return }
        startNewGame()
    }

    func startNewGame() {
        cancelTasks()
        hasStarted = true
        sessionID = UUID()
        configurePlayers()
        currentPlayerIndex = 0
        isGameOver = false
        isAwaitingNextPlayer = false
        beginTurn()
    }

    func startNextPlayer() {
        guard isAwaitingNextPlayer, players.count == 2, currentPlayerIndex == 0 else { return }
        currentPlayerIndex = 1
        isAwaitingNextPlayer = false
        beginTurn()
    }

    func finishTurn() {
        guard hasStarted, !isGameOver, !isAwaitingNextPlayer else { return }
        cancelTasks()
        selectedCardIDs.removeAll()
        isResolvingTurn = false
        if players.count == 2 && currentPlayerIndex == 0 {
            isAwaitingNextPlayer = true
        } else {
            isGameOver = true
        }
    }

    // Leaving the screen cancels work without submitting an unfinished game.
    func stopGame() { cancelTasks() }

    func selectCard(_ card: NumberCard) {
        guard hasStarted, !isGameOver, !isAwaitingNextPlayer, !isResolvingTurn,
              selectedCardIDs.count < 2,
              let index = cards.firstIndex(where: { $0.id == card.id }),
              !cards[index].isFaceUp, !cards[index].isMatched else { return }
        cards[index].isFaceUp = true
        selectedCardIDs.append(card.id)
        guard selectedCardIDs.count == 2 else { return }
        isResolvingTurn = true
        let ids = selectedCardIDs
        guard let first = cards.first(where: { $0.id == ids[0] }),
              let second = cards.first(where: { $0.id == ids[1] }) else { return }
        let correct = settings.operation.calculate(first: first.value, second: second.value) == target
        attempts[currentPlayerIndex] += 1
        if correct {
            matches[currentPlayerIndex] += 1
            players[currentPlayerIndex].score += settings.difficulty.pointsPerMatch
            timeRemaining += 5
        }
        feedback = correct ? "Correct! +5 seconds" : "Incorrect. Try again!"
        for i in cards.indices where ids.contains(cards[i].id) {
            cards[i].feedback = correct ? .correct : .incorrect
        }
        let token = turnID
        resolutionTask = Task { [weak self] in
            do { try await Task.sleep(for: .milliseconds(correct ? 500 : 700)) } catch { return }
            guard let self, !Task.isCancelled, self.turnID == token,
                  !self.isGameOver, !self.isAwaitingNextPlayer else { return }
            if correct {
                self.createNewRound()
            } else {
                for i in self.cards.indices where ids.contains(self.cards[i].id) {
                    self.cards[i].isFaceUp = false
                    self.cards[i].feedback = .none
                }
                self.selectedCardIDs.removeAll()
                self.isResolvingTurn = false
                self.feedback = "Select two cards"
            }
        }
    }

    private func configurePlayers() {
        func name(_ value: String, fallback: String) -> String {
            let clean = value.trimmingCharacters(in: .whitespacesAndNewlines)
            return clean.isEmpty ? fallback : clean
        }
        players = [Player(name: name(settings.playerOneName, fallback: "Player 1"))]
        if settings.gameMode == .twoPlayer {
            players.append(Player(name: name(settings.playerTwoName, fallback: "Player 2")))
        }
        matches = Array(repeating: 0, count: players.count)
        attempts = Array(repeating: 0, count: players.count)
    }

    private func beginTurn() {
        cancelTasks()
        timeRemaining = settings.difficulty.gameDuration
        createNewRound()
        let token = turnID
        timerTask = Task { [weak self] in
            while !Task.isCancelled {
                do { try await Task.sleep(for: .seconds(1)) } catch { return }
                guard let self, !Task.isCancelled, self.turnID == token,
                      !self.isGameOver, !self.isAwaitingNextPlayer else { return }
                self.timeRemaining = max(0, self.timeRemaining - 1)
                if self.timeRemaining == 0 { self.finishTurn(); return }
            }
        }
    }

    private func createNewRound() {
        let round = roundGenerator.makeRound(operation: settings.operation, difficulty: settings.difficulty)
        cards = round.cards
        target = round.target
        selectedCardIDs.removeAll()
        isResolvingTurn = false
        feedback = "Select two cards"
    }

    private func cancelTasks() {
        turnID = UUID()
        timerTask?.cancel()
        resolutionTask?.cancel()
        timerTask = nil
        resolutionTask = nil
    }
}
