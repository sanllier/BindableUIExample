//
//  SUIRootContent.swift
//  Toolbox
//
//  Created by Alexander Goremykin on 06.09.2024.
//

public import SwiftUI

@MainActor
public protocol SUIRootContent: View {
    associatedtype ViewState: Equatable
    associatedtype Action
    typealias ViewStore = SUIViewStore<Self>
    init(viewStore: ViewStore)
}

fileprivate extension SUIRootContent {

    static func _view(withState state: ViewState, actionHandler: @escaping (Action) -> Void) -> some View {
        Self(viewStore: .init(viewState: state, actionHandler: actionHandler))
    }

}

public extension SUIRootContent {

    static func view(driveBy driver: SUIRoot<Self>.Driver) -> SUIRoot<Self> {
        SUIRoot<Self>(driver: driver)
    }

    static func view(withState state: ViewState, actionHandler: @escaping (Action) -> Void) -> some View {
        _view(withState: state, actionHandler: { action in actionHandler(action) })
    }

    static func ignoringActionsView(withState state: ViewState) -> some View {
        _view(withState: state, actionHandler: { _ in })
    }

    static func view<Parent: SUIRootContent>(
        parentViewStore: Parent.ViewStore,
        viewStatePath: KeyPath<Parent.ViewStore, ViewState>,
        actionMapper: @escaping (Action) -> Parent.Action?
    ) -> some View {
        _view(
            withState: parentViewStore[keyPath: viewStatePath],
            actionHandler: { actionMapper($0).map { parentViewStore.send($0) } }
        )
    }

    static func view<Parent: SUIRootContent>(
        parentViewStore: Parent.ViewStore,
        actionMapper: @escaping (Action) -> Parent.Action?
    ) -> some View where Parent.ViewState == Self.ViewState {
        view(
            parentViewStore: parentViewStore,
            viewStatePath: \.viewState,
            actionMapper: actionMapper
        )
    }

}

public extension SUIRootContent where Action == Never {

    static func view(withState state: ViewState) -> some View {
        ignoringActionsView(withState: state)
    }

    static func view<Parent: SUIRootContent>(
        parentViewStore: Parent.ViewStore,
        viewStatePath: KeyPath<Parent.ViewStore, ViewState>
    ) -> some View {
        view(
            withState: parentViewStore[keyPath: viewStatePath],
            actionHandler: { _ in }
        )
    }

    static func view<Parent: SUIRootContent>(
        parentViewStore: Parent.ViewStore
    ) -> some View where Parent.ViewState == Self.ViewState {
        view(parentViewStore: parentViewStore, viewStatePath: \.viewState)
    }

}

public extension SUIRootContent where ViewState == EmptyViewState {

    static func view(actionHandler: @escaping (Action) -> Void) -> some View {
        view(withState: .empty, actionHandler: actionHandler)
    }

    static func ignoringActionsView() -> some View {
        view(withState: .empty, actionHandler: { _ in })
    }

}

public extension SUIRootContent where Action == Never, ViewState == EmptyViewState {

    static func view() -> some View {
        ignoringActionsView(withState: .empty)
    }

}
