import Foundation
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
import Combine
import CryptoKit

struct LeaderboardEntry: Identifiable {
    let id: String
    let username: String
    let score: Int
    let difficulty: Difficulty
}

@MainActor
final class LeaderboardService: ObservableObject {
    static let shared = LeaderboardService()
    @Published private(set) var entries: [LeaderboardEntry] = []
    @Published private(set) var errorMessage: String?
    @Published private(set) var isLoading = false
    private let db: Firestore
    private var listener: ListenerRegistration?
    private var listeningID = UUID()
    private let usernameKey = "sumflip_username"

    private init() {
        FirebaseSetup.configure()
        db = Firestore.firestore()
    }

    func signInPlayer() async throws -> String {
        if let user = Auth.auth().currentUser { return user.uid }
        return try await Auth.auth().signInAnonymously().user.uid
    }

    var savedUsername: String {
        UserDefaults.standard.string(forKey: usernameKey) ?? ""
    }

    func saveUsername(_ username: String) {
        let name = username.trimmingCharacters(in: .whitespacesAndNewlines)
        if !name.isEmpty { UserDefaults.standard.set(name, forKey: usernameKey) }
    }

    private func scores(_ difficulty: Difficulty) -> CollectionReference {
        db.collection("leaderboards").document(difficulty.rawValue).collection("scores")
    }

    // Local profiles are identified by name within the authenticated installation.
    // Save a completed match atomically, retaining each profile's personal best.
    func submitScores(players: [Player], difficulty: Difficulty) async throws {
        let uid = try await signInPlayer()
        let records = players.map { player in
            let name = player.name.trimmingCharacters(in: .whitespacesAndNewlines)
            let key = name.lowercased()
            let hash = SHA256.hash(data: Data(key.utf8)).map { String(format: "%02x", $0) }.joined()
            return (ref: scores(difficulty).document(uid + "_" + hash), name: name, score: player.score)
        }
        let level = difficulty.rawValue
        _ = try await db.runTransaction { transaction, errorPointer in
            do {
                // Firestore requires every read before any write.
                let oldScores = try records.map { try transaction.getDocument($0.ref).data()?["score"] as? Int ?? 0 }
                for (index, record) in records.enumerated() {
                    transaction.setData([
                        "uid": uid,
                        "username": record.name,
                        "score": max(record.score, oldScores[index]),
                        "difficulty": level,
                        "updatedAt": FieldValue.serverTimestamp()
                    ], forDocument: record.ref)
                }
                return nil
            } catch {
                errorPointer?.pointee = error as NSError
                return nil
            }
        }
        print("Leaderboard scores saved for \(level)")
    }

    func startListening(difficulty: Difficulty) {
        stopListening()
        let token = listeningID
        entries = []
        errorMessage = nil
        isLoading = true
        Task { @MainActor in
            do {
                _ = try await signInPlayer()
                guard listeningID == token else { return }
                listener = scores(difficulty).order(by: "score", descending: true)
                    .limit(to: 100)
                    .addSnapshotListener(includeMetadataChanges: true) { [weak self] snapshot, error in
                        let message = error?.localizedDescription
                        let cached = snapshot?.metadata.isFromCache ?? false
                        let rows = snapshot?.documents.compactMap { document -> LeaderboardEntry? in
                            let data = document.data()
                            guard let name = data["username"] as? String,
                                  let score = data["score"] as? Int else { return nil }
                            return LeaderboardEntry(id: document.documentID, username: name, score: score, difficulty: difficulty)
                        } ?? []
                        Task { @MainActor in
                            guard let self, self.listeningID == token else { return }
                            self.entries = rows
                            self.errorMessage = message ?? (cached ? "Showing cached scores; waiting for server." : nil)
                            self.isLoading = false
                        }
                    }
            } catch {
                guard listeningID == token else { return }
                errorMessage = error.localizedDescription
                isLoading = false
                print("Leaderboard authentication failed: \(error)")
            }
        }
    }

    func stopListening() {
        listeningID = UUID()
        listener?.remove()
        listener = nil
        isLoading = false
    }
}
