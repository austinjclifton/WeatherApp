import SwiftUI

// Sheet presentation for hourly and daily forecast detail drill-downs.
// The shared scaffold keeps detents, spacing, and background treatment consistent.
struct HourlyForecastDetailSheet: View {
    let data: HourlyWeatherData

    private var condition: WeatherCondition {
        WeatherPresentation.hourlyCondition(for: data)
    }

    private var details: [WeatherDetail] {
        WeatherDetail.hourlyDetails(for: data)
    }

    var body: some View {
        ForecastDetailSheetScaffold {
            ForecastDetailHero(
                eyebrow: WeatherPresentation.fullDateTimeLabel(for: data.startTime),
                title: condition.title,
                temperature: WeatherPresentation.temperature(data.temperature),
                symbolName: condition.symbolName,
                tint: condition.tint,
                summary: data.temperatureApparent.map { "Feels like \(WeatherPresentation.temperature($0))" }
            )

            ForecastDetailSection(title: "Hour Details", details: details)
        }
    }
}

struct DailyForecastDetailSheet: View {
    let data: DailyWeatherData

    private var condition: WeatherCondition {
        WeatherPresentation.dailyCondition(for: data)
    }

    private var details: [WeatherDetail] {
        WeatherDetail.dailyDetails(for: data)
    }

    private var temperatureSummary: String {
        let high = WeatherPresentation.temperature(data.temperatureMax)
        let low = WeatherPresentation.temperature(data.temperatureMin)
        return "High \(high) · Low \(low)"
    }

    var body: some View {
        ForecastDetailSheetScaffold {
            ForecastDetailHero(
                eyebrow: WeatherPresentation.fullDateLabel(for: data.startTime),
                title: condition.title,
                temperature: temperatureSummary,
                symbolName: condition.symbolName,
                tint: condition.tint,
                summary: data.temperatureApparent.map { "Feels like \(WeatherPresentation.temperature($0))" }
            )

            ForecastDetailSection(title: "Day Details", details: details)
        }
    }
}

private struct ForecastDetailSheetScaffold<Content: View>: View {
    // Keep sheet chrome in one place so hourly and daily detail views behave identically.
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                content
            }
            .padding(.horizontal, WeatherDesign.pagePadding)
            .padding(.top, 22)
            .padding(.bottom, 30)
        }
        .background(WeatherDesign.navyBase)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

private struct ForecastDetailHero: View {
    let eyebrow: String
    let title: String
    let temperature: String
    let symbolName: String
    let tint: Color
    let summary: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(eyebrow)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack(alignment: .center, spacing: 14) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(temperature)
                        .font(.system(.largeTitle, design: .rounded, weight: .semibold))
                        .foregroundStyle(.primary)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)

                    Text(title)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)

                    if let summary {
                        Text(summary)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }

                Spacer(minLength: 8)

                Image(systemName: symbolName)
                    .symbolRenderingMode(.hierarchical)
                    .font(.system(size: 46, weight: .semibold))
                    .foregroundStyle(tint)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

private struct ForecastDetailSection: View {
    let title: String
    let details: [WeatherDetail]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline.weight(.semibold))
                .foregroundStyle(.primary)

            if details.isEmpty {
                Text("No additional details are available for this forecast.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .forecastSurface()
            } else {
                WeatherDetailGrid(details: details)
                    .forecastSurface()
            }
        }
    }
}
