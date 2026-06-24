import Foundation

struct AnswerResponse: Codable {
    let isCorrect: Bool
    let correctAns: String
    let explanation: String?
    let knowledgeEarned: Int
    let crowdPctA: Double
    let crowdPctB: Double
    let crowdPctC: Double
    let crowdPctD: Double
    let totalAnswers: Int

    enum CodingKeys: String, CodingKey {
        case isCorrect = "correct"
        case correctAns, explanation, knowledgeEarned
        case crowdPctA, crowdPctB, crowdPctC, crowdPctD, totalAnswers
    }

    var crowdDistribution: [(String, Double)] {
        [
            ("A", crowdPctA),
            ("B", crowdPctB),
            ("C", crowdPctC),
            ("D", crowdPctD),
        ]
    }
}
