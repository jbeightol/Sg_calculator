import SwiftData
import SwiftUI

@main
struct StrokesGainedApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Round.self, Hole.self, Shot.self])
    }
}
