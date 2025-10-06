//
//  CommonBindableViewController.swift
//
//  Created by Alexander Goremykin on 20.03.2024.
//

public import UIKit
public import Combine

open class CommonBindableViewController<Driver>: CommonViewController, BindableUI {

    // MARK: - Public Properties
    
    open var viewClass: CommonBindableView<Driver>.Type { CommonBindableView<Driver>.self }
    public var driver: Driver? { _view.driver }

    // MARK: - Constructors

    public required override init() {
        super.init()
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods

    public override func loadView() {
        view = apply(viewClass.init(frame: .zero)) {
            $0.onWillBindCore = { [weak self] in self?.viewWillBind(to: $0, withBag: &$1) }
            $0.onDidBindCore = { [weak self] in self?.viewDidBind(to: $0, withBag: &$1) }
            $0.onWillUnbind = { [weak self] in self?.viewWillUnbind() }
            $0.onDidUnbind = { [weak self] in self?.viewDidUnbind() }
        }
    }

    override open func viewDidLoad() {
        super.viewDidLoad()
        delayedDriver.flatMap { bind(to: $0) }
        delayedDriver = nil
    }

    public final func bind(to driver: Driver?) {
        if isViewLoaded {
            _view.bind(to: driver)
        } else {
            delayedDriver = driver
        }
    }

    open func viewWillBind(to driver: Driver, withBag bag: inout Set<AnyCancellable>) {
        
    }

    open func viewDidBind(to driver: Driver, withBag bag: inout Set<AnyCancellable>) {
        
    }

    open func viewWillUnbind() {
        
    }

    open func viewDidUnbind() {
        
    }

    // MARK: - Private Properties

    private var _view: CommonBindableView<Driver> { view as! CommonBindableView<Driver> }

    private var delayedDriver: Driver?

}
