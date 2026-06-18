import SwiftUI

@main
struct ControlsCompanionWatchApp: App {
    @State private var receiver = WatchReceiver()

    var body: some Scene {
        WindowGroup {
            ProcedureGuideView()
                .environment(receiver)
        }
    }
}
