
import Foundation
import FirebaseCore

enum FirebaseSetup {

    private static var isConfigured = false

    static func configure() {
        guard !isConfigured else {
            return
        }

        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }

        isConfigured = true
    }
}
