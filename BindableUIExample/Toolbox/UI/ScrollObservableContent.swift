//
//  ScrollObservableContent.swift
//  Toolbox
//
//  Created by Alexander Goremykin on 04.07.2025.
//  Copyright © 2025 Onside. All rights reserved.
//

public import CoreGraphics

public protocol ScrollObservableContent {
    @MainActor var contentScrollYOffset: ReadonlyCurrentValueSubject<CGFloat> { get }
}
