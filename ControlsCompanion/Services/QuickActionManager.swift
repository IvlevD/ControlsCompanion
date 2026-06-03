import Foundation
import Observation

enum QuickAction: String {
    case maTool            = "com.danielivlev.ControlsCompanion.maTool"
    case thermocoupleChart = "com.danielivlev.ControlsCompanion.thermocoupleChart"
    case newJobNote        = "com.danielivlev.ControlsCompanion.newJobNote"
}

@Observable @MainActor final class QuickActionManager {
    static let shared = QuickActionManager()
    var pendingAction: QuickAction?
    var pendingToolID: String?
    private init() {}
}
