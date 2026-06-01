import UIKit

final class AppDelegate: NSObject, UIApplicationDelegate {

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        registerShortcuts(application)
        if let item = launchOptions?[.shortcutItem] as? UIApplicationShortcutItem {
            Task { @MainActor in
                QuickActionManager.shared.pendingAction = QuickAction(rawValue: item.type)
            }
        }
        return true
    }

    func application(_ application: UIApplication,
                     performActionFor shortcutItem: UIApplicationShortcutItem,
                     completionHandler: @escaping (Bool) -> Void) {
        Task { @MainActor in
            QuickActionManager.shared.pendingAction = QuickAction(rawValue: shortcutItem.type)
        }
        completionHandler(true)
    }

    private func registerShortcuts(_ application: UIApplication) {
        application.shortcutItems = [
            UIApplicationShortcutItem(
                type: QuickAction.maTool.rawValue,
                localizedTitle: "mA Tool",
                localizedSubtitle: "Loop converter & calculator",
                icon: UIApplicationShortcutIcon(systemImageName: "arrow.left.arrow.right")
            ),
            UIApplicationShortcutItem(
                type: QuickAction.thermocoupleChart.rawValue,
                localizedTitle: "Thermocouple Chart",
                localizedSubtitle: "Wire colors & ranges",
                icon: UIApplicationShortcutIcon(systemImageName: "thermometer.medium")
            ),
            UIApplicationShortcutItem(
                type: QuickAction.newJobNote.rawValue,
                localizedTitle: "New Job Note",
                localizedSubtitle: "Add to Jobs Browser",
                icon: UIApplicationShortcutIcon(systemImageName: "plus.circle")
            ),
        ]
    }
}
