
import Combine
import Foundation

protocol ApiClient {
	func dataTask(_ request: ApiRequest) -> AnyPublisher<Data, Error>
	func dataTask(_ request: URLRequest) -> AnyPublisher<Data, Error>

	func asyncDataTask(_ apiRequest: ApiRequest) async throws -> Data
	func asyncDataTask(_ urlRequest: URLRequest) async throws -> Data
}

extension Api.Client: ApiClient {
	func dataTask(_ request: ApiRequest) -> AnyPublisher<Data, Error> {
		guard let urlRequest = request.urlRequest else {
			return Fail(error: URLError(.badURL))
				.eraseToAnyPublisher()
		}
		return dataTask(urlRequest)
	}

	func dataTask(_ request: URLRequest) -> AnyPublisher<Data, Error> {
		#if DEBUG
		NetworkLogger.shared.log(request: request)
		#endif
		return session.dataTaskPublisher(for: request)
			.tryMap { data, response -> Data in
				guard let response = response as? HTTPURLResponse else {
					throw URLError(.badServerResponse)
				}

				#if DEBUG
				NetworkLogger.shared.log(body: data, response: response)
				#endif
				switch response.statusCode {
				case 200...299:
                    return data
				default:
					throw Api.Error(code: response.statusCode, data: data)
				}
			}
			.mapError { error in
				switch error {
				case let urlError as URLError:
					return urlError
				default:
					return error
				}
			}
			.eraseToAnyPublisher()
	}
}

extension Api.Client {
	func asyncDataTask(_ apiRequest: ApiRequest) async throws -> Data {
		guard let urlRequest = apiRequest.urlRequest else {
			throw URLError(.badURL)
		}
		return try await asyncDataTask(urlRequest)
	}

	func asyncDataTask(_ urlRequest: URLRequest) async throws -> Data {
		var subscription: AnyCancellable?
		return try await withUnsafeThrowingContinuation { continuation in
			subscription = dataTask(urlRequest)
				.sink { completion in
					switch completion {
					case .failure(let error):
						continuation.resume(throwing: error)
					case .finished:
						subscription?.cancel()
					}
				} receiveValue: { data in
					continuation.resume(returning: data)
				}
		}
	}
}
