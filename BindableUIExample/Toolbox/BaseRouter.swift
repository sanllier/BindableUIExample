//
//  BaseRouter.swift
//  Onside
//
//  Created by Alexander Goremykin on 26.08.2025.
//  Copyright © 2025 Onside. All rights reserved.
//

import UIKit

@MainActor
open class BaseRouter {

    // MARK: - Public Properties

    private(set) weak var localTransitionHandler: UIViewController?
    private(set) weak var scopeTransitionHandler: UIViewController?

    // MARK: - Constructors

    init(localTransitionHandler: UIViewController, scopeTransitionHandler: UIViewController? = nil) {
        self.localTransitionHandler = localTransitionHandler
        self.scopeTransitionHandler = scopeTransitionHandler ?? localTransitionHandler
    }

    // MARK: - Public Methods

    func dismiss(animated: Bool = true, completion: (() -> Void)? = nil) {
        localTransitionHandler?.dismiss(animated: animated, completion: completion)
    }

    func dismissScope(animated: Bool = true, completion: (() -> Void)? = nil) {
        scopeTransitionHandler?.dismiss(animated: true, completion: completion)
    }

    func pop(animated: Bool = true) {
        localTransitionHandler?.navigationController?.popViewController(animated: true)
    }

    func popToRoot(animated: Bool = true) {
        localTransitionHandler?.navigationController?.popToRootViewController(animated: animated)
    }

}
