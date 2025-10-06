//
//  SceneDelegate.swift
//  BindableUIExample
//
//  Created by Alexander Goremykin on 06.10.2025.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    // MARK: - Public Properties

    var window: UIWindow?

    // MARK: - Public Methods

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        window = apply(UIWindow(frame: .zero)) {
            let driver = RootScreenDriver()
            let vc = UINavigationController(
                rootViewController: CommonHostingController(rootView: RootScreenView.view(driveBy: driver))
            )
            driver.router = .init(localTransitionHandler: vc)
            $0.rootViewController = vc
            $0.windowScene = windowScene
            $0.makeKeyAndVisible()
        }
    }

}
