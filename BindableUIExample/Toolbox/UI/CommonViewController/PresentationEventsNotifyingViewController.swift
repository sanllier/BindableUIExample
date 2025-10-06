//
//  PresentationEventsNotifyingViewController.swift
//  Toolbox
//
//  Created by Alexander Goremykin on 30.05.2025.
//  Copyright © 2025 Onside. All rights reserved.
//

public import UIKit

public struct PresentationEventsListener {
    public var onWillAppear: ((_ vc: UIViewController, _ animated: Bool) -> Void)?
    public var onDidAppear: ((_ vc: UIViewController, _ animated: Bool) -> Void)?
    public var onWillDisappear: ((_ vc: UIViewController, _ animated: Bool) -> Void)?
    public var onDidDisappear: ((_ vc: UIViewController, _ animated: Bool) -> Void)?
    public var onWillAddToHierarchy: ((_ vc: UIViewController, _ animated: Bool) -> Void)?
    public var onDidAddToHierarchy: ((_ vc: UIViewController, _ animated: Bool) -> Void)?
    public var onWillRemoveFromHierarchy: ((_ vc: UIViewController, _ animated: Bool) -> Void)?
    public var onDidRemoveFromHierarchy: ((_ vc: UIViewController, _ animated: Bool) -> Void)?

    public init(
        onWillAppear: ((_: UIViewController, _: Bool) -> Void)? = nil,
        onDidAppear: ((_: UIViewController, _: Bool) -> Void)? = nil,
        onWillDisappear: ((_: UIViewController, _: Bool) -> Void)? = nil,
        onDidDisappear: ((_: UIViewController, _: Bool) -> Void)? = nil,
        onWillAddToHierarchy: ((_: UIViewController, _: Bool) -> Void)? = nil,
        onDidAddToHierarchy: ((_: UIViewController, _: Bool) -> Void)? = nil,
        onWillRemoveFromHierarchy: ((_: UIViewController, _: Bool) -> Void)? = nil,
        onDidRemoveFromHierarchy: ((_: UIViewController, _: Bool) -> Void)? = nil
    ) {
        self.onWillAppear = onWillAppear
        self.onDidAppear = onDidAppear
        self.onWillDisappear = onWillDisappear
        self.onDidDisappear = onDidDisappear
        self.onWillAddToHierarchy = onWillAddToHierarchy
        self.onDidAddToHierarchy = onDidAddToHierarchy
        self.onWillRemoveFromHierarchy = onWillRemoveFromHierarchy
        self.onDidRemoveFromHierarchy = onDidRemoveFromHierarchy
    }
}

public protocol PresentationEventsNotifyingViewController: UIViewController {
    func addPresentationEventsListener(_ listener: PresentationEventsListener)
}

public extension PresentationEventsNotifyingViewController {

    func addPresentationEventsListener(_ listener: PresentationEventsListener) {
        presentationEventsListeners.append(listener)
    }

}

extension PresentationEventsNotifyingViewController {

    func presentationEventsListenerViewWillAppear(animated: Bool) {
        presentationEventsListeners.forEach { $0.onWillAppear?(self, animated) }
        if isBeingPresented || isMovingToParent {
            presentationEventsListeners.forEach { $0.onWillAddToHierarchy?(self, animated) }
        }
    }

    func presentationEventsListenerViewDidAppear(animated: Bool) {
        presentationEventsListeners.forEach { $0.onDidAppear?(self, animated) }
        if isBeingPresented || isMovingToParent {
            presentationEventsListeners.forEach { $0.onDidAddToHierarchy?(self, animated) }
        }
    }

    func presentationEventsListenerViewWillDisappear(animated: Bool) {
        presentationEventsListeners.forEach { $0.onWillDisappear?(self, animated) }
        if isBeingDismissed || isMovingFromParent {
            presentationEventsListeners.forEach { $0.onWillRemoveFromHierarchy?(self, animated) }
        }
    }

    func presentationEventsListenerViewDidDisappear(animated: Bool) {
        presentationEventsListeners.forEach { $0.onDidDisappear?(self, animated) }
        if isBeingDismissed || isMovingFromParent {
            presentationEventsListeners.forEach { $0.onDidRemoveFromHierarchy?(self, animated) }
        }
    }

}

fileprivate enum ListenersKeyHolder {
    nonisolated(unsafe) static var key: UInt8 = 0
}

fileprivate extension PresentationEventsNotifyingViewController {

    var presentationEventsListeners: [PresentationEventsListener] {
        get { (objc_getAssociatedObject(self, &ListenersKeyHolder.key) as? [PresentationEventsListener]) ?? [] }
        set { objc_setAssociatedObject(self, &ListenersKeyHolder.key, newValue, .OBJC_ASSOCIATION_RETAIN) }
    }

}
