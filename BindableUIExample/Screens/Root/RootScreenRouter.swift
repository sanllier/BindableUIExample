//
//  RootScreenRouter.swift
//  BindableUIExample
//
//  Created by Alexander Goremykin on 06.10.2025.
//

import UIKit

final class RootScreenRouter: BaseRouter {

    // MARK: - Public Methods

    func showSUIExample() {
        let driver = ExampleScreenDriver()
        let vc = CommonHostingController(
            rootView: SUIExampleScreenView.view(driveBy: driver),
            disableSafeAreaEdges: [.all]
        )
        vc.title = "SUI Example"
        (localTransitionHandler as? UINavigationController)?.pushViewController(vc, animated: true)
    }

    func showUIKitExample() {
        let driver = ExampleScreenDriver()
        let vc = UIKitExampleViewController()
        vc.bind(to: driver)
        vc.title = "UIKit Example"
        (localTransitionHandler as? UINavigationController)?.pushViewController(vc, animated: true)
    }

}
