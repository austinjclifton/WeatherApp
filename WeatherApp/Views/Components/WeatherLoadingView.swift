import SwiftUI

// Small loading state used inside weather forecast sections.
// Accessibility labels carry caller-provided context while the visual stays intentionally minimal.
struct WeatherLoadingView: View {
    let title: String
    let message: String

    var body: some View {
        ProgressView()
            .controlSize(.regular)
            .tint(WeatherDesign.aquaAccent)
            .frame(maxWidth: .infinity, minHeight: 72, alignment: .center)
            .accessibilityLabel(title)
            .accessibilityHint(message)
    }
}
