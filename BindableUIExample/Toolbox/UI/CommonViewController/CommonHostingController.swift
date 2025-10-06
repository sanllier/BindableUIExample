//
//  CommonHostingController.swift
//  Toolbox
//
//  Created by Alexander Goremykin on 28.05.2025.
//  Copyright © 2025 Onside. All rights reserved.
//

public import SwiftUI
import Combine

open class CommonHostingController<Content: View>:
    UIHostingController<Content>,
    PresentationEventsNotifyingViewController
{

    // MARK: - Constructors

    public init(rootView: Content, disableSafeAreaEdges: UIRectEdge = []) {
        super.init(rootView: rootView)
        if !disableSafeAreaEdges.isEmpty {
            self.disableSafeArea(edges: disableSafeAreaEdges)
        }
    }

    public required dynamic init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Pulic Methods

    open override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        presentationEventsListenerViewWillAppear(animated: animated)
    }

    open override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        presentationEventsListenerViewDidAppear(animated: animated)
    }

    open override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        presentationEventsListenerViewWillDisappear(animated: animated)
    }

    open override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        presentationEventsListenerViewDidDisappear(animated: animated)
    }

    open override func present(
        _ viewControllerToPresent: UIViewController,
        animated flag: Bool,
        completion: (() -> Void)? = nil
    ) {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        super.present(viewControllerToPresent, animated: flag, completion: completion)
    }

}

fileprivate extension CommonHostingController {

    // MARK: - Private Methods

    func disableSafeArea(edges: UIRectEdge) {
        guard let viewClass = object_getClass(view) else { return }
        let subclassName = String(cString: class_getName(viewClass))
            .appending("_IgnoreSafeArea_\(edges.rawValue)")

        if let viewSubclass = NSClassFromString(subclassName) {
            object_setClass(view, viewSubclass)
        } else {
            guard let viewClassNameUtf8 = (subclassName as NSString).utf8String,
                  let viewSubclass = objc_allocateClassPair(viewClass, viewClassNameUtf8, 0)
            else {
                return
            }
            guard let method = class_getInstanceMethod(UIView.self, #selector(getter: UIView.safeAreaInsets)) else {
                objc_disposeClassPair(viewSubclass)
                return
            }
            guard let originalImp = class_getMethodImplementation(viewClass, #selector(getter: UIView.safeAreaInsets)) else {
                objc_disposeClassPair(viewSubclass)
                return
            }
            typealias OriginalSafeAreaInsets = @convention(c) (AnyObject, Selector) -> UIEdgeInsets
            let originalSafeAreaInsets: OriginalSafeAreaInsets = unsafeBitCast(originalImp, to: OriginalSafeAreaInsets.self)
            let newImplementationBlock: @convention(block) (AnyObject) -> UIEdgeInsets = { viewObject in
                var insets = originalSafeAreaInsets(viewObject, #selector(getter: UIView.safeAreaInsets))
                if edges.contains(.top) { insets.top = 0.0 }
                if edges.contains(.left) { insets.left = 0.0 }
                if edges.contains(.bottom) { insets.bottom = 0.0 }
                if edges.contains(.right) { insets.right = 0.0 }
                return insets
            }
            class_addMethod(
                viewSubclass,
                #selector(getter: UIView.safeAreaInsets),
                imp_implementationWithBlock(newImplementationBlock),
                method_getTypeEncoding(method)
            )
            objc_registerClassPair(viewSubclass)
            object_setClass(view, viewSubclass)
        }
    }
    
}
