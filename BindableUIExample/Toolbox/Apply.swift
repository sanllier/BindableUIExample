import Foundation

@discardableResult
public func apply<T>(_ obj: T, _ block: (T) -> Void) -> T where T: AnyObject {
    block(obj)
    return obj
}

@discardableResult
public func apply<T>(_ obj: T, _ block: (T) throws -> Void) throws -> T where T: AnyObject {
    try block(obj)
    return obj
}

@discardableResult
public func apply<T>(_ obj: T, _ block: (T) async -> Void) async -> T where T: AnyObject {
    await block(obj)
    return obj
}

@discardableResult
public func apply<T>(_ obj: T, _ block: (T) async throws -> Void) async throws -> T where T: AnyObject {
    try await block(obj)
    return obj
}

// For using in UICollectionViewCell
@discardableResult
public func applyFunc<T>(_ obj: T, _ block: (T) -> Void) -> T where T: AnyObject {
    block(obj)
    return obj
}

@discardableResult
public func applyUnsafe<T>(_ obj: T, _ block: (T) -> Void) -> T {
    block(obj)
    return obj
}
