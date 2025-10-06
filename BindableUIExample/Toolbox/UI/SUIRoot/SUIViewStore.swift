//
//  SUIViewStore.swift
//  Toolbox
//
//  Created by Alexander Goremykin on 31.01.2025.
//  Copyright © 2025 Onside. All rights reserved.
//

public import SwiftUI

@MainActor
@dynamicMemberLookup
public struct SUIViewStore<Content: SUIRootContent> {

    // MARK: - Public Properties

    let viewState: Content.ViewState

    // MARK: - Constructors

    init(viewState: Content.ViewState, actionHandler: @escaping (Content.Action) -> Void) {
        self.viewState = viewState
        self.actionHandler = actionHandler
    }

    init(driver: SUIRoot<Content>.Driver) {
        self.init(
            viewState: driver.viewState(),
            actionHandler: { driver.recieve($0) }
        )
    }

    // MARK: - Public Methods

    public subscript<T>(dynamicMember keyPath: KeyPath<Content.ViewState, T>) -> T {
        viewState[keyPath: keyPath]
    }

    public func send(_ action: Content.Action) {
        actionHandler(action)
    }

    public func binding<Value>(
        get: @escaping (_ state: Content.ViewState) -> Value,
        send valueToAction: @escaping (_ value: Value) -> Content.Action
    ) -> Binding<Value> {
        .init(
            get: { get(viewState) },
            set: { send(valueToAction($0)) }
        )
    }

    // MARK: - Private Properties

    private let actionHandler: (Content.Action) -> Void

}

extension SUIViewStore: @preconcurrency Equatable {

    public static func ==(lhs: Self, rhs: Self) -> Bool {
        lhs.viewState == rhs.viewState
    }

}

public protocol ViewStateRoot: Equatable {
    
}

extension Array: ViewStateRoot where Element: ViewStateRoot {}
extension Int: ViewStateRoot {}
extension CGFloat: ViewStateRoot {}
extension Double: ViewStateRoot {}
extension Float: ViewStateRoot {}
extension String: ViewStateRoot {}
extension UIImage: ViewStateRoot {}
extension URL: ViewStateRoot {}
extension Date: ViewStateRoot {}

public extension SUIViewStore where Content.ViewState: ViewStateRoot {
    func asViewState() -> Content.ViewState { viewState }
}

public extension SUIViewStore where Content.ViewState: Collection {
    var items: Content.ViewState { viewState }
}
