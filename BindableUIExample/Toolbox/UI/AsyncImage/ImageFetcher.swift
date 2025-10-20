
import UIKit
import Combine

enum ImageFetcherError: Error {
	case invalidUrl
	case invalidData
}

actor ImageFetcher {
	private enum TaskStatus {
		case inProgress(Task<UIImage, Error>)
		case completed(UIImage)
	}

	private lazy var requestsStatus: [URLRequest: TaskStatus] = [:]

	deinit {
		print("\(type(of: self)) deinited")
	}

	func asyncFetch(_ url: URL) async throws -> UIImage {
		var urlRequest = URLRequest(url: url)
		urlRequest.timeoutInterval = 10
		return try await asyncFetch(urlRequest)
	}

	func asyncFetch(_ urlRequest: URLRequest) async throws -> UIImage {
		if let status = requestsStatus[urlRequest] {
			switch status {
			case .completed(let image):
				return image
			case .inProgress(let task):
				return try await task.value
			}
		}

		if let image = try imageFromCache(urlRequest) {
			requestsStatus[urlRequest] = .completed(image)
			return image
		}

		let task = dataTask(urlRequest)

		requestsStatus[urlRequest] = .inProgress(task)

		let image = try await task.value

		requestsStatus[urlRequest] = .completed(image)

		return image
	}

	nonisolated func fetch(_ url: URL) -> AnyPublisher<UIImage, Error> {
		var urlRequest = URLRequest(url: url)
		urlRequest.timeoutInterval = 10
		return fetch(urlRequest)
	}

	nonisolated func fetch(_ urlRequest: URLRequest) -> AnyPublisher<UIImage, Error> {
		Future { [unowned self] promise in
			Task {
				do {
					let image = try await asyncFetch(urlRequest)
					promise(.success(image))
				} catch {
					promise(.failure(error))
				}
			}
		}
		.eraseToAnyPublisher()
	}

	func imageFromCache(_ urlRequest: URLRequest) throws -> UIImage? {
		guard let url = urlRequest.url else {
			throw ImageFetcherError.invalidUrl
		}
		return TemporaryImageCache.shared[url]
	}

	private func persistImage(_ image: UIImage, for urlRequest: URLRequest) throws {
		guard let url = urlRequest.url else {
			throw ImageFetcherError.invalidUrl
		}
		TemporaryImageCache.shared[url] = image
	}

	private func dataTask(_ urlRequest: URLRequest) -> Task<UIImage, Error> {
		Task {
			do {
				let (data, _) = try await URLSession.shared.data(for: urlRequest)

				if let image = UIImage(data: data) {
					try persistImage(image, for: urlRequest)
					return image
				} else {
					throw ImageFetcherError.invalidData
				}
			} catch {
				requestsStatus[urlRequest] = nil
				throw ImageFetcherError.invalidData
			}
		}
	}
}
