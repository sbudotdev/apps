import SbuKit
import SwiftUI

@main
struct SbuPadelWatchApp: App {
    @State private var board: Scoreboard
    @State private var workout = MatchWorkout()

    init() {
        let board = Scoreboard()
        // The App Store screenshot (Tools/watch_screenshots.sh): a match in play.
        if Self.isDemo { board.load(.preview) }
        _board = State(initialValue: board)
    }

    static var isDemo: Bool { ProcessInfo.processInfo.environment["SBU_WATCH_DEMO"] != nil }

    var body: some Scene {
        WindowGroup {
            WatchRootView(board: board, workout: workout)
                .tint(SbuTheme.ink)
                // No shell on the watch: the accent of the full stop comes from here.
                .environment(\.sbuAccent, .padel)
        }
    }
}
