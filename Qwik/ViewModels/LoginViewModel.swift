import Foundation
import AuthenticationServices

@Observable
final class LoginViewModel: NSObject {
    var isLoading = false
    var error: String?
    var showError = false
    var email = ""
    var password = ""
    var username = ""
    var isRegistering = false

    private let apiService: ApiServiceProtocol
    private let appState: AppState

    init(apiService: ApiServiceProtocol, appState: AppState) {
        self.apiService = apiService
        self.appState = appState
    }

    func submitEmailForm() async {
        guard !email.isEmpty, !password.isEmpty else {
            error = "Please fill in all fields"
            showError = true
            return
        }

        if isRegistering && username.isEmpty {
            error = "Please enter a username"
            showError = true
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let response: LoginResponse
            if isRegistering {
                response = try await apiService.register(email: email, password: password, username: username)
            } else {
                response = try await apiService.loginEmail(email: email, password: password)
            }
            appState.setLoggedIn(userId: response.userId, username: response.username, token: response.token)
        } catch {
            self.error = error.localizedDescription
            self.showError = true
        }
    }

    func handleAppleSignIn(result: Result<ASAuthorization, Error>) {
        isLoading = true

        Task {
            defer { isLoading = false }

            do {
                let authorization = try result.get()
                guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
                    throw AuthError.noCredential
                }
                guard let tokenData = credential.identityToken else {
                    throw AuthError.noIdentityToken
                }
                guard let identityToken = String(data: tokenData, encoding: .utf8) else {
                    throw AuthError.invalidToken
                }

                let response = try await apiService.login(identityToken: identityToken, username: nil)
                appState.setLoggedIn(userId: response.userId, username: response.username, token: response.token)
            } catch {
                self.error = error.localizedDescription
                self.showError = true
            }
        }
    }
}

enum AuthError: LocalizedError {
    case noCredential
    case noIdentityToken
    case invalidToken

    var errorDescription: String? {
        switch self {
        case .noCredential: return "No credential returned from Apple"
        case .noIdentityToken: return "No identity token from Apple"
        case .invalidToken: return "Invalid identity token data"
        }
    }
}
