
import Foundation
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
import Combine

struct LeaderboardEntry: Identifiable {
    let id: String
    let username: String
    let score: Int
}

@MainActor
final class LeaderboardService: ObservableObject {

    static let shared = LeaderboardService()

    @Published var entries: [LeaderboardEntry] = []
    @Published var errorMessage: String?

    private let db: Firestore
    private var listener: ListenerRegistration?

    private let usernameKey = "sumflip_username"

    private init() {
        FirebaseSetup.configure()
        db = Firestore.firestore()
    }

    // MARK: - Player Authentication

    func signInPlayer() async throws -> String {

        if let user = Auth.auth().currentUser {
            return user.uid
        }

        let result = try await Auth.auth().signInAnonymously()

        return result.user.uid
    }

    // MARK: - Username

    var savedUsername: String {
        UserDefaults.standard.string(forKey: usernameKey) ?? ""
    }

    func saveUsername(_ username: String) {
        let cleanedName = username.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !cleanedName.isEmpty else {
            return
        }

        UserDefaults.standard.set(
            cleanedName,
            forKey: usernameKey
        )
    }

    // MARK: - Submit Score

    func submitScore(score: Int) async {

        do {
            let uid = try await signInPlayer()

            let username = savedUsername.isEmpty
                ? "Player-\(uid.prefix(5))"
                : savedUsername

            let playerRef = db.collection("leaderboard")
                .document(uid)

            let document = try await playerRef.getDocument()

            let previousScore =
                document.data()?["score"] as? Int ?? 0

            let highestScore = max(score, previousScore)

            try await playerRef.setData([
                "uid": uid,
                "username": username,
                "score": highestScore,
                "updatedAt": FieldValue.serverTimestamp()
            ], merge: true)

            print("Leaderboard score saved: \(highestScore)")

        } catch {
            errorMessage = error.localizedDescription
            print("Score submission failed: \(error)")
        }
    }

    // MARK: - Real-Time Leaderboard

    func startListening() {

        listener?.remove()

        Task {
            do {
                _ = try await signInPlayer()

                listener = db.collection("leaderboard")
                    .order(by: "score", descending: true)
                    .limit(to: 100)
                    .addSnapshotListener { [weak self] snapshot, error in

                        if let error = error {
                            Task { @MainActor in
                                self?.errorMessage =
                                    error.localizedDescription
                            }
                            return
                        }

                        guard let documents = snapshot?.documents else {
                            return
                        }

                        let newEntries = documents.compactMap {
                            document -> LeaderboardEntry? in

                            let data = document.data()

                            guard let username =
                                    data["username"] as? String,
                                  let score =
                                    data["score"] as? Int else {
                                return nil
                            }

                            return LeaderboardEntry(
                                id: document.documentID,
                                username: username,
                                score: score
                            )
                        }

                        Task { @MainActor in
                            self?.entries = newEntries
                        }
                    }

            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    // MARK: - Stop Listening

    func stopListening() {
        listener?.remove()
        listener = nil
    }
}
