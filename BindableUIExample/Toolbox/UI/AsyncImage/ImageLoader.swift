
import SwiftUI
import Combine

final class ImageLoader: ObservableObject {
	@Published
	var image: UIImage?

	private var cache: ImageCache?

	private(set) var isLoading: Bool
	private(set) var url: URL?
	private var cancellable: AnyCancellable?

	init(
		url: URL?,
		cache: ImageCache?
	) {
		self.url = url
		self.cache = cache
		isLoading = false
	}

	deinit {
		cancel()
	}

	func load(size: CGSize) {
		guard let url, !isLoading else { return }

		if let image = cache?[url] {
			self.image = image
			return
		}

		cancellable = URLSession(configuration: .default)
			.dataTaskPublisher(for: url)
			.tryMap { [weak self] data, response -> Data in
				guard let httpResponse = response as? HTTPURLResponse else {
					throw URLError(.badServerResponse)
				}
				return try self?.handleError(data: data, response: httpResponse) ?? data
			}
			.map { UIImage(data: $0) }
			.replaceError(with: nil)
			.handleEvents(
				receiveSubscription: { [weak self] _ in self?.onStart() },
				receiveOutput: { [weak self] in self?.cache($0) },
				receiveCompletion: { [weak self] _ in self?.onFinish() },
				receiveCancel: { [weak self] in self?.onFinish() }
			)
			.receive(on: DispatchQueue.main)
			.sink { [weak self] in self?.image = $0 }
	}
}

extension ImageLoader {
	private func cancel() {
		cancellable?.cancel()
	}

	private func onStart() {
		isLoading = true
	}

	private func onFinish() {
		isLoading = false
	}

	private func cache(_ image: UIImage?) {
		guard let url else { return }
		image.map { cache?[url] = $0 }
	}
}

extension ImageLoader {
	/// Упрощенная обработка ошибок для загрузки изображений
	func handleError(data: Data, response: HTTPURLResponse) throws -> Data {
		switch response.statusCode {
		case 200...299:
			return data
		default:
			throw URLError(.badServerResponse)
		}
	}
}
