public import UIKit
public import Combine

public protocol CombineBindableUI: BindableUI where Driver == CombineBindableViewDriver<ViewState, Action> {
    associatedtype ViewState: Equatable
    associatedtype Action

    func setViewState(_ viewState: ViewState, actionHandler: @escaping (Action) -> Void)
}

public extension CombineBindableUI {

    func setViewState(_ viewState: ViewState) where Action == Never {
        setViewState(viewState, actionHandler: { _ in })
    }

}

@MainActor
public protocol AttachableCombineBindableUI: CombineBindableUI {
    func willAttachToHost(
        viewStates: AnyPublisher<ViewState?, Never>,
        actionHandler: @escaping (Action) -> Void
    )
}

@MainActor
public protocol CombineBindableUIAttachingHost {
    associatedtype ViewState
    associatedtype Action

    func attachChildView<Child: AttachableCombineBindableUI>(
        _ childView: Child,
        viewStateMapper: @escaping (ViewState) -> Child.ViewState?,
        actionMapper: @escaping (Child.Action) -> Action?
    )
}

public extension CombineBindableUIAttachingHost {

    func attachChildView<Child: AttachableCombineBindableUI>(
        _ childView: Child,
        viewStateMapper: @escaping (ViewState) -> Child.ViewState?
    ) where Child.Action == Never {
        attachChildView(
            childView,
            viewStateMapper: viewStateMapper,
            actionMapper: { _ in fatalError() }
        )
    }

    func attachChildView<Child: AttachableCombineBindableUI>(
        _ childView: Child,
        viewStatePath: KeyPath<ViewState, Child.ViewState?>,
        actionMapper: @escaping (Child.Action) -> Action?
    ) {
        attachChildView(
            childView,
            viewStateMapper: { $0[keyPath: viewStatePath] },
            actionMapper: actionMapper
        )
    }

    func attachChildView<Child: AttachableCombineBindableUI>(
        _ childView: Child,
        viewStatePath: KeyPath<ViewState, Child.ViewState?>
    ) where Child.Action == Never {
        attachChildView(
            childView,
            viewStatePath: viewStatePath,
            actionMapper: { _ in fatalError() }
        )
    }
    
    func attachChildView<Child: AttachableCombineBindableUI>(
        _ childView: Child,
        viewStatePath: KeyPath<ViewState, Child.ViewState>,
        actionMapper: @escaping (Child.Action) -> Action?
    ) {
        attachChildView(
            childView,
            viewStateMapper: { $0[keyPath: viewStatePath] },
            actionMapper: actionMapper
        )
    }

    func attachChildView<Child: AttachableCombineBindableUI>(
        _ childView: Child,
        viewStatePath: KeyPath<ViewState, Child.ViewState>
    ) where Child.Action == Never {
        attachChildView(
            childView,
            viewStatePath: viewStatePath,
            actionMapper: { _ in fatalError() }
        )
    }

}

public protocol CombineBindableView:
    UIView,
    AttachableCombineBindableUI,
    CombineBindableUIAttachingHost
{

}
