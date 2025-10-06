//
//  UIKitExampleViewController.swift
//  BindableUIExample
//
//  Created by Alexander Goremykin on 06.10.2025.
//

import UIKit
import SwiftUI

final class UIKitExampleViewController: CommonCombineBindableViewController<
    ExampleScreenViewState,
    ExampleScreenAction
> {

    // MARK: - Public Methods

    override func setupViews() {
        super.setupViews()
        view.backgroundColor = .systemBackground
        [titleView, doubleButtonView, halfButtonView].forEach {
            view.addSubview($0)
        }
    }

    override func setupConstraints() {
        super.setupConstraints()
        [titleView, doubleButtonView, halfButtonView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        let enclosingLayoutGuide = UILayoutGuide()
        view.addLayoutGuide(enclosingLayoutGuide)
        let buttonsLayoutGuide = UILayoutGuide()
        view.addLayoutGuide(buttonsLayoutGuide)
        NSLayoutConstraint.activate([
            enclosingLayoutGuide.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            enclosingLayoutGuide.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            enclosingLayoutGuide.leftAnchor.constraint(equalTo: view.leftAnchor),
            enclosingLayoutGuide.rightAnchor.constraint(equalTo: view.rightAnchor),

            titleView.topAnchor.constraint(equalTo: enclosingLayoutGuide.topAnchor),
            titleView.leftAnchor.constraint(equalTo: enclosingLayoutGuide.leftAnchor),
            titleView.rightAnchor.constraint(equalTo: enclosingLayoutGuide.rightAnchor),

            buttonsLayoutGuide.topAnchor.constraint(equalTo: titleView.bottomAnchor, constant: 30.0),
            buttonsLayoutGuide.centerXAnchor.constraint(equalTo: enclosingLayoutGuide.centerXAnchor),
            buttonsLayoutGuide.bottomAnchor.constraint(equalTo: enclosingLayoutGuide.bottomAnchor),

            doubleButtonView.topAnchor.constraint(equalTo: buttonsLayoutGuide.topAnchor),
            doubleButtonView.leftAnchor.constraint(equalTo: buttonsLayoutGuide.leftAnchor),
            doubleButtonView.bottomAnchor.constraint(equalTo: buttonsLayoutGuide.bottomAnchor),

            halfButtonView.topAnchor.constraint(equalTo: buttonsLayoutGuide.topAnchor),
            halfButtonView.leftAnchor.constraint(equalTo: doubleButtonView.rightAnchor, constant: 20.0),
            halfButtonView.rightAnchor.constraint(equalTo: buttonsLayoutGuide.rightAnchor),
            halfButtonView.bottomAnchor.constraint(equalTo: buttonsLayoutGuide.bottomAnchor)
        ])
        [doubleButtonView, halfButtonView].forEach {
            $0.setContentHuggingPriority(.required, for: .vertical)
        }
    }

    override func viewDidApplyViewState(_ viewState: ExampleScreenViewState) {
        super.viewDidApplyViewState(viewState)
        UIView.transition(with: titleView, duration: 0.12, options: .transitionCrossDissolve) {
            self.titleView.text = "\(viewState.value)"
        }
    }

    // MARK: - Private Properties

    private lazy var titleView = apply(UILabel(frame: .zero)) {
        $0.textAlignment = .center
        $0.font = .systemFont(ofSize: 50.0, weight: .bold)
        $0.textColor = .label
    }

    private lazy var doubleButtonView = apply(SUIContentBindableView<FancyButtonWrapper>(frame: .zero)) {
        $0.safeAreaRegions = []
        $0.containerViewController = self
        $0.setViewState(.init(title: "*"), actionHandler: { [weak self] in
            switch $0 {
            case .tap: self?.send(.double)
            }
        })
    }
    private lazy var halfButtonView = apply(SUIContentBindableView<FancyButtonWrapper>(frame: .zero)) {
        $0.safeAreaRegions = []
        $0.containerViewController = self
        $0.setViewState(.init(title: "/"), actionHandler: { [weak self] in
            switch $0 {
            case .tap: self?.send(.half)
            }
        })
    }

}

fileprivate struct FancyButtonWrapper: SUIRootContent {

    struct ViewState: Equatable {
        var title: String
    }

    enum Action {
        case tap
    }

    private let viewStore: ViewStore

    init(viewStore: ViewStore) {
        self.viewStore = viewStore
    }

    var body: some View {
        FancyButton(title: viewStore.title, viewStore: viewStore, action: .tap)
    }

}
