//
//  SUIContentBindableView.swift
//
//  Created by Alexander Goremykin on 19.07.2024.
//

public import SwiftUI

public final class SUIContentBindableView<Content: SUIRootContent>:
    ConfigurableSUIContentBindableView<Content, SUIRoot<Content>>
{

    // MARK: - Constructors

    required public init(frame: CGRect) {
        super.init(frame: frame, contentConfigurator: { $0 })
    }

    public required init(viewState: ViewState, actionHandler: @escaping (Action) -> Void) {
        fatalError("init(viewState:actionHandler:) has not been implemented")
    }

    required public init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

}

public class ConfigurableSUIContentBindableView<Content: SUIRootContent, ConfiguredContent: View>:
    CommonCombineBindableView<Content.ViewState, Content.Action>,
    LayoutWidthHintable
{

    // MARK: - Public Properties

    public weak var containerViewController: UIViewController?
    public var safeAreaRegions: SafeAreaRegions = .all { didSet {
        if #available(iOS 16.4, *) {
            hostingController?.safeAreaRegions = safeAreaRegions
        }
    }}
    public var additionalSafeAreaInsets: UIEdgeInsets = .zero { didSet {
        hostingController?.additionalSafeAreaInsets = additionalSafeAreaInsets
    }}

    override public var intrinsicContentSize: CGSize {
        guard let hostingController else {
            return .init(width: UIView.noIntrinsicMetric, height: UIView.noIntrinsicMetric)
        }
        return hostingController.view.intrinsicContentSize
    }

    public var layoutWidthHint: CGFloat = 0.0 { didSet {
        hostingController?.view.frame.size.width = layoutWidthHint
    }}

    // MARK: - Constructors

    public init(frame: CGRect = .zero, contentConfigurator: @escaping ((SUIRoot<Content>) -> ConfiguredContent)) {
        self.contentConfigurator = contentConfigurator
        super.init(frame: frame)
    }

    required public init(frame: CGRect) {
        fatalError("init(frame:) has not been implemented")
    }

    public required init(viewState: ViewState, actionHandler: @escaping (Action) -> Void) {
        fatalError("init(viewState:actionHandler:) has not been implemented")
    }

    required public init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods

    public final override func setNeedsLayout() {
        super.setNeedsLayout()
        hostingController?.view.setNeedsLayout()
    }

    public final override func layoutIfNeeded() {
        super.layoutIfNeeded()
        hostingController?.view.layoutIfNeeded()
    }

    public final override func applyViewState(_ viewState: ViewState) {
        super.applyViewState(viewState)
        if let contentDriver {
            contentDriver.setViewState(viewState)
        } else {
            contentDriver = apply(.init(
                viewState: viewState,
                actionHandler: { [weak self] in self?.send($0) }
            )) {
                hostingController = .init(rootView: contentConfigurator(.init(driver: $0)))
            }
        }
    }

    // MARK: - Private Properties

    private let contentConfigurator: ((SUIRoot<Content>) -> ConfiguredContent)

    private var hostingController: CommonHostingController<ConfiguredContent>? {
        didSet {
            if oldValue?.parent != nil {
                oldValue?.willMove(toParent: nil)
                oldValue?.removeFromParent()
            }
            oldValue?.view.removeFromSuperview()
            if oldValue?.parent != nil {
                oldValue?.didMove(toParent: nil)
            }
            if let hostingController {
                hostingController.sizingOptions = .intrinsicContentSize
                if #available(iOS 16.4, *) {
                    hostingController.safeAreaRegions = safeAreaRegions
                }
                hostingController.additionalSafeAreaInsets = additionalSafeAreaInsets
                containerViewController.flatMap {
                    hostingController.willMove(toParent: $0)
                    $0.addChild(hostingController)
                }
                addSubview(hostingController.view)
                hostingController.view.backgroundColor = .clear
                hostingController.view.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    hostingController.view.topAnchor.constraint(equalTo: topAnchor),
                    hostingController.view.leftAnchor.constraint(equalTo: leftAnchor),
                    hostingController.view.rightAnchor.constraint(equalTo: rightAnchor),
                    hostingController.view.bottomAnchor.constraint(equalTo: bottomAnchor)
                ])
                containerViewController.flatMap { hostingController.didMove(toParent: $0) }
            }
        }
    }

    private var contentDriver: PassthroughCombineBindableViewDriver<Content.ViewState, Content.Action>?
    
}
