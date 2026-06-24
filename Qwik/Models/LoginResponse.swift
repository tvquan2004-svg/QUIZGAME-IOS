import Foundation

struct LoginResponse: Decodable {
    let token: String
    let userId: Int
    let username: String
    let avatarUrl: String?
    let mindProfile: String?
    let isNewUser: Bool

    enum CodingKeys: String, CodingKey {
        case token, userId, username, avatarUrl, mindProfile
        case isNewUser
        case newUser
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        token = try container.decode(String.self, forKey: .token)
        userId = try container.decode(Int.self, forKey: .userId)
        username = try container.decode(String.self, forKey: .username)
        avatarUrl = try container.decodeIfPresent(String.self, forKey: .avatarUrl)
        mindProfile = try container.decodeIfPresent(String.self, forKey: .mindProfile)
        if let value = try? container.decodeIfPresent(Bool.self, forKey: .isNewUser) {
            isNewUser = value
        } else {
            isNewUser = try container.decode(Bool.self, forKey: .newUser)
        }
    }
}
