import SwiftUI

// Compact daily card used in the horizontal forecast strip.
// It previews the day with high/low, condition, and only meaningful precipitation.
struct DailyForecastCompactCard: View {
    let data: DailyWeatherData
    let rangeBounds: ClosedRange<Double>?

    private var condition: WeatherCondition {
        WeatherPresentation.dailyCondition(for: data)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(WeatherPresentation.dayLabel(for: data.startTime))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.76)

                Spacer(minLength: 0)
            }

            Image(systemName: condition.symbolName)
                .symbolRenderingMode(.hierarchical)
                .font(.system(size: 25, weight: .semibold))
                .foregroundStyle(condition.tint)
                .frame(height: 28)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 5) {
                    Text(WeatherPresentation.temperature(data.temperatureMax))
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .monospacedDigit()

                    Text(WeatherPresentation.temperature(data.temperatureMin))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }

                // Hide zero or irrelevant precipitation so dry days do not compete with temperature data.
                if let precipitation = WeatherPresentation.relevantPercent(data.precipitationProbability) {
                    Label(precipitation, systemImage: "drop.fill")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.blue)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
            }

            if let low = data.temperatureMin, let high = data.temperatureMax, let rangeBounds {
                // Normalize the day's temperatures against the full forecast bounds for quick comparison.
                TemperatureRangeBar(low: low, high: high, bounds: rangeBounds)
                    .frame(height: 6)
                    .padding(.top, 1)
            }
        }
        .frame(width: 92, alignment: .leading)
        .frame(minHeight: 116, alignment: .top)
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .background {
            RoundedRectangle(cornerRadius: WeatherDesign.controlCornerRadius, style: .continuous)
                .fill(WeatherDesign.surfaceFill)
        }
        .overlay {
            RoundedRectangle(cornerRadius: WeatherDesign.controlCornerRadius, style: .continuous)
                .stroke(WeatherDesign.subtleSeparator, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(WeatherPresentation.dayLabel(for: data.startTime)), \(condition.title), high \(WeatherPresentation.temperature(data.temperatureMax)), low \(WeatherPresentation.temperature(data.temperatureMin))")
    }
}
