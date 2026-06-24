import SwiftUI

struct FeedView: View {
    @State private var viewModel: QuizFeedViewModel
    @State private var answerResult: AnswerResponse?
    @State private var showResult = false
    @State private var startTime: Date?
    @State private var showFilter = false

    init(viewModel: QuizFeedViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ZStack {
            if viewModel.cards.isEmpty && viewModel.isLoading {
                ProgressView()
                    .controlSize(.large)
            } else if viewModel.cards.isEmpty && !viewModel.isLoading {
                emptyState
            } else {
                feedContent
            }

            headerOverlay
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DesignSystem.Colors.background.ignoresSafeArea())
        .ignoresSafeArea()
        .task {
            await viewModel.loadInitialFeed()
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK") { viewModel.showError = false }
        } message: {
            Text(viewModel.error ?? "Unknown error")
        }
        .overlay {
            if showFilter {
                filterSheet
            }
            if showResult, let result = answerResult {
                AnswerResultView(
                    result: result,
                    onDismiss: { showResult = false }
                )
                .transition(.opacity.combined(with: .scale(scale: 0.9)))
            }
        }
    }

    private var feedContent: some View {
        GeometryReader { geometry in
            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(Array(viewModel.cards.enumerated()), id: \.element.id) { index, card in
                        QuizCardView(
                            card: card,
                            onSwipe: { direction in
                                handleSwipe(cardId: card.id, direction: direction)
                            },
                            onAppear: {
                                startTime = Date()
                                Task { await viewModel.loadMoreIfNeeded(currentCardIndex: index) }
                            }
                        )
                        .frame(height: geometry.size.height)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
        }
    }

    private var headerOverlay: some View {
        VStack {
            HStack {
                Text("Qwik")
                    .font(.headline.bold())

                Spacer()

                Button {
                    withAnimation { showFilter.toggle() }
                } label: {
                    Image(systemName: viewModel.selectedCategory != nil ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                        .font(.title3)
                }
            }
            .padding(.horizontal)
            .padding(.top, safeAreaTop + 8)
            .padding(.bottom, 12)
            .background(.ultraThinMaterial)

            Spacer()
        }
    }

    private var emptyState: some View {
        ContentUnavailableView(
            "No Questions",
            systemImage: "tray.fill",
            description: Text("Check back later for new questions.")
        )
    }

    private var filterSheet: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 16) {
                HStack {
                    Text("Filter")
                        .font(.headline.bold())
                    Spacer()
                    Button("Done") {
                        withAnimation { showFilter = false }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Category")
                        .font(.subheadline.bold())
                        .foregroundStyle(.secondary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            FilterChip(
                                label: "All",
                                isSelected: viewModel.selectedCategory == nil,
                                action: { viewModel.selectedCategory = nil }
                            )
                            ForEach(QuizFeedViewModel.categories, id: \.self) { cat in
                                FilterChip(
                                    label: cat.capitalized,
                                    isSelected: viewModel.selectedCategory == cat,
                                    action: { viewModel.selectedCategory = cat }
                                )
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Difficulty")
                        .font(.subheadline.bold())
                        .foregroundStyle(.secondary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            FilterChip(
                                label: "All",
                                isSelected: viewModel.selectedDifficulty == nil,
                                action: { viewModel.selectedDifficulty = nil }
                            )
                            ForEach(1...10, id: \.self) { d in
                                FilterChip(
                                    label: "\(d)",
                                    isSelected: viewModel.selectedDifficulty == d,
                                    action: { viewModel.selectedDifficulty = d }
                                )
                            }
                        }
                    }
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.regularMaterial)
            )
            .padding(.horizontal)
            .padding(.bottom, 20)
        }
        .ignoresSafeArea()
        .background {
            Color.black.opacity(0.3)
                .onTapGesture {
                    withAnimation { showFilter = false }
                }
        }
        .transition(.opacity)
    }

    private func handleSwipe(cardId: Int, direction: SwipeDirection) {
        let answer = direction.answer
        let timeTaken = startTime.map { Int(Date().timeIntervalSince($0) * 1000) } ?? 0
        UISelectionFeedbackGenerator().selectionChanged()

        Task {
            let result = await viewModel.submitAnswer(
                cardId: cardId,
                selectedAns: answer,
                timeTakenMs: timeTaken
            )
            if let result = result {
                withAnimation(.spring(duration: 0.4)) {
                    answerResult = result
                    showResult = true
                }
                let haptic = UIImpactFeedbackGenerator(style: result.isCorrect ? .light : .heavy)
                haptic.impactOccurred()
            }
        }
    }

    private var safeAreaTop: CGFloat {
        (UIApplication.shared.connectedScenes.first as? UIWindowScene)?
            .windows.first?.safeAreaInsets.top ?? 0
    }
}

struct FilterChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.subheadline.bold())
                .foregroundStyle(isSelected ? .white : DesignSystem.Colors.primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? DesignSystem.Colors.primary : DesignSystem.Colors.primary.opacity(0.1))
                )
        }
    }
}

enum SwipeDirection {
    case left, right, up, down

    var answer: String {
        switch self {
        case .left: return "A"
        case .right: return "B"
        case .up: return "C"
        case .down: return "D"
        }
    }
}
