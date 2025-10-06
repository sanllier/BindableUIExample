//
//  CommonCombineBindableView.swift
//
//  Created by Alexander Goremykin on 12.07.2024.
//

import Foundation
import UIKit
public import Combine

open class CommonCombineBindableView<ViewState: Equatable, Action>:
    CommonBindableView<CombineBindableViewDriver<ViewState, Action>>,
    CombineBindableView
{

    // MARK: - Public Nested

    public typealias Driver = CombineBindableViewDriver<ViewState, Action>

    // MARK: - Public Properties

    var onWillApplyViewState: ((ViewState) -> Void)?
    var onDidApplyViewState: ((ViewState) -> Void)?
    var onWillTeardownViewState: (() -> Void)?
    var onDidTeardownViewState: (() -> Void)?

    // MARK: - Public Methods

    public final override func bindCore(to driver: Driver, withBag bag: inout Set<AnyCancellable>) {
        super.bindCore(to: driver, withBag: &bag)
        updatesSource = .driver
        Publishers.Merge(
            driver.objectWillChange.map { _ in false },
            driver.applyCurrentViewStateImmediatelyRequest.map { true }
        )
        .sink { [weak self] force in
            self?.driverViewStateApplicationNeeded = true
            if force {
                self?.applyAwaitingDriverViewStateIfNeeded()
            } else {
                self?.setNeedsLayout()
            }
        }
        .store(in: &bag)
        applyViewStateInternal(driver.viewState())
    }

    public final func attachChildView<Child: AttachableCombineBindableUI>(
        _ childView: Child,
        viewStateMapper: @escaping (ViewState) -> Child.ViewState?,
        actionMapper: @escaping (Child.Action) -> Action?
    ) {
        childView.willAttachToHost(
            viewStates: appliedViewState
                .map { (parentViewState) -> Child.ViewState? in
                    guard let parentViewState else { return nil }
                    return viewStateMapper(parentViewState)
                }
                .eraseToAnyPublisher(),
            actionHandler: { [weak self] in
                actionMapper($0).map { self?.send($0) }
            }
        )
    }

    public final func willAttachToHost(
        viewStates: AnyPublisher<ViewState?, Never>,
        actionHandler: @escaping (Action) -> Void
    ) {
        updatesSource = .host(
            viewStates.sink { [weak self] viewState in
                if let viewState {
                    self?.applyViewStateInternal(viewState)
                } else if self?.appliedViewState.value != nil {
                    self?.teardownViewStateInternal()
                }
            },
            actionHandler
        )
    }

    public final func setViewState(_ viewState: ViewState, actionHandler: @escaping (Action) -> Void) {
        updatesSource = .immutableViewState(actionHandler)
        applyViewStateInternal(viewState)
    }

    public final override func unbind() {
        super.unbind()
        switch updatesSource {
        case .driver:
            break
        case .host:
            assert(false, "Are you really whant to unbind attached view? Think twice!")
            updatesSource = .driver
        case .immutableViewState:
            updatesSource = .driver
        }
        teardownViewStateInternal()
    }
    
    // MARK: -

    open func applyViewState(_ viewState: ViewState) {
        appliedViewState.value = viewState
    }

    open func teardownViewState() {
        appliedViewState.value = nil
    }

    // MARK: -

    public final func send(_ action: Action) {
        switch updatesSource {
        case .driver: driver?.recieve(action)
        case .host(_, let actionHandler): actionHandler(action)
        case .immutableViewState(let actionHandler): actionHandler(action)
        }
    }

    // MARK: -

    open override func layoutSubviews() {
        switch updatesSource {
        case .driver: applyAwaitingDriverViewStateIfNeeded()
        case .host, .immutableViewState: assert(driver == nil); break
        }
        super.layoutSubviews()
    }

    // MARK: - Private Properties

    private var updatesSource: UpdatesSource = .driver
    private var driverViewStateApplicationNeeded = false
    private var stagingViewState: ViewState?
    private let appliedViewState = CurrentValueSubject<ViewState?, Never>(nil)

}

fileprivate extension CommonCombineBindableView {

    // MARK: - Private Nested

    enum UpdatesSource {
        case driver
        case host(AnyCancellable, (Action) -> Void)
        case immutableViewState((Action) -> Void)
    }

    // MARK: - Private Methods

    func applyAwaitingDriverViewStateIfNeeded() {
        guard let driver, driverViewStateApplicationNeeded else { return }
        driverViewStateApplicationNeeded = false
        applyViewStateInternal(driver.viewState())
    }

    final func applyViewStateInternal(_ viewState: ViewState) {
        stagingViewState = viewState
        defer { stagingViewState = nil }
        guard stagingViewState != appliedViewState.value else { return }
        onWillApplyViewState?(viewState)
        applyViewState(viewState)
        onDidApplyViewState?(viewState)
    }

    final func teardownViewStateInternal() {
        onWillTeardownViewState?()
        teardownViewState()
        onDidTeardownViewState?()
    }

}

public extension CommonCombineBindableView {
    
    static func view(driveBy driver: Driver) -> Self {
        apply(.init(frame: .zero)) {
            $0.bind(to: driver)
        }
    }

    static func view(withState state: ViewState, actionHandler: @escaping (Action) -> Void) -> Self {
        apply(.init(frame: .zero)) {
            $0.setViewState(state, actionHandler: actionHandler)
        }
    }

    static func ignoringActionsView(withState state: ViewState) -> Self {
        view(withState: state, actionHandler: { _ in })
    }

}

public extension CommonCombineBindableView where Action == Never {

    static func view(withState state: ViewState) -> Self {
        ignoringActionsView(withState: state)
    }

}

public extension CommonCombineBindableView where ViewState == EmptyViewState {

    static func view(actionHandler: @escaping (Action) -> Void) -> Self {
        view(withState: .empty, actionHandler: actionHandler)
    }

    static func ignoringActionsView() -> Self {
        view(withState: .empty, actionHandler: { _ in })
    }

}

public extension CommonCombineBindableView where Action == Never, ViewState == EmptyViewState {

    static func view() -> Self {
        ignoringActionsView(withState: .empty)
    }

}
