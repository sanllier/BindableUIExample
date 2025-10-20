//
//  CharacterDetailApiRequest.swift
//  BindableUIExample
//
//  Created by Александр Троицкий on 18.10.2025.
//

import Foundation

struct CharacterDetailApiRequest: ApiRequest {
    let characterId: Int
    
    init(characterId: Int) {
        self.characterId = characterId
    }
    
    var host: Api.Host {
        .rickAndMorty
    }
    
    var path: String {
        "/api/character/\(characterId)"
    }
    
    var queryItems: [URLQueryItem]? {
        nil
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

extension CharacterDetailApiRequest {
    static func character(id: Int) -> CharacterDetailApiRequest {
        CharacterDetailApiRequest(characterId: id)
    }
}