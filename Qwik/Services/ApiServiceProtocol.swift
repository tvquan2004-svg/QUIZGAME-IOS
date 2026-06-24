import Foundation

protocol ApiServiceProtocol {
    func login(identityToken: String, username: String?) async throws -> LoginResponse
    func register(email: String, password: String, username: String) async throws -> LoginResponse
    func loginEmail(email: String, password: String) async throws -> LoginResponse
    func fetchFeed(page: Int, size: Int, category: String?, difficulty: Int?) async throws -> FeedResponse
    func answer(cardId: Int, selectedAns: String, timeTakenMs: Int) async throws -> AnswerResponse
    func fetchMyScore() async throws -> ScoreResponse
}

struct FeedResponse: Codable {
    let content: [QuizCard]
    let totalElements: Int
    let totalPages: Int
    let number: Int

    enum CodingKeys: String, CodingKey {
        case content, totalElements, totalPages, number
    }
}
