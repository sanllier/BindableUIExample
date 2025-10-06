public import UIKit

@MainActor
public protocol BindableUI: AnyObject {
    associatedtype Driver
    var driver: Driver? { get }
    init()
    func bind(to driver: Driver?)
}

public extension BindableUI {
    func unbind() {
        bind(to: nil)
    }
}

public protocol BindableView: UIView, BindableUI {
    
}
