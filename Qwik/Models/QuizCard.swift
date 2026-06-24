import Foundation

struct QuizCard: Identifiable, Codable {
    let id: Int
    let question: String
    let optionA: String
    let optionB: String
    let optionC: String?
    let optionD: String?
    let difficulty: Int
    let category: String?
    let language: String
    let createdAt: String?

    var options: [(String, String)] {
        [
            ("A", optionA),
            ("B", optionB),
            ("C", optionC ?? ""),
            ("D", optionD ?? ""),
        ].filter { !$0.1.isEmpty }
    }
}
