//
//  CommonCombineBindableViewStateProvider.swift
//  Toolbox
//
//  Created by Alexander Goremykin on 07.10.2024.
//
//

@MainActor
public protocol CommonCombineBindableViewStateProvider {
    associatedtype ViewState: Equatable
    func viewState() -> ViewState
}
