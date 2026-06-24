import SwiftUI

enum DesignSystem {
    enum Colors {
        static let primary = Color("brand-primary")
        static let background = Color("background-primary")
        static let surface = Color("surface-primary")
        static let textPrimary = Color("text-primary")
        static let textSecondary = Color("text-secondary")
        static let success = Color("feedback-success")
        static let error = Color("feedback-error")
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }

    enum Radius {
        static let sm: CGFloat = 6
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
        static let full: CGFloat = 9999
    }

    struct ShadowStyle {
        let color: Color
        let radius: CGFloat
        let x: CGFloat
        let y: CGFloat
    }

    enum Shadows {
        static let card = ShadowStyle(color: .black.opacity(0.08), radius: 8, x: 0, y: 2)
        static let elevated = ShadowStyle(color: .black.opacity(0.12), radius: 16, x: 0, y: 4)
    }

    enum TextStyle {
        static let largeTitle = Font.largeTitle.bold()
        static let title = Font.title2.bold()
        static let body = Font.body
        static let caption = Font.caption
    }
}
