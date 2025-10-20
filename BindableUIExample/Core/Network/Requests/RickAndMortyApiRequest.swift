//
//  RickAndMortyApiRequest.swift
//  BindableUIExample
//
//  Created by Александр Троицкий on 11.10.2025.
//

import Foundation

struct RickAndMortyApiRequest: ApiRequest {
    let page: Int?
    
    init(page: Int? = nil) {
        self.page = page
    }
    
    var host: Api.Host {
        .rickAndMorty
    }
    
    var path: String {
        "/api/character"
    }
    
    var queryItems: [URLQueryItem]? {
        guard let page = page else { return nil }
        return [URLQueryItem(name: "page", value: "\(page)")]
    }
    
    var body: Data? {
        nil
    }
    
    var method: Api.HTTPMethod {
        .get
    }
    
    var headers: [String: String]? {
        nil // Rick and Morty API не требует специальных заголовков
    }
}

// MARK: - Convenience Methods

extension RickAndMortyApiRequest {
    static var firstPage: RickAndMortyApiRequest {
        RickAndMortyApiRequest(page: 1)
    }
    
    static func page(_ pageNumber: Int) -> RickAndMortyApiRequest {
        RickAndMortyApiRequest(page: pageNumber)
    }
    
    static var all: RickAndMortyApiRequest {
        RickAndMortyApiRequest(page: nil)
    }
}