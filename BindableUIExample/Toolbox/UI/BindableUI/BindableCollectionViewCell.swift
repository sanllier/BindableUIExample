//
//  BindableCollectionViewCell.swift
//
//  Created by Alexander Goremykin on 20.03.2024.
//

public import UIKit
public import Combine

open class BindableCollectionViewCell<ContentView: UIView & BindableUI>: UICollectionViewCell, BindableUI {

    // MARK: - Public Properties

    public static var reuseIdentifier: String { NSStringFromClass(Self.self) }
    public private(set) var driver: ContentView.Driver?

    // MARK: - Constructors

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        setupConstraints()
    }

    required public init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods

    open func setupViews() {
        contentView.addSubview(contentImpl)
    }

    open func setupConstraints() {
        contentImpl.translatesAutoresizingMaskIntoConstraints = false
        [
            contentImpl.topAnchor.constraint(equalTo: contentView.layoutMarginsGuide.topAnchor),
            contentImpl.leftAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leftAnchor),
            contentImpl.rightAnchor.constraint(equalTo: contentView.layoutMarginsGuide.rightAnchor),
            contentImpl.bottomAnchor.constraint(equalTo: contentView.layoutMarginsGuide.bottomAnchor)
        ].forEach {
            $0.priority = .defaultHigh
            $0.isActive = true
        }
    }

    public final func bind(to driver: ContentView.Driver?) {
        bindBag.removeAll()
        self.driver = driver
        guard let driver else { return }
        bindCore(to: driver, withBag: &bindBag)
    }

    open func bindCore(to driver: ContentView.Driver, withBag bag: inout Set<AnyCancellable>) {
        contentImpl.bind(to: driver)
    }

    // MARK: - Private Properties

    private var bindBag = Set<AnyCancellable>()

    private let contentImpl = ContentView()

}

public extension UICollectionView {

    func register<Content>(_ type: BindableCollectionViewCell<Content>.Type) {
        register(type, forCellWithReuseIdentifier: type.reuseIdentifier)
    }

    func dequeueReusableBindableCell<Content>(
        _ type: BindableCollectionViewCell<Content>.Type,
        indexPath: IndexPath
    ) -> BindableCollectionViewCell<Content> {
        let cellMaybe = dequeueReusableCell(withReuseIdentifier: type.reuseIdentifier, for: indexPath)
        guard let cell = cellMaybe as? BindableCollectionViewCell<Content> else {
            assert(false)
            return .init(frame: .zero)
        }
        return cell
    }

}
