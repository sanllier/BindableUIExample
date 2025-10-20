//
//  RootScreenDriver.swift
//  BindableUIExample
//
//  Created by Alexander Goremykin on 06.10.2025.
//

final class RootScreenDriver: SUIRoot<RootScreenView>.Driver {

    // MARK: - Public Properties

    var router: RootScreenRouter?

    // MARK: - Constructors

    override func viewState() -> ViewState {
        .empty
    }

    override func recieve(_ action: Action) {
        super.recieve(action)
        switch action {
        case .showSUIExample: router?.showSUIExample()
        case .showUIKitExample: router?.showUIKitExample()
        case .showCharacterList: router?.showCharacterList()
        }
    }

}
