import UIKit

final class SceneDelegate: NSObject, UIWindowSceneDelegate {

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        AppDelegate.registerShortcuts(UIApplication.shared)
        if let item = connectionOptions.shortcutItem {
            MainActor.assumeIsolated {
                QuickActionManager.shared.pendingAction = QuickAction(rawValue: item.type)
            }
        }
    }

    func windowScene(_ windowScene: UIWindowScene,
                     performActionFor shortcutItem: UIApplicationShortcutItem,
                     completionHandler: @escaping (Bool) -> Void) {
        MainActor.assumeIsolated {
            QuickActionManager.shared.pendingAction = QuickAction(rawValue: shortcutItem.type)
        }
        completionHandler(true)
    }
}
