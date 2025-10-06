//
//  CombineBindableUISUIWrapper.swift
//  Toolbox
//
//  Created by Alexander Goremykin on 23.01.2025.
//  Copyright © 2025 Onside. All rights reserved.
//

public import SwiftUI

public enum CombineBindableUISUIWrapperSizingMode {
    case proposed
    case intrinsicContentSize
    case autoFittingWidth
    case autoFittingHeight
}

public protocol CombineBindableUISUIWrapperSizingModeProvider {
    static var value: CombineBindableUISUIWrapperSizingMode { get }
}

public enum ProposedSizingMode: CombineBindableUISUIWrapperSizingModeProvider {
    static public var value: CombineBindableUISUIWrapperSizingMode { .proposed }
}

public enum ICSSizingMode: CombineBindableUISUIWrapperSizingModeProvider {
    static public var value: CombineBindableUISUIWrapperSizingMode { .intrinsicContentSize }
}

public enum AutoFittingWidthSizingMode: CombineBindableUISUIWrapperSizingModeProvider {
    static public var value: CombineBindableUISUIWrapperSizingMode { .autoFittingWidth }
}

public enum AutoFittingHeightSizingMode: CombineBindableUISUIWrapperSizingModeProvider {
    static public var value: CombineBindableUISUIWrapperSizingMode { .autoFittingHeight }
}

public struct CombineBindableUISUIWrapper<
    Content: CombineBindableView,
    SizingMode: CombineBindableUISUIWrapperSizingModeProvider
>:
    UIViewRepresentable,
    SUIRootContent
    where Content.ViewState: Equatable
{

    // MARK: - Public Nested

    @MainActor
    public final class Coordinator {

        // MARK: - Public Properties

        fileprivate private(set) lazy var view = Content()

        // MARK: - Constructors

        fileprivate init(actionHandler: @escaping (Content.Action) -> Void) {
            self.actionHandler = actionHandler
        }

        // MARK: - Public Methods

        fileprivate func updateViewState(with viewState: ViewState) {
            view.setViewState(viewState, actionHandler: actionHandler)
        }

        // MARK: - Private Properties

        private let actionHandler: (Content.Action) -> Void

    }

    // MARK: - Public Properties

    public typealias UIViewType = Content
    public typealias ViewState = Content.ViewState
    public typealias Action = Content.Action

    private let viewStore: ViewStore

    // MARK: - Constructors

    public init(viewStore: ViewStore) {
        self.viewStore = viewStore
    }

    // MARK: - Public Methods

    public func makeCoordinator() -> Coordinator {
        .init(actionHandler: { viewStore.send($0) })
    }

    public func makeUIView(context: Context) -> UIViewType {
        context.coordinator.view
    }

    public func updateUIView(_ uiView: UIViewType, context: Context) {
        context.coordinator.updateViewState(with: viewStore.viewState)
    }

    public func sizeThatFits(_ proposal: ProposedViewSize, uiView: Content, context: Context) -> CGSize? {
        switch SizingMode.value {
        case .proposed:
            return proposal.replacingUnspecifiedDimensions()
        case .intrinsicContentSize:
            proposal.width.map { uiView.setLayoutWidthHint($0) }
            let ics = uiView.intrinsicContentSize
            let fixedProposal = proposal.replacingUnspecifiedDimensions()
            return .init(
                width: ics.width != UIView.noIntrinsicMetric ? ics.width : (fixedProposal.width),
                height: ics.height != UIView.noIntrinsicMetric ? ics.height : (fixedProposal.height)
            )
        case .autoFittingWidth:
            proposal.width.map { uiView.setLayoutWidthHint($0) }
            return uiView.systemLayoutSizeFitting(
                .init(
                    width: proposal.width ?? .greatestFiniteMagnitude,
                    height: UIView.layoutFittingCompressedSize.height
                ),
                withHorizontalFittingPriority: .required,
                verticalFittingPriority: .fittingSizeLevel
            )
        case .autoFittingHeight:
            proposal.width.map { uiView.setLayoutWidthHint($0) }
            return uiView.systemLayoutSizeFitting(
                .init(
                    width: UIView.layoutFittingCompressedSize.height,
                    height: proposal.height ?? .greatestFiniteMagnitude
                ),
                withHorizontalFittingPriority: .fittingSizeLevel,
                verticalFittingPriority: .required
            )
        }
    }

}
