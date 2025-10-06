//
//  EmptyCommonCombineBindableView.swift
//  Toolbox
//
//  Created by Alexander Goremykin on 22.01.2025.
//  Copyright © 2025 Onside. All rights reserved.
//

public import UIKit

public struct EmptyCommonCombineBindableViewState: Equatable {
    public static var empty: Self { .init() }
}

public final class EmptyCommonCombineBindableView: CommonCombineBindableView<EmptyCommonCombineBindableViewState, Never> {
    public override var intrinsicContentSize: CGSize { .zero }
}
