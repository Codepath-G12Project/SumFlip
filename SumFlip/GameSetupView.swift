import SwiftUI

struct GameSetupView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var operation: MathOperation = .addition
    @State private var difficulty: Difficulty = .easy
    @State private var gameMode: GameMode = .singlePlayer
    @State private var playerOneName = ""
    @State private var playerTwoName = ""
    private let navy = Color(red: 8/255.0, green: 30/255.0, blue: 63/255.0)
    private let gold = Color(red: 209/255.0, green: 166/255.0, blue: 68/255.0)
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                Text("Game Setup").font(.largeTitle.bold())
                VStack(alignment: .leading, spacing: 12) {
                    Text("Game Mode").font(.headline)
                    Picker("Game Mode", selection: $gameMode) {
                        Text("Solo").tag(GameMode.singlePlayer)
                        Text("Two Player").tag(GameMode.twoPlayer)
                    }.pickerStyle(.segmented)
                    Text(gameMode == .singlePlayer ? "Player Name" : "Player 1 Name").font(.headline)
                    TextField("Player 1", text: $playerOneName).textFieldStyle(.roundedBorder)
                    if gameMode == .twoPlayer {
                        Text("Player 2 Name").font(.headline)
                        TextField("Player 2", text: $playerTwoName).textFieldStyle(.roundedBorder)
                    }
                }
                VStack(alignment: .leading, spacing: 12) {
                    Text("Math Operation").font(.headline)
                    Picker("Operation", selection: $operation) {
                        ForEach(MathOperation.allCases) { Text($0.title).tag($0) }
                    }.pickerStyle(.menu).tint(colorScheme == .dark ? gold : navy)
                }.frame(maxWidth: .infinity, alignment: .leading)
                VStack(alignment: .leading, spacing: 12) {
                    Text("Difficulty").font(.headline)
                    Picker("Difficulty", selection: $difficulty) {
                        ForEach(Difficulty.allCases) { Text($0.title).tag($0) }
                    }.pickerStyle(.segmented)
                }
                VStack(spacing: 10) {
                    Text("\(difficulty.gameDuration) seconds • \(difficulty.pointsPerMatch) points per match")
                    Text("Every correct match adds 5 seconds.")
                    if gameMode == .twoPlayer {
                        Text("Player 1 goes first, then Player 2. Each player receives their own timer.")
                    }
                }.font(.subheadline).multilineTextAlignment(.center).foregroundStyle(.secondary)
                    .padding().background(Color.gray.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
                NavigationLink(value: SumFlipRoute.game(settings: GameSettings(operation: operation, difficulty: difficulty, gameMode: gameMode, playerOneName: playerOneName, playerTwoName: playerTwoName))) {
                    Text("Start Game").font(.headline).foregroundStyle(navy)
                        .frame(maxWidth: .infinity).padding()
                        .background(gold, in: RoundedRectangle(cornerRadius: 12))
                }.buttonStyle(.plain)
            }.padding()
        }.navigationTitle("Setup").navigationBarTitleDisplayMode(.inline)
    }
}
