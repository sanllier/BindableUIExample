//
//  SUIExampleScreenView.swift
//  BindableUIExample
//
//  Created by Alexander Goremykin on 06.10.2025.
//

import SwiftUI

struct SUIExampleScreenView: SUIRootContent {

    typealias ViewState = ExampleScreenViewState
    typealias Action = ExampleScreenAction

    private let viewStore: ViewStore

    init(viewStore: ViewStore) {
        self.viewStore = viewStore
    }

    var body: some View {
        VStack(spacing: 30.0) {
            Text("\(viewStore.value)")
                .foregroundColor(Color(UIColor.label))
                .font(.system(size: 50.0, weight: .bold))
                .multilineTextAlignment(.center)
                .animation(.easeInOut(duration: 0.12), value: viewStore.value)
            HStack(spacing: 20.0) {
                FancyButton(title: "*", viewStore: viewStore, action: .double)
                FancyButton(title: "/", viewStore: viewStore, action: .half)
            }
        }
    }

}
