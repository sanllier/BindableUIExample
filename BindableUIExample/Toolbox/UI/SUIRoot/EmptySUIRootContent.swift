//
//  EmptySUIRootContent.swift
//  Toolbox
//
//  Created by Сергей Вихляев on 06.01.2025.
//  Copyright © 2025 Onside. All rights reserved.
//

import SwiftUI
import Foundation

public struct EmptySUIRootContent: SUIRootContent {

    public struct ViewState: Equatable {
        public static var empty: ViewState { .init() }
    }
    public typealias Action = Never

    private let viewStore: ViewStore

    public init(viewStore: ViewStore) {
        self.viewStore = viewStore
    }

    public var body: some View {
        EmptyView()
    }

}
