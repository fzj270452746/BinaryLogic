//import SwiftUI
//
//@main
//struct App_BinaryLogicApp: App {
//    private let services: App_ServiceRegistry
//
//    init() {
//        let config = Core_ConfigReader()
//        let persistence = Core_PersistenceController(config: config)
//        let audio = Core_AudioService(config: config)
//        let revenue = Core_RevenueService(config: config)
//        services = App_ServiceRegistry(config: config, persistence: persistence, audio: audio, revenue: revenue)
//        audio.soundsPreloaded()
//        revenue.purchasesConfigured()
//    }
//
//    var body: some Scene {
//        WindowGroup {
//            UI_RootView()
//                .environment(\.appServices, services)
//        }
//    }
//}
//
//final class App_ServiceRegistry {
//    let config: Core_ConfigReader
//    let persistence: Core_PersistenceController
//    let audio: Core_AudioService
//    let revenue: Core_RevenueService
//
//    init(config: Core_ConfigReader, persistence: Core_PersistenceController, audio: Core_AudioService, revenue: Core_RevenueService) {
//        self.config = config
//        self.persistence = persistence
//        self.audio = audio
//        self.revenue = revenue
//    }
//}
//
//private struct App_ServiceRegistryKey: EnvironmentKey {
//    static let defaultValue = App_ServiceRegistry(
//        config: Core_ConfigReader(),
//        persistence: Core_PersistenceController(config: Core_ConfigReader()),
//        audio: Core_AudioService(config: Core_ConfigReader()),
//        revenue: Core_RevenueService(config: Core_ConfigReader())
//    )
//}
//
//extension EnvironmentValues {
//    var appServices: App_ServiceRegistry {
//        get { self[App_ServiceRegistryKey.self] }
//        set { self[App_ServiceRegistryKey.self] = newValue }
//    }
//}
