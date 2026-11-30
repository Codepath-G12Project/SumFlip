
import SwiftUI

struct LeaderboardView: View {

    @StateObject private var leaderboard =
        LeaderboardService.shared

    @State private var username = ""

    var body: some View {

        VStack(spacing: 20) {

            Text("Leaderboard")
                .font(.largeTitle)
                .bold()
                .foregroundStyle(Color(red: 8/255, green: 30/255, blue: 63/255))

            HStack {
                TextField("Enter username", text: $username)
                    .textFieldStyle(.roundedBorder)

                Button("Save") {
                    leaderboard.saveUsername(username)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(red: 8/255, green: 30/255, blue: 63/255))
                .disabled(username.trimmingCharacters(
                    in: .whitespacesAndNewlines
                ).isEmpty)
            }
            .padding(.horizontal)

            if let error = leaderboard.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            if leaderboard.entries.isEmpty {

                Spacer()

                ProgressView("Loading leaderboard...")

                Spacer()

            } else {

                List {
                    ForEach(
                        Array(leaderboard.entries.enumerated()),
                        id: \.element.id
                    ) { index, player in

                        HStack {

                            Text("#\(index + 1)")
                                .font(.headline)
                                .foregroundStyle(Color(red: 8/255, green: 30/255, blue: 63/255))
                                .frame(width: 45)

                            Text(player.username)
                                .font(.headline)

                            Spacer()

                            Text("\(player.score) pts")
                                .bold()
                        }
                        .padding(.vertical, 5)
                    }
                }
                .listStyle(.plain)
            }
        }
        .padding(.top)
        .navigationTitle("SumFlip")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            username = leaderboard.savedUsername
            leaderboard.startListening()
        }
        .onDisappear {
            leaderboard.stopListening()
        }
    }
}
