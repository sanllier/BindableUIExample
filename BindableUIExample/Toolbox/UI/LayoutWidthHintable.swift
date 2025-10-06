//
//  LayoutWidthHintable.swift
//  Toolbox
//
//  Created by Alexander Goremykin on 26.01.2025.
//  Copyright © 2025 Onside. All rights reserved.
//

public import UIKit

@MainActor
public protocol LayoutWidthHintable: UIView {
    var layoutWidthHint: CGFloat { get set }
}

public extension UIView {
    
    func setLayoutWidthHint(_ value: CGFloat) {
        guard let target = self as? LayoutWidthHintable else { return }
        guard abs(target.layoutWidthHint - value) > 0.0001 else { return }
        target.layoutWidthHint = value
    }
    
}
