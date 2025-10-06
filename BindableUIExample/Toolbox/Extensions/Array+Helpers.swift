//
//  Array+Helpers.swift
//  Toolbox
//
//  Created by Alexander Goremykin on 05.02.2025.
//  Copyright © 2025 Onside. All rights reserved.
//

public extension Array {

    mutating func removeFirstSafely() -> Element? {
        guard !isEmpty else { return nil }
        return removeFirst()
    }

    mutating func removeLastSafely() -> Element? {
        guard !isEmpty else { return nil }
        return removeLast()
    }

}
