import SwiftUI

@MainActor
struct GameView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var manager: GameManager
    let onHome: () -> Void
    @State private var submittedSession: UUID?
    @State private var saving = false
    @State private var saveMessage = ""
    @State private var saveFailed = false
    @State private var showingLeaderboard = false
    private let navy = Color(red: 8/255.0, green: 30/255.0, blue: 63/255.0)
    private let gold = Color(red: 209/255.0, green: 166/255.0, blue: 68/255.0)

    init(settings: GameSettings, onHome: @escaping () -> Void) {
        _manager = State(initialValue: GameManager(settings: settings))
        self.onHome = onHome
    }

    var body: some View {
        Group {
            if manager.isGameOver {
                results
            } else if manager.isAwaitingNextPlayer {
                handoff
            } else {
                gameplay
            }
        }
        .navigationTitle(manager.isGameOver ? "" : "SumFlip")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(manager.isGameOver ? .hidden : .visible, for: .navigationBar)
        .navigationBarBackButtonHidden()
        .sheet(isPresented: $showingLeaderboard) {
            NavigationStack {
                LeaderboardView(initialDifficulty: manager.settings.difficulty)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Done") { showingLeaderboard = false }
                        }
                    }
            }
        }
        .onAppear { manager.startIfNeeded() }
        .onDisappear { manager.stopGame() }
        .onChange(of: manager.isGameOver) { _, finished in
            if finished { saveResults() }
        }
    }

    private func saveResults() {
        guard manager.isGameOver, !saving,
              submittedSession != manager.sessionID else { return }
        let session = manager.sessionID
        let players = manager.players
        let difficulty = manager.settings.difficulty
        saving = true
        saveFailed = false
        saveMessage = "Saving scores…"
        Task { @MainActor in
            do {
                try await LeaderboardService.shared.submitScores(players: players, difficulty: difficulty)
                guard manager.sessionID == session else { return }
                submittedSession = session
                saveMessage = "Scores saved to leaderboard."
            } catch {
                guard manager.sessionID == session else { return }
                saveFailed = true
                saveMessage = "Score save failed: \(error.localizedDescription)"
                print("Score submission failed: \(error)")
            }
            saving = false
        }
    }

    private func replay() {
        saveMessage = ""
        saveFailed = false
        manager.startNewGame()
    }

    private var saveStatus: some View {
        VStack(spacing: 8) {
            if saving { ProgressView() }
            Text(saveMessage).font(.caption).foregroundStyle(saveFailed ? Color.red : Color.secondary)
            if saveFailed { Button("Retry saving") { saveResults() } }
        }
        .padding(.horizontal)
    }

    private var gameplay: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text(manager.currentPlayer.name).font(.title2.bold())
                HStack {
                    Label("\(manager.currentPlayer.score) pts", systemImage: "star.fill")
                    Spacer()
                    Label("\(manager.timeRemaining)s", systemImage: "clock.fill")
                        .foregroundStyle(manager.timeRemaining <= 10 ? Color.red : Color.primary)
                }.font(.headline)
                ProgressView(value: Double(min(manager.timeRemaining, manager.settings.difficulty.gameDuration)), total: Double(manager.settings.difficulty.gameDuration))
                    .tint(manager.timeRemaining <= 10 ? .red : gold)
                Text("\(manager.settings.operation.title) • \(manager.settings.difficulty.title)").foregroundStyle(.secondary)
                Text("Find two numbers").font(.headline)
                Text("? \(manager.settings.operation.symbol) ? = \(manager.target)")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(colorScheme == .dark ? gold : navy)
                Text(manager.feedback).font(.headline)
                    .foregroundStyle(manager.feedback.hasPrefix("Correct") ? Color.green : manager.feedback.hasPrefix("Incorrect") ? Color.red : Color.primary)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                    ForEach(manager.cards) { card in
                        NumberCardView(card: card) { manager.selectCard(card) }
                            .disabled(manager.isResolvingTurn || card.isFaceUp || card.isMatched)
                    }
                }
                HStack {
                    Text("Matches: \(manager.correctMatches)")
                    Spacer()
                    Text("Attempts: \(manager.attempts[manager.currentPlayerIndex])")
                }.font(.subheadline)
                Button(manager.settings.gameMode == .twoPlayer ? "End Turn" : "End Game") {
                    manager.finishTurn()
                }.buttonStyle(.bordered).tint(.red)
            }.padding()
        }
    }

    private var handoff: some View {
        VStack(spacing: 24) {
            Image(systemName: "person.2.fill").font(.system(size: 60)).foregroundStyle(gold)
            Text("\(manager.players[0].name) Finished!").font(.largeTitle.bold())
            Text("Score: \(manager.players[0].score)").font(.title2)
            Text("Pass the device to \(manager.players[1].name).").multilineTextAlignment(.center)
            Button("Start \(manager.players[1].name)'s Turn") { manager.startNextPlayer() }
                .buttonStyle(.borderedProminent).tint(gold).foregroundStyle(navy)
        }.padding()
    }

    private var results: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "trophy.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(gold)
                    .accessibilityHidden(true)
                Text("Game Over!")
                    .font(.largeTitle.bold())
                    .multilineTextAlignment(.center)
                if manager.players.count == 2 {
                    Text(manager.winnerText)
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)
                        .foregroundStyle(colorScheme == .dark ? gold : navy)
                }
                Text("\(manager.settings.difficulty.title) • \(manager.settings.operation.title)")
                    .foregroundStyle(.secondary)
                ForEach(Array(manager.players.enumerated()), id: \.element.id) { index, player in
                    resultCard(index: index, player: player)
                }
                saveStatus
                VStack(spacing: 12) {
                    resultButton("Play Again", icon: "arrow.clockwise", primary: true) { replay() }
                    resultButton("Leaderboard", icon: "trophy") { showingLeaderboard = true }
                    resultButton("Home", icon: "house", action: onHome)
                }
                .disabled(saving)
            }
            .frame(maxWidth: 500)
            .frame(maxWidth: .infinity)
            .padding(24)
        }
        .background(Color(.systemBackground))
    }

    private func resultCard(index: Int, player: Player) -> some View {
        let matches = manager.matches[index]
        let attempts = manager.attempts[index]
        let accuracy = attempts == 0 ? 0 : Int(Double(matches) / Double(attempts) * 100)
        return VStack(spacing: 12) {
            Text(player.name).font(.headline).multilineTextAlignment(.center)
            Text("\(player.score) pts")
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .foregroundStyle(colorScheme == .dark ? gold : navy)
            HStack { Text("Correct Matches"); Spacer(); Text("\(matches)").bold() }
            Divider()
            HStack { Text("Total Attempts"); Spacer(); Text("\(attempts)").bold() }
            Divider()
            HStack { Text("Accuracy"); Spacer(); Text("\(accuracy)%").bold() }
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(Color.gray.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
    }

    private func resultButton(_ title: String, icon: String, primary: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.headline)
                .multilineTextAlignment(.center)
                .foregroundStyle(primary ? navy : (colorScheme == .dark ? gold : navy))
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(primary ? gold : Color.clear, in: RoundedRectangle(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(colorScheme == .dark || primary ? gold : navy, lineWidth: 1.5)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
