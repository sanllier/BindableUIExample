//
//  SUIRoot.swift
//
//  Created by Alexander Goremykin on 15.07.2024.
//

public import SwiftUI
import Combine

public struct SUIRoot<Content: SUIRootContent>: View {

    // MARK: - Public Nested

    public typealias Driver = CombineBindableViewDriver<Content.ViewState, Content.Action>

    // MARK: - Public Properties

    public var body: some View { Content(viewStore: viewStore) }

    // MARK: - Constructors

    init(viewStore: Content.ViewStore) {
        self.dataSource = .viewStore(viewStore)
        self._changesEmitter = .init(wrappedValue: .init(driver: nil))
    }

    init(driver: Driver) {
        self.dataSource = .driver(driver)
        self._changesEmitter = .init(wrappedValue: .init(driver: driver))
    }

    // MARK: - Private Propeties

    private let dataSource: DataSource
    private var viewStore: Content.ViewStore {
        switch dataSource {
        case .viewStore(let viewStore): viewStore
        case .driver(let driver): .init(driver: driver)
        }
    }

    @StateObject private var changesEmitter: ChangesEmitter

}

fileprivate extension SUIRoot {
    
    // MARK: - Private Nested

    enum DataSource {
        case viewStore(Content.ViewStore)
        case driver(Driver)
    }
    
}

fileprivate extension SUIRoot {

    // MARK: - Private Nested

    final class ChangesEmitter: ObservableObject {

        init(driver: Driver?) {
            self.cancellable = driver?.objectWillChange.sink { [weak self] in
                self?.objectWillChange.send()
            }
        }

        private var cancellable: AnyCancellable?

    }

}
