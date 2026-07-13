import SwiftUI

// Compact hourly card used in the horizontal forecast strip.
// It intentionally shows only time, condition, temperature, and the strongest quick signals.
struct HourlyForecastCard: View {
    let data: HourlyWeatherData
    let isCurrent: Bool

    private var condition: WeatherCondition {
        WeatherPresentation.hourlyCondition(for: data)
    }

    private var precipitationText: String? {
        WeatherPresentation.percent(data.precipitationProbability)
    }

    private var windText: String? {
        WeatherPresentation.compactSpeed(data.windGust ?? data.windSpeed)
    }

    var body: some View {
        VStack(spacing: 6) {
            Text(WeatherPresentation.hourLabel(for: data.startTime, isCurrent: isCurrent))
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.82)

            Image(systemName: condition.symbolName)
                .symbolRenderingMode(.hierarchical)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(condition.tint)
                .frame(height: 24)
                .accessibilityHidden(true)

            Text(WeatherPresentation.temperature(data.temperature))
                .font(.headline.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .monospacedDigit()

            HStack(spacing: 7) {
                // Precipitation and wind are compressed so each hour stays narrow enough for fast scanning.
                if let precipitationText {
                    HourlySignalLine(value: precipitationText, symbolName: "drop.fill", tint: WeatherDesign.rainAccent)
                }

                if let windText {
                    HourlySignalLine(value: windText, symbolName: "wind", tint: WeatherDesign.windAccent)
                }
            }
            .frame(height: 14)
        }
        .frame(width: 64)
        .frame(minHeight: 94)
        .padding(.horizontal, 6)
        .padding(.vertical, 7)
        .background {
            // Stronger treatment anchors the strip on the current hour without changing the card layout.
            RoundedRectangle(cornerRadius: WeatherDesign.controlCornerRadius, style: .continuous)
                .fill(isCurrent ? WeatherDesign.elevatedSurfaceFill : WeatherDesign.surfaceFill)
        }
        .overlay {
            RoundedRectangle(cornerRadius: WeatherDesign.controlCornerRadius, style: .continuous)
                .stroke(isCurrent ? condition.tint.opacity(0.45) : WeatherDesign.subtleSeparator, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilitySummary)
    }

    private var accessibilitySummary: String {
        var parts = [
            isCurrent ? "Now" : WeatherPresentation.hourLabel(for: data.startTime),
            condition.title,
            WeatherPresentation.temperature(data.temperature)
        ]

        if let precipitationText {
            parts.append("rain chance \(precipitationText)")
        }

        if let wind = WeatherPresentation.speed(data.windGust ?? data.windSpeed) {
            parts.append("wind \(wind)")
        }

        return parts.joined(separator: ", ")
    }
}

private struct HourlySignalLine: View {
    let value: String
    let symbolName: String
    let tint: Color

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: symbolName)
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(tint)
                .frame(width: 10)
                .accessibilityHidden(true)

            Text(value)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
    }
}
