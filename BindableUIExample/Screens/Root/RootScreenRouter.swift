//
//  RootScreenRouter.swift
//  BindableUIExample
//
//  Created by Alexander Goremykin on 06.10.2025.
//

import UIKit

final class RootScreenRouter: BaseRouter {

    // MARK: - Private Properties
    
    private let characterService: CharacterServiceInput = CharacterService.default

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

    func showCharacterList() {
        let driver = CharacterListScreenDriver(router: self, characterService: characterService)
        let vc = CommonHostingController(
            rootView: SUICharacterListScreenView.view(driveBy: driver)
        )
        vc.title = "Rick and Morty"
        (localTransitionHandler as? UINavigationController)?.pushViewController(vc, animated: true)
    }
    
    func showCharacterDetail(characterId: Int) {
        let driver = CharacterDetailScreenDriver(characterId: characterId, characterService: characterService)
        let vc = UIKitCharacterDetailViewController()
        vc.bind(to: driver)
        (localTransitionHandler as? UINavigationController)?.pushViewController(vc, animated: true)
    }

}
