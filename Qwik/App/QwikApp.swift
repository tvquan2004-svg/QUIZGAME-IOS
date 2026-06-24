import SwiftUI

@main
struct QwikApp: App {
    @State private var appState: AppState

    init() {
        let apiService = ApiService()
        let appState = AppState(apiService: apiService)
        _appState = State(initialValue: appState)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appState)
        }
    }
}
