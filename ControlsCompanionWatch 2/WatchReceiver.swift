import WatchConnectivity

struct WatchStep: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let details: String
}

@Observable @MainActor
final class WatchReceiver: NSObject {
    var procedureTitle = ""
    var steps: [WatchStep] = []

    private let defaults = UserDefaults.standard

    override init() {
        super.init()
        procedureTitle = defaults.string(forKey: "lastProcedureTitle") ?? ""
        if let data = defaults.data(forKey: "lastProcedureSteps"),
           let saved = try? JSONDecoder().decode([[String: String]].self, from: data) {
            steps = saved.compactMap { d in
                guard let t = d["title"], let det = d["details"] else { return nil }
                return WatchStep(title: t, details: det)
            }
        }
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
            self.defaults.set(title, forKey: "lastProcedureTitle")
            if let data = try? JSONEncoder().encode(raw) {
                self.defaults.set(data, forKey: "lastProcedureSteps")
            }
        }
    }
}
