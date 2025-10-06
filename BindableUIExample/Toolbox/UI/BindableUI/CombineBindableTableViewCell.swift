//
//  CombineBindableTableViewCell.swift
//  Toolbox
//
//  Created by Alexander Goremykin on 04.02.2025.
//  Copyright © 2025 Onside. All rights reserved.
//

public final class CombineBindableTableViewCell<ContentView: CombineBindableView>:
    BindableTableViewCell<ContentView>, CombineBindableUI
{

    // MARK: - Public Nested

    public typealias ViewState = ContentView.ViewState
    public typealias Action = ContentView.Action

    // MARK: - Public Methods

    public func setViewState(_ viewState: ViewState, actionHandler: @escaping (Action) -> Void) {
        _contentView.setViewState(viewState, actionHandler: actionHandler)
    }
    
}
