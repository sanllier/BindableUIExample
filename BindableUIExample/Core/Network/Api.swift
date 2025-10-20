
import Foundation

enum Api {
	enum HTTPMethod: String {
		case get = "GET"
		case post = "POST"
		case put = "PUT"
		case delete = "DELETE"
		case patch = "PATCH"
	}

	enum Host {
		case rickAndMorty
		
		func name() -> String {
			switch self {
			case .rickAndMorty:
				return "rickandmortyapi.com"
			}
		}
	}

	enum Client {
		case `default`(session: URLSession)

		var session: URLSession {
			switch self {
			case .default(let session):
				return session
			}
		}
	}

	struct Error: Swift.Error {
		let code: Int
		let data: Data
	}

	static var timeoutInterval: TimeInterval = 10
}
