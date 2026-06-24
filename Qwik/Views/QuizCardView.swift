import SwiftUI

struct QuizCardView: View {
    let card: QuizCard
    let onSwipe: (SwipeDirection) -> Void
    let onAppear: () -> Void

    @State private var offset: CGSize = .zero
    @State private var isDragging = false

    private let minimumDrag: CGFloat = 50

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                categoryBadge

                Spacer()

                questionSection
                    .padding(.horizontal, 24)

                Spacer()

                optionsSection
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .background(
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color(.secondarySystemBackground),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .offset(offset)
            .rotationEffect(.degrees(Double(offset.width / 20)))
            .opacity(isDragging ? 0.8 : 1.0)
            .gesture(
                DragGesture(minimumDistance: 30)
                    .onChanged { value in
                        isDragging = true
                        offset = value.translation
                    }
                    .onEnded { value in
                        isDragging = false
                        let translation = value.translation
                        let direction: SwipeDirection

                        if abs(translation.width) > abs(translation.height) {
                            direction = translation.width < 0 ? .left : .right
                        } else {
                            direction = translation.height < 0 ? .up : .down
                        }

                        if abs(translation.width) > minimumDrag ||
                            abs(translation.height) > minimumDrag {
                            withAnimation(.spring(duration: 0.3)) {
                                offset = CGSize(
                                    width: translation.width * 3,
                                    height: translation.height * 3
                                )
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                onSwipe(direction)
                            }
                        } else {
                            withAnimation(.spring) {
                                offset = .zero
                            }
                        }
                    }
            )
            .onAppear { onAppear() }
        }
    }

    private var categoryBadge: some View {
        HStack {
            if let category = card.category {
                Text(category.uppercased())
                    .font(.caption2.bold())
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color(.tertiarySystemFill)))
            }
            Spacer()
            difficultyIndicator
        }
        .padding(.horizontal, 20)
        .padding(.top, 110)
    }

    private var difficultyIndicator: some View {
        HStack(spacing: 2) {
            ForEach(0..<10, id: \.self) { i in
                RoundedRectangle(cornerRadius: 1)
                    .fill(i < card.difficulty ? DesignSystem.Colors.primary : Color(.quaternarySystemFill))
                    .frame(width: 4, height: 12)
            }
        }
    }

    private var questionSection: some View {
        Text(card.question)
            .font(.title2.bold())
            .multilineTextAlignment(.center)
            .lineSpacing(4)
    }

    private var optionsSection: some View {
        VStack(spacing: 10) {
            ForEach(card.options, id: \.0) { letter, text in
                optionRow(letter: letter, text: text)
            }
        }
    }

    private func optionRow(letter: String, text: String) -> some View {
        HStack(spacing: 14) {
            Text(letter)
                .font(.subheadline.bold())
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(Circle().fill(DesignSystem.Colors.primary))

            Text(text)
                .font(.body)
                .lineLimit(2)

            Spacer()

            Image(systemName: "arrow.left")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .opacity(letter == "A" || letter == "B" ? 0.3 : 0)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.tertiarySystemBackground))
        )
        .overlay(alignment: .trailing) {
            if letter == "A" {
                Text("←")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .padding(.trailing, 8)
            }
            if letter == "B" {
                Text("→")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .padding(.trailing, 8)
            }
        }
    }
}
