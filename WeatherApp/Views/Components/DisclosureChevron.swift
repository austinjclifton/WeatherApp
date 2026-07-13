import SwiftUI

// Shared expansion indicator used by forecast rows and section controls.
// It owns reduced-motion-aware rotation so every disclosure affordance behaves consistently.
struct DisclosureChevron: View {
    let isExpanded: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Image(systemName: "chevron.down")
            .font(.caption.weight(.bold))
            .rotationEffect(.degrees(isExpanded ? 180 : 0))
            // Rotation mirrors row expansion while respecting frequent expand/collapse interactions.
            .animation(reduceMotion ? .easeOut(duration: 0.08) : WeatherDesign.expansion, value: isExpanded)
            .accessibilityHidden(true)
    }
}
