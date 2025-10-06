//
//  CombineBindableViewDriver.swift
//  Toolbox
//
//  Created by Alexander Goremykin on 07.10.2024.
//

public import Combine

@MainActor
open class CombineBindableViewDriver<ViewState: Equatable, Action>:
    ObservableObject,
    Equatable,
    CommonCombineBindableViewStateProvider
{

    // MARK: - Public Nested

    public typealias ViewState = ViewState
    public typealias Action = Action

    // MARK: - Public Properties

    var applyCurrentViewStateImmediatelyRequest: AnyPublisher<Void, Never> {
        applyCurrentViewStateImmediatelyRequestImpl.eraseToAnyPublisher()
    }

    // MARK: - Constructors

    public init() {

    }

    // MARK: - Public Methods

    nonisolated public static func ==(lhs: CombineBindableViewDriver, rhs: CombineBindableViewDriver) -> Bool {
        lhs === rhs
    }

    open func viewState() -> ViewState {
        fatalError("Subclasses must implement viewState()")
    }

    public func attachObservableObject<Source: ObservableObject>(_ source: Source) -> Source {
        apply(source) {
            $0.objectWillChange
                .sink { [weak self] _ in self?.objectWillChange.send() }
                .store(in: &attachedObjectsCancellables)
        }
    }

    public func attachDriver<ChildViewState, ChildAction, Output, Driver: CombineBindableViewDriver<ChildViewState, ChildAction>>(
        _ driver: Driver,
        mapper: @escaping (ChildViewState) -> Output
    ) -> AttachedDriverContext<ChildViewState, ChildAction, Output, Driver> {
        .init(driver: attachObservableObject(driver), mapper: mapper)
    }

    public func attachPublisher<StreamElement, Output>(
        _ source: any Publisher<StreamElement, Never>,
        initialValue: StreamElement,
        mapper: @escaping (StreamElement) -> Output
    ) -> ReadonlyCurrentValueSubject<Output> {
        let publisher = PassthroughSubject<Output, Never>()
        return apply(.init(value: mapper(initialValue), changes: publisher)) { _ in
            source
                .sink { [weak self] in
                    self?.objectWillChange.send()
                    publisher.send(mapper($0))
                }
                .store(in: &attachedObjectsCancellables)
        }
    }

    open func recieve(_ action: Action) {

    }

    public func applyCurrentViewStateImmediately() {
        applyCurrentViewStateImmediatelyRequestImpl.send()
    }

    // MARK: - Private Properties

    private var attachedObjectsCancellables: Set<AnyCancellable> = []
    private let applyCurrentViewStateImmediatelyRequestImpl = PassthroughSubject<Void, Never>()

}

public extension CombineBindableViewDriver {

    func attachDriver<ChildViewState, ChildAction, Driver: CombineBindableViewDriver<ChildViewState, ChildAction>>(
        _ driver: Driver
    ) -> AttachedDriverContext<ChildViewState, ChildAction, ChildViewState, Driver> {
        attachDriver(driver, mapper: { $0 })
    }

    func attachPublisher<StreamElement, Output>(
        _ source: ReadonlyCurrentValueSubject<StreamElement>,
        mapper: @escaping (StreamElement) -> Output
    ) -> ReadonlyCurrentValueSubject<Output> {
        attachPublisher(source.dropFirst(), initialValue: source.value, mapper: mapper)
    }

    func attachPublisher<StreamElement>(
        _ source: any Publisher<StreamElement, Never>,
        initialValue: StreamElement
    ) -> ReadonlyCurrentValueSubject<StreamElement> {
        attachPublisher(source, initialValue: initialValue, mapper: { $0 })
    }

    func attachPublisher<StreamElement>(
        _ source: ReadonlyCurrentValueSubject<StreamElement>
    ) -> ReadonlyCurrentValueSubject<StreamElement> {
        attachPublisher(source, mapper: { $0 })
    }

}

@MainActor
public struct AttachedDriverContext<ChildViewState, ChildAction, Output, Driver: CombineBindableViewDriver<ChildViewState, ChildAction>> {
    public let sourceDriver: Driver
    public var value: Output {
        mapper(sourceDriver.viewState())
    }
    private let mapper: (ChildViewState) -> Output
    init(driver: Driver, mapper: @escaping (ChildViewState) -> Output) {
        self.sourceDriver = driver
        self.mapper = mapper
    }
}
