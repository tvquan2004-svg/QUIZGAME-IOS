import SwiftUI

struct CrowdBarView: View {
    let label: String
    let percentage: Double
    let isCorrect: Bool

    var body: some View {
        HStack(spacing: 10) {
            Text(label)
                .font(.caption.bold())
                .foregroundStyle(isCorrect ? .white : .primary)
                .frame(width: 22, height: 22)
                .background(Circle().fill(isCorrect ? Color.green : Color(.tertiarySystemFill)))

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(.quaternarySystemFill))
                        .frame(height: 20)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(isCorrect ? Color.green : DesignSystem.Colors.primary)
                        .frame(width: geometry.size.width * CGFloat(percentage / 100), height: 20)
                        .animation(.spring(duration: 0.6), value: percentage)
                }
            }
            .frame(height: 20)

            Text("\(Int(percentage))%")
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 40, alignment: .trailing)
        }
    }
}
