import Foundation

struct AnswerRequest: Codable {
    let cardId: Int
    let selectedAns: String
    let timeTakenMs: Int

    enum CodingKeys: String, CodingKey {
        case cardId = "card_id"
        case selectedAns = "selected_ans"
        case timeTakenMs = "time_taken_ms"
    }
}
