import SwiftUI

struct ProfileView: View {
    @State private var viewModel: ProfileViewModel

    init(viewModel: ProfileViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection

                    if viewModel.isLoading {
                        ProgressView()
                            .controlSize(.large)
                            .padding(.top, 40)
                    } else if let score = viewModel.score {
                        statsGrid(score: score)
                        levelCard(score: score)
                    }

                    Spacer()

                    logoutButton
                }
                .padding()
            }
            .background(DesignSystem.Colors.background.ignoresSafeArea())
            .navigationTitle("Profile")
            .task { await viewModel.loadScore() }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK") { viewModel.showError = false }
            } message: {
                Text(viewModel.error ?? "Unknown error")
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(DesignSystem.Colors.primary)

            Text(viewModel.username)
                .font(.title.bold())
        }
        .padding(.top, 20)
    }

    private func statsGrid(score: ScoreResponse) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
            StatCard(
                icon: "brain.head.profile",
                label: "Knowledge",
                value: "\(score.knowledge)",
                color: DesignSystem.Colors.primary
            )
            StatCard(
                icon: "chart.bar.fill",
                label: "Mirror",
                value: "\(score.mirror)",
                color: .purple
            )
            StatCard(
                icon: "flame.fill",
                label: "Streak",
                value: "\(score.streak) days",
                color: .orange
            )
            StatCard(
                icon: "clock.fill",
                label: "Last Play",
                value: formattedDate(score.lastPlay),
                color: .blue
            )
        }
    }

    private func levelCard(score: ScoreResponse) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text("Level \(score.level)")
                    .font(.title2.bold())
                Spacer()
                Text("\(score.knowledge % 100)/100 XP")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(.quaternarySystemFill))
                        .frame(height: 16)

                    RoundedRectangle(cornerRadius: 8)
                        .fill(DesignSystem.Colors.primary)
                        .frame(width: geometry.size.width * CGFloat(score.knowledge % 100) / 100, height: 16)
                        .animation(.spring(duration: 0.6), value: score.knowledge)
                }
            }
            .frame(height: 16)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: DesignSystem.Radius.lg)
                .fill(DesignSystem.Colors.surface)
                .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
        )
    }

    private var logoutButton: some View {
        Button(role: .destructive) {
            withAnimation { viewModel.logout() }
        } label: {
            Text("Log Out")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color(.tertiarySystemBackground))
                .clipShape(.rect(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .padding(.bottom, 20)
    }

    private func formattedDate(_ dateString: String?) -> String {
        guard let dateString = dateString else { return "Never" }
        return String(dateString.prefix(10))
    }
}

private struct StatCard: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)

            Text(value)
                .font(.title3.bold())

            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: DesignSystem.Radius.lg)
                .fill(DesignSystem.Colors.surface)
                .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
        )
    }
}
