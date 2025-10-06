//
//  CommonCombineBindableViewController.swift
//  Toolbox
//
//  Created by Alexander Goremykin on 13.01.2025.
//  Copyright © 2025 Onside. All rights reserved.
//

import UIKit
public import Combine

open class CommonCombineBindableViewController<ViewState: Equatable, Action>:
    CommonBindableViewController<CombineBindableViewDriver<ViewState, Action>>,
    CombineBindableUI,
    CombineBindableUIAttachingHost
{

    // MARK: - Public Nested

    public typealias Driver = CombineBindableViewDriver<ViewState, Action>

    // MARK: - Public Properties

    public final override var viewClass: CommonBindableView<Driver>.Type { CommonCombineBindableView<ViewState, Action>.self }

    // MARK: - Public Methods

    public final override func viewWillBind(to driver: Driver, withBag bag: inout Set<AnyCancellable>) {
        super.viewWillBind(to: driver, withBag: &bag)
    }

    public final override func viewDidBind(to driver: Driver, withBag bag: inout Set<AnyCancellable>) {
        super.viewDidBind(to: driver, withBag: &bag)
    }

    public final override func viewWillUnbind() {
        super.viewWillUnbind()
    }

    public final override func viewDidUnbind() {
        super.viewDidUnbind()
    }

    open override func viewDidLoad() {
        _view.onWillApplyViewState = { [weak self] in self?.viewWillApplyViewState($0) }
        _view.onDidApplyViewState = { [weak self] in self?.viewDidApplyViewState($0) }
        _view.onWillTeardownViewState = { [weak self] in self?.viewWillTeardownViewState() }
        _view.onDidTeardownViewState = { [weak self] in self?.viewDidTeardownViewState() }
        super.viewDidLoad()
    }

    open func viewWillApplyViewState(_ viewState: ViewState) {
        
    }
    
    open func viewDidApplyViewState(_ viewState: ViewState) {
        
    }
    
    open func viewWillTeardownViewState() {
        
    }

    open func viewDidTeardownViewState() {
        
    }

    public final func attachChildView<Child: AttachableCombineBindableUI>(
        _ childView: Child,
        viewStateMapper: @escaping (ViewState) -> Child.ViewState?,
        actionMapper: @escaping (Child.Action) -> Action?
    ) {
        _view.attachChildView(childView, viewStateMapper: viewStateMapper, actionMapper: actionMapper)
    }

    public final func setViewState(_ viewState: ViewState, actionHandler: @escaping (Action) -> Void) {
        _view.setViewState(viewState, actionHandler: actionHandler)
    }

    public final func send(_ action: Action) {
        _view.send(action)
    }

    // MARK: - Private Properties

    private var _view: CommonCombineBindableView<ViewState, Action> { view as! CommonCombineBindableView<ViewState, Action> }

}
