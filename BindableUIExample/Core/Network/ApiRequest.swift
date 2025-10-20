
import Combine
import Foundation

protocol ApiRequest {
	var scheme: String { get }
	var host: Api.Host { get }
	var path: String { get }
	var queryItems: [URLQueryItem]? { get }
	var body: Data? { get }
	var method: Api.HTTPMethod { get }
	var headers: [String: String]? { get }
	var timeoutInterval: TimeInterval { get }
	var cachePolicy: URLRequest.CachePolicy { get }
	var urlRequest: URLRequest? { get }
}

extension ApiRequest {
	var scheme: String {
		"https"
	}

	var headers: [String: String]? {
		["Content-Type": "application/json"]
	}

	var timeoutInterval: TimeInterval {
		Api.timeoutInterval
	}

	var cachePolicy: URLRequest.CachePolicy {
		.reloadIgnoringLocalAndRemoteCacheData
	}

	var urlRequest: URLRequest? {
		var components = URLComponents()
		components.scheme = scheme
		components.path = path
        components.host = "rickandmortyapi.com"
		components.queryItems = queryItems

		guard let url = components.url else {
			return nil
		}

		var request = URLRequest(url: url)
		request.timeoutInterval = timeoutInterval
		request.cachePolicy = cachePolicy
		request.httpMethod = method.rawValue
		request.httpBody = body
		headers?.forEach { key, value in
			request.addValue(value, forHTTPHeaderField: key)
		}

		return request
	}
}
