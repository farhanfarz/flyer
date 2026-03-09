import Foundation

// MARK: - HTTP Method
public enum HTTPMethod: String, Sendable {
    case GET, POST, PUT, PATCH, DELETE
}

// MARK: - Endpoint
public protocol Endpoint {
    var path: String { get }
    var method: HTTPMethod { get }
    var queryItems: [URLQueryItem]? { get }
    var headers: [String: String]? { get }
    var body: Encodable? { get }
}

public extension Endpoint {
    var method: HTTPMethod { .GET }
    var queryItems: [URLQueryItem]? { nil }
    var headers: [String: String]? { nil }
    var body: Encodable? { nil }
}

// Example endpoints for this app
public enum AppEndpoint: Endpoint, Sendable {
    case brands
    case login(email: String, password: String)
    case staticText

    public var path: String {
        switch self {
        case .brands:
            return "brands"
        case .login:
            return "auth/login"
        case .staticText:
            return "static-text"
        }
    }

    public var method: HTTPMethod {
        switch self {
        case .brands:
            return .GET
        case .login:
            return .POST
        case .staticText:
            return .GET
        }
    }

    public var queryItems: [URLQueryItem]? { nil }

    public var headers: [String: String]? {
        switch self {
        case .brands:
            return ["Accept": "application/json"]
        case .login:
            return ["Content-Type": "application/json", "Accept": "application/json"]
        case .staticText:
            return ["Accept": "application/json"]
        }
    }

    public var body: Encodable? {
        switch self {
        case .brands:
            return nil
        case let .login(email, password):
            struct Payload: Encodable { let email: String; let password: String }
            return Payload(email: email, password: password)
        case .staticText:
            return nil
        }
    }
}

// MARK: - NetworkClient Protocol
public protocol NetworkClient {
    var baseURL: URL { get }
    var session: URLSession { get }
    func request<T: Decodable, E: Endpoint>(_ endpoint: E) async throws -> T
}

// MARK: - URLSessionNetworkClient
public final class URLSessionNetworkClient: NetworkClient, @unchecked Sendable {
    public let baseURL: URL
    public let session: URLSession

    public init(baseURL: URL, session: URLSession) {
        self.baseURL = baseURL
        self.session = session
    }

    public func request<T: Decodable, E: Endpoint>(_ endpoint: E) async throws -> T {
        var components = URLComponents(url: baseURL.appendingPathComponent(endpoint.path), resolvingAgainstBaseURL: false)!
        components.queryItems = endpoint.queryItems
        guard let url = components.url else { throw URLError(.badURL) }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        endpoint.headers?.forEach { request.addValue($0.value, forHTTPHeaderField: $0.key) }

        if let encodableBody = endpoint.body {
            let encoder = JSONEncoder()
            request.httpBody = try encoder.encode(AnyEncodable(encodableBody))
        }

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(T.self, from: data)
    }
}

// Helper to encode an existential Encodable
private struct AnyEncodable: Encodable {
    private let _encode: (Encoder) throws -> Void
    init<T: Encodable>(_ wrapped: T) { _encode = wrapped.encode }
    func encode(to encoder: Encoder) throws { try _encode(encoder) }
}
