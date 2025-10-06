//
//  CommonTableView.swift
//  Toolbox
//
//  Created by Alexander Goremykin on 24.01.2025.
//  Copyright © 2025 Onside. All rights reserved.
//

public import UIKit
import SwiftUI
import Combine

open class CommonTableView<Item>: UITableView, UITableViewDelegate, UITableViewDataSource {

    // MARK: - Public Nested

    public typealias Item = Item

    public struct ItemSelectionContext {
        public var cell: UITableViewCell?
        public var item: Item
        public var itemIndex: Int
    }

    // MARK: - Public Properties

    public weak var scrollDelegate: UIScrollViewDelegate?
    public var onItemSelected: ((ItemSelectionContext) -> Void)?
    public var onFetchNextPage: (() -> Void)?

    // MARK: - Public Properties

    public var items: [Item] = [] { didSet {
        if refreshControl?.isRefreshing ?? false {
            reloadSections(.init((0..<1)), with: .fade)
        } else {
            reloadData()
        }
        isInitialItems = false
    }}

    // MARK: - Constructors

    public init() {
        super.init(frame: .zero, style: .plain)
        setup()
    }

    required public init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods

    open func setup() {
        backgroundColor = .clear
        separatorStyle = .none
        delegate = self
        dataSource = self
        Publishers
            .Merge4(
                publisher(for: \.contentSize).map { $0.height }
                    .dropFirst()
                    .removeDuplicates()
                    .map { _ in },
                publisher(for: \.contentOffset).map { $0.y }
                    .dropFirst()
                    .removeDuplicates()
                    .map { _ in },
                publisher(for: \.frame).map { $0.height }
                    .dropFirst()
                    .removeDuplicates()
                    .map { _ in },
                publisher(for: \.safeAreaInsets).map { $0.bottom }
                    .dropFirst()
                    .removeDuplicates()
                    .map { _ in }
            )
            .sink { [weak self] in
                guard let slf = self, slf.frame.height > 0.0 else { return }
                let threshold = slf.contentSize.height - slf.contentOffset.y + slf.safeAreaInsets.bottom
                if threshold < 2.0 * slf.frame.height {
                    slf.onFetchNextPage?()
                }
            }
            .store(in: &cancellables)
    }

    public func precreateCell<Content: CombineBindableView>(
        withContentType contentType: Content.Type,
        reuseIdentifier: String? = nil,
        setupCell: ((CombineBindableTableViewCell<Content>) -> Void)? = nil
    ) {
        let reuseIdentifier = reuseIdentifier ?? defaultReuseIdentifier(forContentType: contentType)
        let cell = CombineBindableTableViewCell<Content>(style: .default, reuseIdentifier: reuseIdentifier)
        setupCell?(cell)
        if precreatedCells[reuseIdentifier] != nil {
            precreatedCells[reuseIdentifier]?.append(cell)
        } else {
            precreatedCells[reuseIdentifier] = [cell]
        }
    }

    public final func defaultReuseIdentifier<Content>(forContentType contentType: Content.Type) -> String {
        String(describing: contentType)
    }

    open func reuseIdentifier<Content>(forItem item: Item, contentType: Content.Type) -> String? {
        nil
    }

    open func cell(forItem item: Item, atIndexPath indexPath: IndexPath) -> UITableViewCell {
        .init()
    }

    open func height(forItem item: Item, atIndexPath indexPath: IndexPath) -> CGFloat {
        UITableView.automaticDimension
    }

    open func estimatedHeight(forItem item: Item, atIndexPath indexPath: IndexPath) -> CGFloat {
        UITableView.automaticDimension
    }

    // MARK: -

    open func cell<Cell: UITableViewCell>(
        ofType cellType: Cell.Type,
        reuseIdentifier: String,
        indexPath: IndexPath,
        margins: UIEdgeInsets
    ) -> Cell {
        let cell: Cell
        if let cellMaybe = dequeueReusableCell(withIdentifier: reuseIdentifier) as? Cell {
            cell = cellMaybe
        } else {
            if let precreatedCell = precreatedCells[reuseIdentifier]?.removeLastSafely() as? Cell {
                cell = precreatedCell
            } else {
                cell = Cell(style: .default, reuseIdentifier: reuseIdentifier)
            }
        }
        cell.contentView.preservesSuperviewLayoutMargins = false
        cell.contentView.layoutMargins = margins
        return cell
    }

