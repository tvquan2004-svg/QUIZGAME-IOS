import Foundation

@Observable
final class AppState {
    var isLoggedIn = false
    var isLoading = false
    var userId: Int?
    var username: String?
    var token: String?

    private let keychain = KeychainService.shared
    private let apiService: ApiServiceProtocol

    init(apiService: ApiServiceProtocol) {
        self.apiService = apiService
        tryRestoreSession()
    }

    func setLoggedIn(userId: Int, username: String, token: String) {
        self.userId = userId
        self.username = username
        self.token = token
        self.isLoggedIn = true
        keychain.save(key: "jwt_token", value: token)
        (apiService as? ApiService)?.setToken(token)
    }

    func logout() {
        isLoggedIn = false
        userId = nil
        username = nil
        token = nil
        keychain.delete(key: "jwt_token")
    }

    private func tryRestoreSession() {
        guard let savedToken = keychain.read(key: "jwt_token") else { return }
        token = savedToken
        isLoggedIn = true
        (apiService as? ApiService)?.setToken(savedToken)
    }
}
