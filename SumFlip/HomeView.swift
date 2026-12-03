import SwiftUI

enum SumFlipRoute: Hashable {
    case setup
    case game(settings: GameSettings)
    case leaderboard
}

struct HomeView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var path: [SumFlipRoute] = []
    private let navy = Color(red: 8/255.0, green: 30/255.0, blue: 63/255.0)
    private let gold = Color(red: 209/255.0, green: 166/255.0, blue: 68/255.0)
    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 24) {
                Spacer()
                Image(systemName: "square.grid.3x3.fill")
                    .font(.system(size: 70)).foregroundStyle(gold).padding(22)
                    .background(navy, in: RoundedRectangle(cornerRadius: 24))
                Text("SumFlip").font(.largeTitle.bold()).foregroundStyle(colorScheme == .dark ? gold : navy)
                Text("Flip cards. Solve math. Earn points!").foregroundStyle(.secondary)
                NavigationLink(value: SumFlipRoute.setup) {
                    Text("Play").font(.headline).foregroundStyle(navy)
                        .frame(maxWidth: .infinity).padding()
                        .background(gold, in: RoundedRectangle(cornerRadius: 12))
                }.buttonStyle(.plain)
                
                NavigationLink(value: SumFlipRoute.leaderboard) {
                    Text("Leaderboard")
                        .font(.headline)
                        .foregroundStyle(
                            colorScheme == .dark
                            ? Color(red: 209/255.0, green: 166/255.0, blue: 68/255.0)
                            : Color(red: 8/255.0, green: 30/255.0, blue: 63/255.0)
                        )
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background {
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(
                                    Color(red: 209/255.0, green: 166/255.0, blue: 68/255.0),
                                    lineWidth: 2
                                )
                        }
                }
                .buttonStyle(.plain)

                Spacer()
            }.padding()
                .navigationDestination(for: SumFlipRoute.self) { route in
                    switch route {
                    case .setup: GameSetupView()
                    case let .game(settings): GameView(settings: settings) { path.removeAll() }
                    case .leaderboard: LeaderboardView()
                    }
                }
        }.tint(colorScheme == .dark ? gold : navy)
    }
}
