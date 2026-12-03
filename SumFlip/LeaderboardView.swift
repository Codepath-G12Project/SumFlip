import SwiftUI

struct LeaderboardView: View {
    @Environment(\.colorScheme) private var colorScheme
    @StateObject private var leaderboard = LeaderboardService.shared
    @State private var difficulty: Difficulty

    init(initialDifficulty: Difficulty = .easy) {
        _difficulty = State(initialValue: initialDifficulty)
    }
    private let navy = Color(red: 8/255.0, green: 30/255.0, blue: 63/255.0)
    private let gold = Color(red: 209/255.0, green: 166/255.0, blue: 68/255.0)
    private var accent: Color { colorScheme == .dark ? gold : navy }

    var body: some View {
        VStack(spacing: 16) {
            Label("Leaderboard", systemImage: "trophy.fill")
                .font(.largeTitle.bold()).foregroundStyle(accent)
            Picker("Difficulty", selection: $difficulty) {
                ForEach(Difficulty.allCases) { level in
                    Text(level.title).tag(level)
                }
            }.pickerStyle(.segmented).padding(.horizontal)
            if let error = leaderboard.errorMessage {
                Text(error).font(.caption).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center).padding(.horizontal)
                Button("Retry") { leaderboard.startListening(difficulty: difficulty) }
            }
            if leaderboard.isLoading {
                Spacer()
                ProgressView("Loading leaderboard...")
                Spacer()
            } else if leaderboard.entries.isEmpty {
                Spacer()
                Text(leaderboard.errorMessage == nil ? "No \(difficulty.title) scores yet." : "No scores available.")
                    .foregroundStyle(.secondary)
                Spacer()
            } else {
                List {
                    ForEach(Array(leaderboard.entries.enumerated()), id: \.element.id) { index, player in
                        HStack {
                            Text("#\(index + 1)").font(.headline).foregroundStyle(accent).frame(width: 42)
                            VStack(alignment: .leading) {
                                Text(player.username).font(.headline)
                                Text(player.difficulty.title).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(player.score) pts").bold()
                        }.padding(.vertical, 5)
                    }
                }.listStyle(.plain)
            }
        }
        .padding(.top)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { leaderboard.startListening(difficulty: difficulty) }
        .onChange(of: difficulty) { _, level in leaderboard.startListening(difficulty: level) }
        .onDisappear { leaderboard.stopListening() }
    }
}
