import WatchConnectivity

struct WatchStep: Identifiable {
    let id = UUID()
    let title: String
    let details: String
}

@Observable @MainActor
final class WatchReceiver: NSObject {
    var procedureTitle = ""
    var steps: [WatchStep] = []

    override init() {
        super.init()
        WCSession.default.delegate = self
        WCSession.default.activate()
    }
}

extension WatchReceiver: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) {}

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        parse(message)
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any]) {
        parse(userInfo)
    }

    private nonisolated func parse(_ payload: [String: Any]) {
        guard let title = payload["procedureTitle"] as? String,
              let raw = payload["steps"] as? [[String: String]] else { return }
        let parsed = raw.compactMap { d -> WatchStep? in
            guard let t = d["title"], let det = d["details"] else { return nil }
            return WatchStep(title: t, details: det)
        }
        Task { @MainActor in
            self.procedureTitle = title
            self.steps = parsed
        }
    }
}
