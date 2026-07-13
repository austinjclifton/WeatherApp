import SwiftUI

// Horizontal hourly forecast strip for scan-first browsing on the main weather screen.
// Cards stay compact, and taps hand off to the full hourly detail presentation.
struct HourlyForecastStrip: View {
    let hours: [HourlyWeatherData]
    var onSelect: (HourlyWeatherData) -> Void = { _ in }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text("Hourly Forecast")
                    .font(.headline.weight(.semibold))

                Text("\(hours.count) hours")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer(minLength: 0)
            }

            // Keep the summary near-term so it explains immediate changes without duplicating the full strip.
            HourlySignalSummary(hours: Array(hours.prefix(12)))

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 6) {
                    ForEach(Array(hours.enumerated()), id: \.element.id) { index, hour in
                        Button {
                            onSelect(hour)
                        } label: {
                            HourlyForecastCard(data: hour, isCurrent: index == 0)
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint("Shows detailed hourly conditions")
                    }
                }
                .padding(.vertical, 1)
            }
        }
    }
}

private struct HourlySignalSummary: View {
    let hours: [HourlyWeatherData]

    private var tempRange: String? {
        let values = hours.compactMap(\.temperature)
        guard let low = values.min(), let high = values.max() else { return nil }

        if Int(low.rounded()) == Int(high.rounded()) {
            return WeatherPresentation.temperature(high)
        }

        return "\(WeatherPresentation.temperature(low))-\(WeatherPresentation.temperature(high))"
    }

    private var maxRainChance: String? {
        guard let value = hours.compactMap(\.precipitationProbability).max() else { return nil }
        return "\(value)%"
    }

    private var peakGust: String? {
        let gusts = hours.compactMap { hour in
            hour.windGust ?? hour.windSpeed
        }
        guard let value = gusts.max() else { return nil }
        return "\(Int(value.rounded())) mph"
    }

    var body: some View {
        HStack(spacing: 10) {
            Text("Next 12h")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)

            if let tempRange {
                HourlySummaryItem(title: "Temp", value: tempRange, symbolName: "thermometer.medium", tint: WeatherDesign.heatAccent)
            }

            if let maxRainChance {
                HourlySummaryItem(title: "Rain", value: maxRainChance, symbolName: "drop.fill", tint: WeatherDesign.rainAccent)
            }

            if let peakGust {
                HourlySummaryItem(title: "Gust", value: peakGust, symbolName: "wind", tint: WeatherDesign.windAccent)
            }

            Spacer(minLength: 0)
        }
        .frame(minHeight: 38)
        .padding(.horizontal, 11)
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

private struct HourlySummaryItem: View {
    let title: String
    let value: String
    let symbolName: String
    let tint: Color

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: symbolName)
                .font(.caption2.weight(.bold))
                .foregroundStyle(tint)
                .frame(width: 12)
                .accessibilityHidden(true)

            Text("\(title) \(value)")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.primary)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .accessibilityElement(children: .combine)
    }
}
