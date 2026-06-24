import Foundation

struct LoginRequest: Codable {
    let identityToken: String
    let username: String?
    let avatarUrl: String?
}
