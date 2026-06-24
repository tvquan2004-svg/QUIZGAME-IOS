import Foundation

@Observable
final class QuizFeedViewModel {
    var cards: [QuizCard] = []
    var isLoading = false
    var error: String?
    var showError = false
    var currentIndex = 0
    var selectedCategory: String? {
        didSet { reloadFeed() }
    }
    var selectedDifficulty: Int? {
        didSet { reloadFeed() }
    }

    private let apiService: ApiServiceProtocol
    private var currentPage = 0
    private var hasMore = true

    static let categories = ["general", "science", "history", "tech", "pop"]

    init(apiService: ApiServiceProtocol) {
        self.apiService = apiService
    }

    func loadInitialFeed() async {
        currentPage = 0
        hasMore = true
        cards = []
        await fetchPage()
    }

    private func reloadFeed() {
        Task {
            currentPage = 0
            hasMore = true
            cards = []
            await fetchPage()
        }
    }

    func loadMoreIfNeeded(currentCardIndex: Int) async {
        guard currentCardIndex >= cards.count - 5, hasMore, !isLoading else { return }
        currentPage += 1
        await fetchPage()
    }

    func submitAnswer(cardId: Int, selectedAns: String, timeTakenMs: Int) async -> AnswerResponse? {
        do {
            return try await apiService.answer(cardId: cardId, selectedAns: selectedAns, timeTakenMs: timeTakenMs)
        } catch {
            self.error = error.localizedDescription
            self.showError = true
            return nil
        }
    }

    private func fetchPage() async {
        isLoading = true
        do {
            let response = try await apiService.fetchFeed(
                page: currentPage,
                size: 20,
                category: selectedCategory,
                difficulty: selectedDifficulty
            )
            hasMore = currentPage < response.totalPages - 1
            cards.append(contentsOf: response.content)
        } catch {
            self.error = error.localizedDescription
            self.showError = true
            hasMore = false
        }
        isLoading = false
    }
}
