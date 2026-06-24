import SwiftUI

struct AnswerResultView: View {
    let result: AnswerResponse
    let onDismiss: () -> Void

    @State private var showContent = false
    @State private var dragOffset: CGFloat = 0

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            resultIcon
                .scaleEffect(showContent ? 1 : 0.5)
                .opacity(showContent ? 1 : 0)

            VStack(spacing: 8) {
                Text(result.isCorrect ? "Correct!" : "Wrong!")
                    .font(.title.bold())
                    .foregroundStyle(result.isCorrect ? DesignSystem.Colors.success : DesignSystem.Colors.error)

                if !result.isCorrect {
                    Text("Answer: \(result.correctAns)")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                if let explanation = result.explanation {
                    Text(explanation)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                Text("+\(result.knowledgeEarned) knowledge")
                    .font(.headline.bold())
                    .foregroundStyle(DesignSystem.Colors.primary)
                    .padding(.top, 4)
                    .opacity(showContent ? 1 : 0)
            }
            .opacity(showContent ? 1 : 0)

            crowdSection
                .opacity(showContent ? 1 : 0)

            Button("Continue", action: onDismiss)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.horizontal, 40)
                .opacity(showContent ? 1 : 0)

            Spacer()
        }
        .padding()
        .background(.regularMaterial)
        .offset(y: dragOffset)
        .opacity(1 - abs(dragOffset) / 300)
        .gesture(
            DragGesture()
                .onChanged { value in
                    dragOffset = value.translation.height
                }
                .onEnded { value in
                    if abs(value.translation.height) > 100 {
                        withAnimation(.spring) { onDismiss() }
                    } else {
                        withAnimation(.spring) { dragOffset = 0 }
                    }
                }
        )
        .onAppear {
            withAnimation(.spring(duration: 0.5, bounce: 0.4)) {
                showContent = true
            }
        }
    }

    private var resultIcon: some View {
        Image(systemName: result.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
            .font(.system(size: 72))
            .foregroundStyle(result.isCorrect ? DesignSystem.Colors.success : DesignSystem.Colors.error)
    }

    private var crowdSection: some View {
        VStack(spacing: 12) {
            Text("Crowd Distribution")
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)

            VStack(spacing: 6) {
                ForEach(result.crowdDistribution, id: \.0) { letter, pct in
                    CrowdBarView(
                        label: letter,
                        percentage: pct,
                        isCorrect: letter == result.correctAns
                    )
                }
            }

            Text("\(result.totalAnswers) total answers")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: DesignSystem.Radius.lg)
                .fill(Color(.tertiarySystemBackground))
        )
        .padding(.horizontal, 24)
    }
}
