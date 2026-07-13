import SwiftUI

// Current conditions dashboard used at the top of the main weather screen.
// It prefers current hourly data and falls back to daily values during initial or partial loads.
struct RightNowDashboard: View {
    let locationName: String
    let current: HourlyWeatherData?
    let today: DailyWeatherData?
    let primaryMetrics: [WeatherMetric]
    let additionalMetrics: [WeatherMetric]
    @Binding var isExpanded: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var condition: WeatherCondition {
        // Prefer current hourly conditions; daily data is only a fallback when the hourly record is unavailable.
        if current != nil {
            return WeatherPresentation.hourlyCondition(for: current)
        }

        return WeatherPresentation.dailyCondition(for: today)
    }

    private var heroTemperature: String {
        WeatherPresentation.temperature(current?.temperature ?? today?.temperature)
    }

    private var feelsLikeSummary: String? {
        guard let feelsLike = WeatherPresentation.temperatureWithUnit(current?.temperatureApparent) else {
            return nil
        }

        return "Feels like \(feelsLike)"
    }

    private var highLowSummary: String? {
        let high = WeatherPresentation.temperatureWithUnit(today?.temperatureMax)
        let low = WeatherPresentation.temperatureWithUnit(today?.temperatureMin)

        switch (high, low) {
        case (.some(let high), .some(let low)):
            return "H \(high)   L \(low)"
        case (.some(let high), .none):
            return "High \(high)"
        case (.none, .some(let low)):
            return "Low \(low)"
        case (.none, .none):
            return nil
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            currentWeather

            if !primaryMetrics.isEmpty {
                InlineWeatherDivider()
                conditions
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var currentWeather: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(locationName)
                .font(.headline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .minimumScaleFactor(0.82)

            HStack(alignment: .center, spacing: 12) {
                Text(heroTemperature)
                    .font(.system(size: 86, weight: .thin, design: .rounded))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.58)
                    .monospacedDigit()
                    .contentTransition(.numericText())

                Spacer(minLength: 8)

                Image(systemName: condition.symbolName)
                    .symbolRenderingMode(.hierarchical)
                    .font(.system(size: 58, weight: .semibold))
                    .foregroundStyle(condition.tint)
                    .accessibilityLabel(condition.title)
            }

            Text(condition.title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    currentWeatherFacts
                }

                VStack(alignment: .leading, spacing: 4) {
                    currentWeatherFacts
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var currentWeatherFacts: some View {
        if let feelsLikeSummary {
            Text(feelsLikeSummary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.82)
        }

        if let highLowSummary {
            Text(highLowSummary)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.82)
                .accessibilityLabel("Today's high and low, \(highLowSummary)")
        }
    }

    private var conditions: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center, spacing: 10) {
                Text("Conditions")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)

                Spacer(minLength: 8)

                if !additionalMetrics.isEmpty {
                    Button {
                        toggleExpanded()
                    } label: {
                        HStack(spacing: 5) {
                            Text(isExpanded ? "Less details" : "More details")
                                .font(.caption.weight(.semibold))
                                .frame(width: 82, alignment: .trailing)
                                .animation(nil, value: isExpanded)

                            DisclosureChevron(isExpanded: isExpanded)
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.tint)
                    .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")
                }
            }

            CompactMetricList(metrics: primaryMetrics, showsIcons: true)

            if isExpanded, !additionalMetrics.isEmpty {
                // Secondary metrics stay behind expansion so the main screen remains scan-first.
                VStack(alignment: .leading, spacing: 7) {
                    Text("More Details")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                    CompactMetricGrid(metrics: additionalMetrics)
                }
                .padding(.top, 2)
                .transition(.opacity)
            }
        }
    }

    private func toggleExpanded() {
        // Expansion happens often during browsing, so respect reduced-motion preferences here.
        let animation = reduceMotion ? Animation.easeOut(duration: 0.08) : WeatherDesign.expansion
        withAnimation(animation) {
            isExpanded.toggle()
        }
    }
}
