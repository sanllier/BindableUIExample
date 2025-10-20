import Foundation

enum CharacterServiceError: Error {
    case networkError(Error)
    case decodingError(Error)
    case invalidCharacterId
    case unknown
    
    init(_ error: Error) {
        if let decodingError = error as? DecodingError {
            self = .decodingError(decodingError)
        } else {
            self = .networkError(error)
        }
    }
}

extension CharacterServiceError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .networkError(let error):
            return "Ошибка сети: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Ошибка декодирования: \(error.localizedDescription)"
        case .invalidCharacterId:
            return "Неверный ID персонажа"
        case .unknown:
            return "Неизвестная ошибка"
        }
    }
}
