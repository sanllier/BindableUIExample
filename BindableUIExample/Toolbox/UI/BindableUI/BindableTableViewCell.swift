//
//  BindableTableViewCell.swift
//
//  Created by Alexander Goremykin on 20.03.2024.
//

public import UIKit

public class BindableTableViewCell<ContentView: UIView & BindableUI>: UITableViewCell, BindableUI {

    // MARK: - Public Properties

    public static var reuseIdentifier: String { NSStringFromClass(Self.self) }
    public private(set) var driver: ContentView.Driver?

    let _contentView = ContentView()
    
    // MARK: - Constructors

    override public init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(_contentView)
        _contentView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            _contentView.topAnchor.constraint(equalTo: contentView.layoutMarginsGuide.topAnchor),
            _contentView.leftAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leftAnchor),
            _contentView.rightAnchor.constraint(equalTo: contentView.layoutMarginsGuide.rightAnchor),
            _contentView.bottomAnchor.constraint(equalTo: contentView.layoutMarginsGuide.bottomAnchor)
        ])
    }

    required public init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods

    override public func updateConstraints() {
        super.updateConstraints()
        _contentView.setLayoutWidthHint(
            bounds.width - contentView.layoutMargins.left - contentView.layoutMargins.right
        )
    }

    public func bind(to driver: ContentView.Driver?) {
        _contentView.bind(to: driver)
    }

}
