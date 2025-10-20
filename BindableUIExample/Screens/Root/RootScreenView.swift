//
//  RootScreenView.swift
//  BindableUIExample
//
//  Created by Alexander Goremykin on 06.10.2025.
//

import SwiftUI

struct RootScreenView: SUIRootContent {

    typealias ViewState = EmptyViewState

    enum Action {
        case showSUIExample
        case showUIKitExample
        case showCharacterList
    }

    private let viewStore: ViewStore

    init(viewStore: ViewStore) {
        self.viewStore = viewStore
    }

    var body: some View {
        VStack(spacing: 30.0) {
            HStack(spacing: 20.0) {
                FancyButton(title: "SUI Example", viewStore: viewStore, action: .showSUIExample)
                FancyButton(title: "UIKit Example", viewStore: viewStore, action: .showUIKitExample)
            }
            
            FancyButton(title: "Rick and Morty", viewStore: viewStore, action: .showCharacterList)
        }
    }

    @ViewBuilder private func button(title: String, action: Action) -> some View {
        Button(action: { viewStore.send(action) }) {
            Text(title)
                .fontWeight(.semibold)
                .foregroundColor(Color(UIColor.label))
                .padding(.init(top: 16.0, leading: 24.0, bottom: 16.0, trailing: 24.0))
                .background(Color(UIColor.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 18.0))
                .shadow(color: Color(UIColor.lightGray), radius: 3.0, y: 2.0)
        }
    }

}

#Preview {
    RootScreenView.ignoringActionsView(withState: .empty)
}
