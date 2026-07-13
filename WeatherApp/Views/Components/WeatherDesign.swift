import SwiftUI

// Local design language for the weather experience.
// Centralizing these values keeps spacing, surfaces, accents, and motion consistent across forecast views.
enum WeatherDesign {
    static let pagePadding: CGFloat = 16
    static let sectionSpacing: CGFloat = 18
    static let contentSpacing: CGFloat = 12
    static let surfacePadding: CGFloat = 16
    static let surfaceCornerRadius: CGFloat = 8
    static let controlCornerRadius: CGFloat = 8
    static let navyTop = Color(red: 0.03, green: 0.07, blue: 0.13)
    static let navyBase = Color(red: 0.01, green: 0.03, blue: 0.08)
    static let surfaceFill = Color.white.opacity(0.075)
    static let elevatedSurfaceFill = Color.white.opacity(0.11)
    static let subtleSeparator = Color.white.opacity(0.11)
    static let secondaryText = Color.white.opacity(0.68)
    static let aquaAccent = Color(red: 0.31, green: 0.83, blue: 0.93)
    static let rainAccent = Color(red: 0.32, green: 0.62, blue: 1.0)
    static let windAccent = Color(red: 0.35, green: 0.9, blue: 0.76)
    static let heatAccent = Color(red: 1.0, green: 0.68, blue: 0.28)
    static let spring = Animation.spring(response: 0.34, dampingFraction: 0.86)
    static let expansion = Animation.easeInOut(duration: 0.22)
}
