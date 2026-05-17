import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var services: App_ServiceRegistry!

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil
    ) -> Bool {

        let config = Core_ConfigReader()
        let persistence = Core_PersistenceController(config: config)
        let audio = Core_AudioService(config: config)
        let revenue = Core_RevenueService(config: config)

        services = App_ServiceRegistry(
            config: config,
            persistence: persistence,
            audio: audio,
            revenue: revenue
        )

        audio.soundsPreloaded()
        revenue.purchasesConfigured()

        return true
    }

    // MARK: - Scene Configuration

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {

        let configuration = UISceneConfiguration(
            name: "Default Configuration",
            sessionRole: connectingSceneSession.role
        )

        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
}
