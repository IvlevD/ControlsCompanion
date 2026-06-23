import UIKit

final class AppDelegate: NSObject, UIApplicationDelegate {

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        AppDelegate.registerShortcuts(application)
        // Handled by SceneDelegate.scene(_:willConnectTo:options:) on iOS 13+
        return true
    }

    func application(_ application: UIApplication,
                     configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let config = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        config.delegateClass = SceneDelegate.self
        return config
    }

    static func registerShortcuts(_ application: UIApplication) {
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
            UIApplicationShortcutItem(
                type: QuickAction.printsSearch.rawValue,
                localizedTitle: "Prints Search",
                localizedSubtitle: "Photograph & search schematics",
                icon: UIApplicationShortcutIcon(systemImageName: "doc.text.magnifyingglass")
            ),
        ]
    }
}
