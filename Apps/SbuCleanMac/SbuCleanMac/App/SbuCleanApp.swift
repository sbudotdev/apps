import SbuKit
import SwiftUI

@main
struct SbuCleanApp: App {
    @State private var model = CleanModel()

    var body: some Scene {
        Window("Sbu Clean", id: "main") {
            Text(verbatim: "Sbu Clean")
                .environment(model)
                .environment(\.sbuAccent, .clean)
        }
        .defaultSize(width: 980, height: 720)
    }
}
