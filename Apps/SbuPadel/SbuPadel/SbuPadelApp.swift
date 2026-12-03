import Foundation
import SwiftUI

@main
struct SbuPadelApp: App {
    @State private var board: Scoreboard

    init() {
        // UI tests start from an empty match.
        if CommandLine.arguments.contains("-resetMatch") { UserDefaults.standard.removeObject(forKey: "match") }
        let board = Scoreboard()
        // The App Store screenshots: a match in play, or one just won.
        if CommandLine.arguments.contains("-demoMatch") { board.load(.preview) }
        if CommandLine.arguments.contains("-demoFinished") { board.load(.finishedPreview) }
        _board = State(initialValue: board)
    }

    var body: some Scene {
        WindowGroup {
            RootView(board: board)
        }
    }
}
