
import SwiftUI

struct AsyncImage<Content: View, Placeholder: View>: View {
	@ObservedObject
	private var loader: ImageLoader

	private let placeholder: Placeholder
	private let image: (UIImage) -> Content

	init(
		url: URL?,
		@ViewBuilder placeholder: () -> Placeholder,
		@ViewBuilder image: @escaping (UIImage) -> Content,
		imageCache: ImageCache = TemporaryImageCache.shared
	) {
		self.placeholder = placeholder()
		self.image = image
		loader = ImageLoader(url: url, cache: imageCache)
	}

	var body: some View {
		GeometryReader { geometry in
			content
				.onAppear {
					loader.load(size: geometry.size)
				}
		}
	}
}

extension AsyncImage {
	@ViewBuilder
	private var content: some View {
		if let loaderImage = loader.image {
			image(loaderImage)
		} else {
			placeholder
		}
	}
}

extension AsyncImage: Equatable {
	static func == (
		lhs: AsyncImage<Content, Placeholder>,
		rhs: AsyncImage<Content, Placeholder>
	) -> Bool {
		lhs.loader.url == rhs.loader.url
	}
}
