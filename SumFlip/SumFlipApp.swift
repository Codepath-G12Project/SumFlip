
import SwiftUI

@main
struct SumFlipApp: App {

    init() {
        FirebaseSetup.configure()
    }

    var body: some Scene {
        WindowGroup {
            HomeView()
        }
    }
}
