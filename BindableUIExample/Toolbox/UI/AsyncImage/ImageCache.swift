
import SwiftUI

protocol ImageCache {
	subscript(_ url: URL) -> UIImage? { get set }
}

final class TemporaryImageCache: ImageCache {
	private init() {}

	private let cache = NSCache<NSURL, UIImage>()

	static let shared = TemporaryImageCache()

	subscript(_ key: URL) -> UIImage? {
		get { cache.object(forKey: key as NSURL) }
		set {
			newValue == nil ?
				cache.removeObject(forKey: key as NSURL) :
				cache.setObject(newValue!, forKey: key as NSURL)
		}
	}
}
