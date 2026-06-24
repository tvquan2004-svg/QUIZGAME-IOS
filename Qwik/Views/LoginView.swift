import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @State private var viewModel: LoginViewModel

    init(viewModel: LoginViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            VStack(spacing: 12) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 64))
                    .foregroundStyle(DesignSystem.Colors.primary)

                Text("Qwik")
                    .font(.largeTitle.bold())

                Text("Quiz, predict, connect.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(spacing: 16) {
                TextField("Email", text: $viewModel.email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(.rect(cornerRadius: 12))

                SecureField("Password", text: $viewModel.password)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(.rect(cornerRadius: 12))

                if viewModel.isRegistering {
                    TextField("Username", text: $viewModel.username)
                        .textContentType(.username)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .clipShape(.rect(cornerRadius: 12))
                }
            }
            .padding(.horizontal, 24)

            if viewModel.isLoading {
                ProgressView()
                    .controlSize(.large)
            } else {
                Button(action: {
                    Task { await viewModel.submitEmailForm() }
                }) {
                    Text(viewModel.isRegistering ? "Create Account" : "Log In")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(DesignSystem.Colors.primary)
                        .clipShape(.rect(cornerRadius: 12))
                }
                .padding(.horizontal, 24)

                Button(action: {
                    withAnimation { viewModel.isRegistering.toggle() }
                }) {
                    Text(viewModel.isRegistering
                         ? "Already have an account? Log in"
                         : "Don't have an account? Create one")
                        .font(.subheadline)
                        .foregroundStyle(DesignSystem.Colors.primary)
                }
            }

            HStack(spacing: 24) {
                Rectangle().frame(height: 1).foregroundStyle(.tertiary)
                Text("or").font(.caption).foregroundStyle(.tertiary)
                Rectangle().frame(height: 1).foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 24)

            if !viewModel.isLoading {
                SignInWithAppleButton { request in
                    request.requestedScopes = [.fullName, .email]
                } onCompletion: { result in
                    viewModel.handleAppleSignIn(result: result)
                }
                .frame(height: 50)
                .clipShape(.rect(cornerRadius: 12))
                .padding(.horizontal, 24)
            }

            Spacer()
        }
        .padding()
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK") { viewModel.showError = false }
        } message: {
            Text(viewModel.error ?? "Unknown error")
        }
    }
}
