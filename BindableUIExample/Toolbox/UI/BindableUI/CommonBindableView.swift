//
//  CommonBindableView.swift
//
//  Created by Alexander Goremykin on 20.03.2024.
//

public import UIKit
public import Combine

open class CommonBindableView<Driver>: UIView, BindableView {

    // MARK: - Public Properties

    public private(set) var driver: Driver?

    var onWillBindCore: ((Driver, inout Set<AnyCancellable>) -> Void)?
    var onDidBindCore: ((Driver, inout Set<AnyCancellable>) -> Void)?
    
    var onWillUnbind: (() -> Void)?
    var onDidUnbind: (() -> Void)?

    // MARK: - Constructors

    override required public init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        setupConstraints()
        setupLogic(bag: &lifetimeBag)
    }

    required public init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods

    open func setupViews() {

    }

    open func setupConstraints() {

    }

    open func setupLogic(bag: inout Set<AnyCancellable>) {

    }

    public final func bind(to driver: Driver?) {
        bindBag.removeAll()
        self.driver = driver
        if let driver {
            onWillBindCore?(driver, &bindBag)
            bindCore(to: driver, withBag: &bindBag)
            onDidBindCore?(driver, &bindBag)
        } else {
            onWillUnbind?()
            unbind()
            onDidUnbind?()
        }
    }

    open func bindCore(to driver: Driver, withBag bag: inout Set<AnyCancellable>) {

    }

    open func unbind() {

    }

    // MARK: - Private Properties

    private var lifetimeBag = Set<AnyCancellable>()
    private var bindBag = Set<AnyCancellable>()

}
