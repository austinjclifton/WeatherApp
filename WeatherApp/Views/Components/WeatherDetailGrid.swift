import SwiftUI

// Vertical list renderer for WeatherDetail rows used by expanded cards and sheets.
// Keeping row layout separate lets the detail factories focus on data ordering and filtering.
struct WeatherDetailGrid: View {
    let details: [WeatherDetail]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(details) { detail in
                WeatherDetailRow(detail: detail)

                if detail.id != details.last?.id {
                    // Indent separators after the icon column so stacked detail rows line up visually.
                    InlineWeatherDivider()
                        .padding(.leading, 28)
                }
            }
        }
    }
}

private struct WeatherDetailRow: View {
    let detail: WeatherDetail

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Image(systemName: detail.symbolName)
                .font(.caption.weight(.semibold))
                .foregroundStyle(detail.tint)
                .frame(width: 18)
                .accessibilityHidden(true)

            Text(detail.title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.78)

            Spacer(minLength: 10)

            VStack(alignment: .trailing, spacing: 1) {
                Text(detail.value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .monospacedDigit()
                    .multilineTextAlignment(.trailing)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)

                if let subtitle = detail.subtitle {
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .multilineTextAlignment(.trailing)
                        .minimumScaleFactor(0.78)
                }
            }
        }
        .frame(minHeight: 32)
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}
