import Foundation

@Observable
final class ProfileViewModel {
    var score: ScoreResponse?
    var isLoading = false
    var error: String?
    var showError = false
    var username: String

    private let apiService: ApiServiceProtocol
    private let appState: AppState

    init(apiService: ApiServiceProtocol, appState: AppState) {
        self.apiService = apiService
        self.appState = appState
        self.username = appState.username ?? "Player"
    }

    func loadScore() async {
        isLoading = true
        do {
            score = try await apiService.fetchMyScore()
        } catch {
            self.error = error.localizedDescription
            self.showError = true
        }
        isLoading = false
    }

    func logout() {
        appState.logout()
    }
}
