import Foundation

struct RegisterRequest: Codable {
    let email: String
    let password: String
    let username: String
}

struct EmailLoginRequest: Codable {
    let email: String
    let password: String
}
