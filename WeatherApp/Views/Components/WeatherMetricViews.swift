import SwiftUI

// Compact renderers for WeatherMetric summaries in the current-weather dashboard.
// Lists support primary metrics, while tiles handle optional expanded metrics.
struct CompactMetricList: View {
    let metrics: [WeatherMetric]
    let showsIcons: Bool

    var body: some View {
        VStack(spacing: 0) {
            ForEach(metrics) { metric in
                CompactMetricRow(metric: metric, showsIcon: showsIcons)

                if metric.id != metrics.last?.id {
                    InlineWeatherDivider()
                        .padding(.leading, showsIcons ? 28 : 0)
                }
            }
        }
    }
}

struct CompactMetricRow: View {
    let metric: WeatherMetric
    let showsIcon: Bool

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            if showsIcon {
                Image(systemName: metric.symbolName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(metric.tint)
                    .frame(width: 18)
                    .accessibilityHidden(true)
            }

            Text(metric.title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.78)

            Spacer(minLength: 10)

            VStack(alignment: .trailing, spacing: 1) {
                Text(metric.value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.trailing)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.76)

                if let subtitle = metric.subtitle {
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.trailing)
                        .lineLimit(2)
                        .minimumScaleFactor(0.78)
                }
            }
        }
        .frame(minHeight: 32)
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

struct CompactMetricGrid: View {
    let metrics: [WeatherMetric]

    // Flexible columns keep secondary metrics dense without relying on phone-specific widths.
    private let columns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8)
    ]

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
            ForEach(metrics) { metric in
                CompactMetricTile(metric: metric)
            }
        }
    }
}

struct CompactMetricTile: View {
    let metric: WeatherMetric

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            Image(systemName: metric.symbolName)
                .font(.caption.weight(.semibold))
                .foregroundStyle(metric.tint)
                .frame(width: 16)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(metric.title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)

                Text(metric.value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }

            Spacer(minLength: 0)
        }
        .frame(minHeight: 48, alignment: .center)
        .padding(.horizontal, 10)
        .background(
            RoundedRectangle(cornerRadius: WeatherDesign.controlCornerRadius, style: .continuous)
                .fill(WeatherDesign.surfaceFill)
        )
        .overlay(
            RoundedRectangle(cornerRadius: WeatherDesign.controlCornerRadius, style: .continuous)
                .stroke(WeatherDesign.subtleSeparator, lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }
}
