import Foundation

final class ApiService: ApiServiceProtocol {
    private let baseURL: String
    private var token: String?

    init(baseURL: String = "http://localhost:8080") {
        self.baseURL = baseURL
    }

    func setToken(_ token: String) {
        self.token = token
    }

    func login(identityToken: String, username: String? = nil) async throws -> LoginResponse {
        let body = LoginRequest(identityToken: identityToken, username: username, avatarUrl: nil)
        return try await request("/api/auth/apple", method: "POST", body: body)
    }

    func register(email: String, password: String, username: String) async throws -> LoginResponse {
        let body = RegisterRequest(email: email, password: password, username: username)
        return try await request("/api/auth/register", method: "POST", body: body)
    }

    func loginEmail(email: String, password: String) async throws -> LoginResponse {
        let body = EmailLoginRequest(email: email, password: password)
        return try await request("/api/auth/login", method: "POST", body: body)
    }

    func fetchFeed(page: Int, size: Int = 20, category: String? = nil, difficulty: Int? = nil) async throws -> FeedResponse {
        var query = "page=\(page)&size=\(size)"
        if let category = category {
            query += "&category=\(category)"
        }
        if let difficulty = difficulty {
            query += "&difficulty=\(difficulty)"
        }
        return try await request("/api/quiz/feed?\(query)", method: "GET")
    }

    func answer(cardId: Int, selectedAns: String, timeTakenMs: Int) async throws -> AnswerResponse {
        let body = AnswerRequest(cardId: cardId, selectedAns: selectedAns, timeTakenMs: timeTakenMs)
        return try await request("/api/quiz/answer", method: "POST", body: body)
    }

    func fetchMyScore() async throws -> ScoreResponse {
        return try await request("/api/score/me", method: "GET")
    }

    private func request<T: Decodable>(
        _ path: String,
        method: String,
        body: (any Encodable)? = nil
    ) async throws -> T {
        guard let url = URL(string: "\(baseURL)\(path)") else {
            throw ApiError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body = body {
            request.httpBody = try JSONEncoder().encode(AnyEncodable(body))
        }

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ApiError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            if let errorBody = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                throw ApiError.serverError(message: errorBody.message, details: errorBody.details)
            }
            throw ApiError.httpError(statusCode: httpResponse.statusCode)
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch let error as DecodingError {
            throw ApiError.decodingFailed(description: String(describing: error))
        }
    }
}

enum ApiError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingFailed(description: String)
    case serverError(message: String?, details: [String: String]?)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .invalidResponse: return "Invalid response from server"
        case .httpError(let code): return "HTTP error: \(code)"
        case .decodingFailed(let desc): return "Failed to parse response: \(desc)"
        case .serverError(let message, let details):
            if let details = details, !details.isEmpty {
                return details.values.joined(separator: "\n")
            }
            return message ?? "Server error"
        }
    }
}

private struct AnyEncodable: Encodable {
    private let value: any Encodable

    init(_ value: any Encodable) {
        self.value = value
    }

    func encode(to encoder: Encoder) throws {
        try value.encode(to: encoder)
    }
}

private struct ErrorResponse: Decodable {
    let code: String?
    let message: String?
    let details: [String: String]?
}
