import Foundation

public protocol HTTPRequest: Sendable {
    associatedtype Response: Decodable
    var method: String { get }
    var path: String { get }
    var query: [URLQueryItem] { get }
    var headers: [String: String] { get }
    var body: Data? { get }
}

public extension HTTPRequest {
    var query: [URLQueryItem] { [] }
    var headers: [String: String] { [:] }
    var body: Data? { nil }
}

public protocol HTTPClientProtocol: Sendable {
    func send<R: HTTPRequest>(_ request: R) async throws -> R.Response
}

public actor HTTPClient: HTTPClientProtocol {
    public enum Error: Swift.Error { case invalidURL; case badStatus(Int, Data); case decoding(Swift.Error) }
    private let baseURL: URL
    private let urlSession: URLSession
    private let decoder: JSONDecoder
    public init(baseURL: URL, session: URLSession = .shared, decoder: JSONDecoder = JSONDecoder()) {
        self.baseURL = baseURL
        self.urlSession = session
        self.decoder = decoder
    }
    public func send<R: HTTPRequest>(_ request: R) async throws -> R.Response {
        var components = URLComponents(url: baseURL.appendingPathComponent(request.path), resolvingAgainstBaseURL: false)
        if !request.query.isEmpty { components?.queryItems = request.query }
        guard let url = components?.url else { throw Error.invalidURL }
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = request.method
        urlRequest.httpBody = request.body
        request.headers.forEach { urlRequest.addValue($1, forHTTPHeaderField: $0) }
        let (data, response) = try await urlSession.data(for: urlRequest)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            let code = (response as? HTTPURLResponse)?.statusCode ?? -1
            throw Error.badStatus(code, data)
        }
        do { return try decoder.decode(R.Response.self, from: data) } catch { throw Error.decoding(error) }
    }
}