    // MARK: -

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        items.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard indexPath.row < items.count else { assert(false); return .init() }
        return apply(cell(forItem: items[indexPath.row], atIndexPath: indexPath)) {
            $0.layer.zPosition = CGFloat(indexPath.item)
        }
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        guard indexPath.row < items.count else { assert(false); return 0.0 }
        return height(forItem: items[indexPath.row], atIndexPath: indexPath)
    }

    public func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        guard indexPath.row < items.count else { assert(false); return 0.0 }
        return estimatedHeight(forItem: items[indexPath.row], atIndexPath: indexPath)
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard indexPath.row < items.count else { assert(false); return }
        defer { tableView.deselectRow(at: indexPath, animated: true) }
        onItemSelected?(.init(
            cell: tableView.cellForRow(at: indexPath),
            item: items[indexPath.row],
            itemIndex: indexPath.row
        ))
    }

    public func tableView(_ tableView: UITableView, didEndDisplaying cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        (cell as? any BindableUI)?.unbind()
    }

    // MARK: -

    public func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        scrollDelegate?.scrollViewWillBeginDragging?(scrollView)
    }

    public func scrollViewDidScroll(_ scrollView: UIScrollView) {
        scrollDelegate?.scrollViewDidScroll?(scrollView)
    }

    public func scrollViewWillEndDragging(
        _ scrollView: UIScrollView,
        withVelocity velocity: CGPoint,
        targetContentOffset: UnsafeMutablePointer<CGPoint>
    ) {
        scrollDelegate?.scrollViewWillEndDragging?(
            scrollView,
            withVelocity: velocity,
            targetContentOffset: targetContentOffset
        )
    }

    public func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        scrollDelegate?.scrollViewDidEndDragging?(scrollView, willDecelerate: decelerate)
    }

    public func scrollViewWillBeginDecelerating(_ scrollView: UIScrollView) {
        scrollDelegate?.scrollViewWillBeginDecelerating?(scrollView)
    }

    public func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        scrollDelegate?.scrollViewDidEndDecelerating?(scrollView)
    }

    // MARK: -

    public func scrollToTop(animated: Bool) {
        setContentOffset(
            .init(x: 0.0, y: -(contentInset.top + safeAreaInsets.top)),
            animated: animated
        )
    }

    // MARK: - Private Properties

    private var cancellables: Set<AnyCancellable> = []

    private var precreatedCells: [String: [UITableViewCell]] = [:]

    private var isInitialItems = true

}

fileprivate extension CommonTableView {
    
    // MARK: - Private Methods

    func _reuseIdentifier<Content>(forItem item: Item, contentType: Content.Type) -> String {
        reuseIdentifier(forItem: item, contentType: contentType) ?? defaultReuseIdentifier(forContentType: contentType)
    }
    
    func suiCell<Content: SUIRootContent> (
        withContentType contentType: Content.Type,
        indexPath: IndexPath,
        margins: UIEdgeInsets,
        viewProvider: () -> some View
    ) -> UITableViewCell {
        guard indexPath.row < items.count else { assert(false); return .init() }
        let cell = self.cell(
            ofType: UITableViewCell.self,
            reuseIdentifier: _reuseIdentifier(
                forItem: items[indexPath.row],
                contentType: Content.self
            ),
            indexPath: indexPath,
            margins: margins
        )
        cell.contentConfiguration = UIHostingConfiguration { viewProvider() }.setup(margins: margins)
        return cell
    }

    func uiKitCell<Content: CombineBindableView> (
        withContentType contentType: Content.Type,
        indexPath: IndexPath,
        margins: UIEdgeInsets,
        stateApplier: (CombineBindableTableViewCell<Content>) -> Void
    ) -> UITableViewCell {
        let cell = self.cell(
            ofType: CombineBindableTableViewCell<Content>.self,
            reuseIdentifier: _reuseIdentifier(
                forItem: items[indexPath.row],
                contentType: Content.self
            ),
            indexPath: indexPath,
            margins: margins
        )
        stateApplier(cell)
        return cell
    }

}

public extension CommonTableView {

    func cell<Content: SUIRootContent> (
        withContentType contentType: Content.Type,
        indexPath: IndexPath,
        margins: UIEdgeInsets,
        driver: CombineBindableViewDriver<Content.ViewState, Content.Action>
    ) -> UITableViewCell {
        suiCell(
            withContentType: contentType,
            indexPath: indexPath,
            margins: margins,
            viewProvider: { Content.view(driveBy: driver) }
        )
    }

    func cell<Content: SUIRootContent> (
        withContentType contentType: Content.Type,
        indexPath: IndexPath,
        margins: UIEdgeInsets,
        contentViewState: Content.ViewState
    ) -> UITableViewCell {
        suiCell(
            withContentType: contentType,
            indexPath: indexPath,
            margins: margins,
            viewProvider: { Content.ignoringActionsView(withState: contentViewState) }
        )
    }

    func cell<Content: CombineBindableView> (
        withContentType contentType: Content.Type,
        indexPath: IndexPath,
        margins: UIEdgeInsets,
        driver: CombineBindableViewDriver<Content.ViewState, Content.Action>
    ) -> UITableViewCell {
        uiKitCell(
            withContentType: contentType,
            indexPath: indexPath,
            margins: margins,
            stateApplier: { $0.bind(to: driver) }
        )
    }

    func cell<Content: CombineBindableView> (
        withContentType contentType: Content.Type,
        indexPath: IndexPath,
        margins: UIEdgeInsets,
        contentViewState: Content.ViewState
    ) -> UITableViewCell {
        uiKitCell(
            withContentType: contentType,
            indexPath: indexPath,
            margins: margins,
            stateApplier: { $0.setViewState(contentViewState, actionHandler: { _ in }) }
        )
    }

}

fileprivate extension UIHostingConfiguration {

    func setup(margins: UIEdgeInsets) -> UIHostingConfiguration<Content, Background> {
        self.margins(.top, margins.top)
            .margins(.leading, margins.left)
            .margins(.trailing, margins.right)
            .margins(.bottom, margins.bottom)
            .minSize(width: 0.0, height: 0.0)
    }

}
