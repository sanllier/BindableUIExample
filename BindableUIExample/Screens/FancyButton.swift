//
//  FancyButton.swift
//  BindableUIExample
//
//  Created by Alexander Goremykin on 06.10.2025.
//

import SwiftUI

@MainActor @ViewBuilder func FancyButton<Container: SUIRootContent>(
    title: String,
    viewStore: Container.ViewStore,
    action: Container.Action
) -> some View {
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
