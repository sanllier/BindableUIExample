
#if DEBUG
import Foundation
import Combine

final class NetworkLogger: ObservableObject {
	static let shared: NetworkLogger = .init()

	@Published
	private(set) var logs: [String] = []

	private let queue = DispatchQueue(label: "NetworkLogger.\(UUID().uuidString)")

	private init() {}

	func log(request: URLRequest) {
		queue.async {
			let urlString = request.url?.absoluteString ?? ""
			let method = request.httpMethod ?? ""

			var requestLog = "\(method) \(urlString)\n"
			requestLog += "\nHEADERS:\n"
			for (key, value) in request.allHTTPHeaderFields ?? [:] {
				requestLog += "\(key): \(value)\n"
			}

			requestLog += "\nBODY:\n"
			if let body = request.httpBody {
				let bodyString = String(data: body, encoding: .utf8) ?? "Can't render body; not utf8 encoded";
				requestLog += "\(bodyString)\n"
			}

			self.logs.insert(requestLog, at: 0)
		}
	}

	func log(body: Data, response: HTTPURLResponse) {
		queue.async {
			let urlString = response.url?.absoluteString ?? ""

			var responseLog = "HTTP \(response.statusCode) \(urlString)\n"
			responseLog += "\nHEADERS:\n"
			for (key, value) in response.allHeaderFields {
				responseLog += "\(key): \(value)\n"
			}
			responseLog += "\nBODY:\n"

			self.logs.insert(responseLog, at: 0)
		}
	}

	func clearLogs() {
		queue.async {
			self.logs = []
		}
	}
}
#endif
