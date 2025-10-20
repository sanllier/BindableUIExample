import Combine
import Foundation

protocol CharacterServiceInput {
    func characters(page: Int?) -> AnyPublisher<CharacterList, CharacterServiceError>
    func character(id: Int) -> AnyPublisher<Character, CharacterServiceError>
}

final class CharacterService {
    private let client: ApiClient
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(client: ApiClient, encoder: JSONEncoder, decoder: JSONDecoder) {
        self.client = client
        self.encoder = encoder
        self.decoder = decoder
    }
}

extension CharacterService: CharacterServiceInput {
    func characters(page: Int? = nil) -> AnyPublisher<CharacterList, CharacterServiceError> {
        let request = page != nil ? RickAndMortyApiRequest.page(page!) : RickAndMortyApiRequest.firstPage
        
        return client.dataTask(request)
            .decode(type: CharacterList.self, decoder: decoder)
            .mapError(CharacterServiceError.init)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

    func character(id: Int) -> AnyPublisher<Character, CharacterServiceError> {
        guard id > 0 else {
            return Fail(error: CharacterServiceError.invalidCharacterId)
                .eraseToAnyPublisher()
        }
        
        return client.dataTask(CharacterDetailApiRequest.character(id: id))
            .decode(type: Character.self, decoder: decoder)
            .mapError(CharacterServiceError.init)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}

// MARK: - Convenience Extension

extension CharacterService {
    static var `default`: CharacterService {
        CharacterService(
            client: Api.Client.default(session: URLSession.shared),
            encoder: JSONEncoder(),
            decoder: JSONDecoder()
        )
    }
    
    func firstPage() -> AnyPublisher<CharacterList, CharacterServiceError> {
        characters(page: 1)
    }
    
    func nextPage(_ currentPage: Int) -> AnyPublisher<CharacterList, CharacterServiceError> {
        characters(page: currentPage + 1)
    }
}
