import SwiftUI

struct SwipeGestureView<Content: View>: View {
    let onSwipe: (SwipeDirection) -> Void
    @ViewBuilder let content: Content

    @State private var offset: CGSize = .zero
    @State private var isDragging = false

    private let minimumDrag: CGFloat = 50

    var body: some View {
        content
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
    }
}
