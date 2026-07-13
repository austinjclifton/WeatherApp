import SwiftUI

// Forecast-scoped error surface for inline recovery and status messages.
// It uses the shared surface treatment so warnings do not break the weather screen rhythm.
struct WeatherErrorBanner: View {
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
                .accessibilityHidden(true)

            Text(message)
                .font(.footnote)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)
        }
        .forecastSurface(padding: 12)
    }
}
