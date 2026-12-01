//
//  HomeView.swift
//  SumFlip
//
//  Created by Carlvensky St Fleur on 11/22/26.
//

import SwiftUI

enum SumFlipRoute: Hashable {
    case setup
    case game(operation: String, difficulty: String)
    case leaderboard
}

struct HomeView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var path: [SumFlipRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 24) {
                Spacer()

                Image(systemName: "square.grid.3x3.fill")
                    .font(.system(size: 70))
                    .foregroundStyle(Color(red: 209/255.0, green: 166/255.0, blue: 68/255.0))
                    .padding(22)
                    .background(Color(red: 8/255.0, green: 30/255.0, blue: 63/255.0), in: RoundedRectangle(cornerRadius: 24))

                Text("SumFlip")
                    .font(.largeTitle)
                    .bold()
                    .foregroundStyle(colorScheme == .dark ? Color(red: 209/255.0, green: 166/255.0, blue: 68/255.0) : Color(red: 8/255.0, green: 30/255.0, blue: 63/255.0))

                Text("Flip cards. Solve math. Earn points!")
                    .foregroundStyle(.secondary)

                NavigationLink(value: SumFlipRoute.setup) {
                    Text("Play")
                        .font(.headline)
                        .foregroundStyle(Color(red: 8/255.0, green: 30/255.0, blue: 63/255.0))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(red: 209/255.0, green: 166/255.0, blue: 68/255.0), in: RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)

                NavigationLink("Leaderboard", value: SumFlipRoute.leaderboard)
                    .buttonStyle(.bordered)
                    .tint(colorScheme == .dark ? Color(red: 209/255.0, green: 166/255.0, blue: 68/255.0) : Color(red: 8/255.0, green: 30/255.0, blue: 63/255.0))

                Spacer()
            }
            .padding()
            .navigationDestination(for: SumFlipRoute.self) { route in
                switch route {
                case .setup:
                    GameSetupView()
                case let .game(operation, difficulty):
                    GameView(operation: operation, difficulty: difficulty) {
                        path.removeAll()
                    }
                case .leaderboard:
                    LeaderboardView()
                }
            }
        }
        .tint(colorScheme == .dark ? Color(red: 209/255.0, green: 166/255.0, blue: 68/255.0) : Color(red: 8/255.0, green: 30/255.0, blue: 63/255.0))
    }
}
