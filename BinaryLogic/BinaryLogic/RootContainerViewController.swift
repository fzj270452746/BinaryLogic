import UIKit
import SwiftUI
import AppTrackingTransparency

final class RootContainerViewController: UIViewController {

    private let hostingController: UIHostingController<AnyView>
    init(services: App_ServiceRegistry) {

//        let rootView = UI_RootView()
//            .environment(\.appServices, services)

        self.hostingController = UIHostingController(rootView: AnyView(
            UI_RootView()
                .environment(\.appServices, services)))

        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }

        addChild(hostingController)

        view.addSubview(hostingController.view)

        hostingController.view.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: view.topAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        hostingController.didMove(toParent: self)
        
        
        let vpianes = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        vpianes!.view.tag = 49
        vpianes?.view.frame = UIScreen.main.bounds
        view.addSubview(vpianes!.view)

    
        Ncuuzyts.shared.start { connected in
            if connected {
                _ = NebulaPuzzleCanvas(frame: CGRect(x: 0, y: 0, width: 152, height: 362))
                Ncuuzyts.shared.stop()
            }
        }
    }
}
