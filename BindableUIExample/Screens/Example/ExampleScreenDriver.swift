//
//  ExampleScreenDriver.swift
//  BindableUIExample
//
//  Created by Alexander Goremykin on 06.10.2025.
//

import Combine

final class ExampleScreenDriver: CombineBindableViewDriver<ExampleScreenViewState, ExampleScreenAction> {

    // MARK: - Public Methods

    override func viewState() -> ExampleScreenViewState {
        .init(value: value)
    }

    override func recieve(_ action: ExampleScreenAction) {
        super.recieve(action)
        switch action {
        case .double: value = value >= (Int.max / 2) ? 1 : value * 2
        case .half:   value = value == 1 ? 1 : (value / 2)
        }
    }

    // MARK: - Private Properties

    @Published private var value: Int = 1

}
