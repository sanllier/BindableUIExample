//
//  ReadonlyCurrentValueSubject.swift
//
//
//  Created by Alexander Goremykin on 27.07.2024.
//

public import Combine

@dynamicMemberLookup
public final class ReadonlyCurrentValueSubject<Output>: Publisher, @unchecked Sendable {

    // MARK: - Public Nested

    public typealias Failure = Never

    // MARK: - Public Properties

    public private(set) var value: Output {
        get { currentValueSubject.value }
        set { currentValueSubject.value = newValue }
    }

    // MARK: - Constructors

    public init<Changes: Publisher<Output, Never>>(value: Output, changes: Changes) {
        self.currentValueSubject = .init(value)
        changes
            .map { $0 }
            .sink { [weak self] in self?.currentValueSubject.send($0) }
            .store(in: &cancellables)
    }

    public convenience init(_ source: CurrentValueSubject<Output, Never>) {
        self.init(value: source.value, changes: source)
    }

    public convenience init(_ value: Output) {
        self.init(value: value, changes: Empty())
    }

    public convenience init<SourceOutput>(
        _ source: CurrentValueSubject<SourceOutput, Never>,
        map: @escaping (SourceOutput) -> Output
    ) {
        self.init(
            value: map(source.value),
            changes: source.dropFirst().map(map)
        )
    }
    
    public convenience init<SourceOutput>(
        _ source: ReadonlyCurrentValueSubject<SourceOutput>,
        map: @escaping (SourceOutput) -> Output
    ) {
        self.init(
            value: map(source.value),
            changes: source.dropFirst().map(map)
        )
    }

    // MARK: - Public Methods

    public func receive<S>(subscriber: S) where S: Subscriber, S.Input == Output, S.Failure == Never {
        currentValueSubject.receive(subscriber: subscriber)
    }

    public subscript<T>(dynamicMember keyPath: KeyPath<Output, T>) -> T {
        currentValueSubject.value[keyPath: keyPath]
    }
    
    public subscript<T, P>(dynamicMember keyPath: KeyPath<P, T>) -> T? where Output == Optional<P> {
        guard let currentValue = currentValueSubject.value else { return nil }
        return currentValue[keyPath: keyPath]
    }
    
    public subscript<T, P>(dynamicMember keyPath: KeyPath<P, Optional<T>>) -> T? where Output == Optional<P> {
        guard let currentValue = currentValueSubject.value else { return nil }
        return currentValue[keyPath: keyPath]
    }

    // MARK: - Private Properties

    private lazy var cancellables: Set<AnyCancellable> = []

    private let currentValueSubject: CurrentValueSubject<Output, Failure>

}

public extension ReadonlyCurrentValueSubject {
    
    static func just(_ value: Output) -> Self {
        .init(value: value, changes: Empty().eraseToAnyPublisher())
    }
    
}

public extension AnyPublisher where Failure == Never {

    func asReadonly(withInitialValue value: Output) -> ReadonlyCurrentValueSubject<Output> {
        .init(value: value, changes: self)
    }

}


public extension CurrentValueSubject where Failure == Never {

    func asReadonly() -> ReadonlyCurrentValueSubject<Output> {
        .init(self)
    }

    func asReadonly<MapResult>(
        map: @escaping (Output) -> MapResult
    ) -> ReadonlyCurrentValueSubject<MapResult> {
        .init(self, map: map)
    }

}

public extension ReadonlyCurrentValueSubject {

    func asReadonly<MapResult>(
        map: @escaping (Output) -> MapResult
    ) -> ReadonlyCurrentValueSubject<MapResult> {
        .init(self, map: map)
    }

}
