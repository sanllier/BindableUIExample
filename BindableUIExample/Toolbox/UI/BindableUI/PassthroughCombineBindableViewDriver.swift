//
//  PassthroughCombineBindableViewDriver.swift
//  Toolbox
//
//  Created by Alexander Goremykin on 06.09.2024.
//

import Combine

public final class PassthroughCombineBindableViewDriver<ViewState: Equatable, Action>:
    CombineBindableViewDriver<ViewState, Action>
{

    // MARK: - Constructors

    public init(
        viewState: ViewState,
        actionHandler: @escaping (Action) -> Void
    ) {
        self.viewStateImpl = viewState
        self.actionHandler = actionHandler
        super.init()
    }

    // MARK: - Public Methods

    public func setViewState(_ viewState: ViewState) {
        guard viewState != viewStateImpl else { return }
        viewStateImpl = viewState
    }

    public override func viewState() -> ViewState {
        viewStateImpl
    }

    override public func recieve(_ action: Action) {
        super.recieve(action)
        actionHandler(action)
    }

    // MARK: - Private Properties

    @Published private var viewStateImpl: ViewState
    private let actionHandler: (Action) -> Void

}

public extension PassthroughCombineBindableViewDriver where Action == Never {

    convenience init(viewState: ViewState) {
        self.init(viewState: viewState, actionHandler: { _ in })
    }

}
