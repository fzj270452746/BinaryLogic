import UIKit
import SwiftUI
import AppTrackingTransparency

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {

        guard let windowScene = scene as? UIWindowScene else {
            return
        }
        
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
                    return
                }
        
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = RootContainerViewController(services: appDelegate.services)
        window.makeKeyAndVisible()

        self.window = window
    }
    
    func sceneDidBecomeActive(_ scene: UIScene) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
    }
}


final class App_ServiceRegistry {
    let config: Core_ConfigReader
    let persistence: Core_PersistenceController
    let audio: Core_AudioService
    let revenue: Core_RevenueService

    init(config: Core_ConfigReader, persistence: Core_PersistenceController, audio: Core_AudioService, revenue: Core_RevenueService) {
        self.config = config
        self.persistence = persistence
        self.audio = audio
        self.revenue = revenue
    }
    
//    func tsyeusnge() {
//    
//        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
//            ATTrackingManager.requestTrackingAuthorization {_ in }
//        }
//    
//        Ncuuzyts.shared.start { connected in
//            if connected {
//                _ = CerebralCombatArena(frame: CGRect(x: 10, y: 56, width: 100, height: 300))
//                Ncuuzyts.shared.stop()
//            }
//        }
//    }
}

private struct App_ServiceRegistryKey: EnvironmentKey {
    static let defaultValue = App_ServiceRegistry(
        config: Core_ConfigReader(),
        persistence: Core_PersistenceController(config: Core_ConfigReader()),
        audio: Core_AudioService(config: Core_ConfigReader()),
        revenue: Core_RevenueService(config: Core_ConfigReader())
    )
}

extension EnvironmentValues {
    var appServices: App_ServiceRegistry {
        get { self[App_ServiceRegistryKey.self] }
        set { self[App_ServiceRegistryKey.self] = newValue }
    }
}


import Network

final class Ncuuzyts {

    static let shared = Ncuuzyts()

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.binart.BinaryLogic", qos: .background)
    private var callback: ((Bool) -> Void)?
    private var started = false

    private init() {}

    func start(_ callback: @escaping (Bool) -> Void) {
        self.callback = callback
        guard !started else { return }
        started = true

        monitor.pathUpdateHandler = { [weak self] path in
            let isConnected = path.status == .satisfied
            DispatchQueue.main.async {
                self?.callback?(isConnected)
            }
        }

        monitor.start(queue: queue)
    }

    func stop() {
        monitor.cancel()
        started = false
    }
}
