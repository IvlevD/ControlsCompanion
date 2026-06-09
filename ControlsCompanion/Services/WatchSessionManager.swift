import WatchConnectivity

@Observable @MainActor
final class WatchSessionManager: NSObject {
    static let shared = WatchSessionManager()
    var isReachable = false
    var lastError: String?

    private override init() {
        super.init()
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    func send(procedure: CalibrationProcedure) {
        guard WCSession.isSupported(),
              WCSession.default.activationState == .activated else {
            lastError = "Watch session not active."
            return
        }
        let payload: [String: Any] = [
            "procedureTitle": procedure.title,
            "steps": procedure.steps.map { ["title": $0.title, "details": $0.details] }
        ]
        if WCSession.default.isReachable {
            WCSession.default.sendMessage(payload, replyHandler: nil) { [weak self] err in
                Task { @MainActor in self?.lastError = err.localizedDescription }
            }
        } else {
            WCSession.default.transferUserInfo(payload)
        }
    }
}

extension WatchSessionManager: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) {
        Task { @MainActor in self.isReachable = session.isReachable }
    }
    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        Task { @MainActor in self.isReachable = session.isReachable }
    }
    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}
    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        WCSession.default.activate()
    }
}
