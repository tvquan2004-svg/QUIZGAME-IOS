import Foundation

struct ScoreResponse: Codable {
    let userId: Int
    let knowledge: Int
    let mirror: Int
    let level: Int
    let streak: Int
    let lastPlay: String?
}
