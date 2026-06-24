import SwiftUI

struct ContentView: View {
    @Environment(AppState.self) private var appState
    @State private var selectedTab = 0

    var body: some View {
        if appState.isLoggedIn {
            mainTabView
        } else {
            loginView
        }
    }

    private var loginView: some View {
        let apiService = ApiService()
        let viewModel = LoginViewModel(apiService: apiService, appState: appState)
        return LoginView(viewModel: viewModel)
    }

    private var mainTabView: some View {
        let apiService = ApiService()
        apiService.setToken(appState.token ?? "")

        return TabView(selection: $selectedTab) {
            FeedView(viewModel: QuizFeedViewModel(apiService: apiService))
                .tabItem {
                    Label("Feed", systemImage: "rectangle.stack.fill")
                }
                .tag(0)
                .ignoresSafeArea()

            ProfileView(viewModel: ProfileViewModel(apiService: apiService, appState: appState))
                .tabItem {
                    Label("Profile", systemImage: "person.circle.fill")
                }
                .tag(1)
        }
        .tint(DesignSystem.Colors.primary)
    }
}
