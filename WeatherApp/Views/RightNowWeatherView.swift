import SwiftUI

struct RightNowWeatherView: View {
    @ObservedObject var viewModel: WeatherViewModel
    let locationName: String
    @State private var selectedDetail: ForecastDetailSelection?
    @State private var isConditionsExpanded = false

    private var current: HourlyWeatherData? {
        viewModel.hourlyData.first
    }

    private var today: DailyWeatherData? {
        viewModel.dailyData.first
    }

    private var conditionMetrics: [WeatherMetric] {
        if let current {
            return hourlyConditionMetrics(for: current)
        }

        if let today {
            return dailyConditionMetrics(for: today)
        }

        return []
    }

    private func hourlyConditionMetrics(for current: HourlyWeatherData) -> [WeatherMetric] {
        var items: [WeatherMetric] = []

        if let humidity = WeatherPresentation.percent(current.humidity) {
            items.append(
                WeatherMetric(
                    id: "humidity",
                    title: "Humidity",
                    value: humidity,
                    symbolName: "humidity.fill",
                    tint: .blue
                )
            )
        }

        if let wind = WeatherPresentation.speed(current.windSpeed) {
            let direction = WeatherPresentation.windDirection(current.windDirection)
            items.append(
                WeatherMetric(
                    id: "wind",
                    title: "Wind",
                    value: [direction, wind].compactMap { $0 }.joined(separator: " "),
                    subtitle: nil,
                    symbolName: "wind",
                    tint: .cyan
                )
            )
        }

        if let gust = WeatherPresentation.speed(current.windGust) {
            items.append(
                WeatherMetric(
                    id: "gusts",
                    title: "Gusts",
                    value: gust,
                    symbolName: "tornado",
                    tint: .teal
                )
            )
        }

        if let chance = WeatherPresentation.percent(current.precipitationProbability) {
            items.append(
                WeatherMetric(
                    id: "precipitation",
                    title: "Precip",
                    value: chance,
                    symbolName: "drop.fill",
                    tint: .blue
                )
            )
        }

        if let cloudCover = WeatherPresentation.percent(current.cloudCover) {
            items.append(
                WeatherMetric(
                    id: "cloud-cover",
                    title: "Cloud Cover",
                    value: cloudCover,
                    subtitle: nil,
                    symbolName: "cloud.fill",
                    tint: .gray
                )
            )
        }

        if let visibility = WeatherPresentation.distance(current.visibility) {
            items.append(
                WeatherMetric(
                    id: "visibility",
                    title: "Visibility",
                    value: visibility,
                    subtitle: nil,
                    symbolName: "eye.fill",
                    tint: .indigo
                )
            )
        }

        if let uvIndex = current.uvIndex {
            items.append(
                WeatherMetric(
                    id: "uv-index",
                    title: "UV Index",
                    value: "\(uvIndex)",
                    symbolName: "sun.max.fill",
                    tint: .orange
                )
            )
        }

        if let pressure = WeatherPresentation.pressure(current.pressureSeaLevel ?? current.pressureSurfaceLevel) {
            items.append(
                WeatherMetric(
                    id: "pressure",
                    title: "Pressure",
                    value: pressure,
                    symbolName: "gauge.with.dots.needle.bottom.50percent",
                    tint: .mint
                )
            )
        }

        if let thunderstorm = WeatherPresentation.percent(current.thunderstormProbability) {
            items.append(
                WeatherMetric(
                    id: "storm-risk",
                    title: "Storm Risk",
                    value: thunderstorm,
                    subtitle: nil,
                    symbolName: "cloud.bolt.rain.fill",
                    tint: .purple
                )
            )
        }

        if let sunrise = WeatherPresentation.timeLabel(for: today?.sunriseTime) {
            items.append(
                WeatherMetric(
                    id: "sunrise",
                    title: "Sunrise",
                    value: sunrise,
                    subtitle: nil,
                    symbolName: "sunrise.fill",
                    tint: .orange
                )
            )
        }

        if let sunset = WeatherPresentation.timeLabel(for: today?.sunsetTime) {
            items.append(
                WeatherMetric(
                    id: "sunset",
                    title: "Sunset",
                    value: sunset,
                    subtitle: nil,
                    symbolName: "sunset.fill",
                    tint: .pink
                )
            )
        }

        return items
    }

    private func dailyConditionMetrics(for day: DailyWeatherData) -> [WeatherMetric] {
        var items: [WeatherMetric] = []

        if let high = WeatherPresentation.temperatureWithUnit(day.temperatureMax) {
            items.append(
                WeatherMetric(
                    id: "high",
                    title: "High",
                    value: high,
                    symbolName: "thermometer.sun.fill",
                    tint: .orange
                )
            )
        }

        if let low = WeatherPresentation.temperatureWithUnit(day.temperatureMin) {
            items.append(
                WeatherMetric(
                    id: "low",
                    title: "Low",
                    value: low,
                    symbolName: "thermometer.snowflake",
                    tint: .blue
                )
            )
        }

        if let humidity = WeatherPresentation.percent(day.humidity) {
            items.append(
                WeatherMetric(
                    id: "humidity",
                    title: "Humidity",
                    value: humidity,
                    symbolName: "humidity.fill",
                    tint: .blue
                )
            )
        }

        if let wind = WeatherPresentation.speed(day.windSpeed) {
            let direction = WeatherPresentation.windDirection(day.windDirection)
            items.append(
                WeatherMetric(
                    id: "wind",
                    title: "Wind",
                    value: [direction, wind].compactMap { $0 }.joined(separator: " "),
                    symbolName: "wind",
                    tint: .cyan
                )
            )
        }

        if let chance = WeatherPresentation.percent(day.precipitationProbability) {
            items.append(
                WeatherMetric(
                    id: "precipitation",
                    title: "Precip",
                    value: chance,
                    symbolName: "drop.fill",
                    tint: .blue
                )
            )
        }

        if let uvIndex = day.uvIndex {
            items.append(
                WeatherMetric(
                    id: "uv-index",
                    title: "UV Index",
                    value: "\(uvIndex)",
                    symbolName: "sun.max.fill",
                    tint: .orange
                )
            )
        }

        if let sunrise = WeatherPresentation.timeLabel(for: day.sunriseTime) {
            items.append(
                WeatherMetric(
                    id: "sunrise",
                    title: "Sunrise",
                    value: sunrise,
                    symbolName: "sunrise.fill",
                    tint: .orange
                )
            )
        }

        if let sunset = WeatherPresentation.timeLabel(for: day.sunsetTime) {
            items.append(
                WeatherMetric(
                    id: "sunset",
                    title: "Sunset",
                    value: sunset,
                    symbolName: "sunset.fill",
                    tint: .pink
                )
            )
        }

        if let visibility = WeatherPresentation.distance(day.visibility) {
            items.append(
                WeatherMetric(
                    id: "visibility",
                    title: "Visibility",
                    value: visibility,
                    symbolName: "eye.fill",
                    tint: .indigo
                )
            )
        }

        if let cloudCover = WeatherPresentation.percent(day.cloudCover) {
            items.append(
                WeatherMetric(
                    id: "cloud-cover",
                    title: "Cloud Cover",
                    value: cloudCover,
                    symbolName: "cloud.fill",
                    tint: .gray
                )
            )
        }

        return items
    }

    private var primaryConditionMetrics: [WeatherMetric] {
        let priorityIDs = ["humidity", "wind", "precipitation", "uv-index"]
        var selected = priorityIDs.compactMap { id in
            conditionMetrics.first { $0.id == id }
        }

        if selected.count < 3 {
            selected.append(contentsOf: conditionMetrics.filter { metric in
                !selected.contains { $0.id == metric.id }
            }.prefix(3 - selected.count))
        }

        return Array(selected.prefix(3))
    }

    private var additionalConditionMetrics: [WeatherMetric] {
        let primaryIDs = Set(primaryConditionMetrics.map(\.id))
        return conditionMetrics.filter { !primaryIDs.contains($0.id) }
    }

    private var rangeBounds: ClosedRange<Double>? {
        let lows = viewModel.dailyData.compactMap(\.temperatureMin)
        let highs = viewModel.dailyData.compactMap(\.temperatureMax)

        guard let min = lows.min(), let max = highs.max() else {
            return nil
        }

        return min...max
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 13) {
                if viewModel.hourlyData.isEmpty && viewModel.dailyData.isEmpty {
                    WeatherLoadingView(
                        title: "Loading Forecast",
                        message: "Fetching current conditions, hourly weather, and the daily forecast for your location."
                    )
                } else {
                    RightNowDashboard(
                        locationName: locationName,
                        current: current,
                        today: today,
                        primaryMetrics: primaryConditionMetrics,
                        additionalMetrics: additionalConditionMetrics,
                        isExpanded: $isConditionsExpanded
                    )

                    hourlySection

                    dailySection
                }
            }
            .padding(.horizontal, WeatherDesign.pagePadding)
            .padding(.top, 14)
            .padding(.bottom, 24)
        }
        .sheet(item: $selectedDetail) { selection in
            switch selection {
            case .hourly(let data):
                HourlyForecastDetailSheet(data: data)
            case .daily(let data):
                DailyForecastDetailSheet(data: data)
            }
        }
    }

    @ViewBuilder
    private var hourlySection: some View {
        if viewModel.hourlyData.isEmpty {
            WeatherLoadingView(
                title: "Loading Hourly Forecast",
                message: "Hour-by-hour conditions will appear here once they are available."
            )
        } else {
            HourlyForecastStrip(
                hours: Array(viewModel.hourlyData.prefix(24)),
                onSelect: { selectedDetail = .hourly($0) }
            )
        }
    }

    @ViewBuilder
    private var dailySection: some View {
        if viewModel.dailyData.isEmpty {
            WeatherLoadingView(
                title: "Loading Daily Forecast",
                message: "The multi-day outlook will appear here once it is available."
            )
        } else {
            DailyForecastStrip(
                days: Array(viewModel.dailyData.prefix(10)),
                rangeBounds: rangeBounds,
                onSelect: { selectedDetail = .daily($0) }
            )
        }
    }
}

private enum ForecastDetailSelection: Identifiable {
    case hourly(HourlyWeatherData)
    case daily(DailyWeatherData)

    var id: String {
        switch self {
        case .hourly(let data):
            return "hourly-\(data.id.uuidString)"
        case .daily(let data):
            return "daily-\(data.id.uuidString)"
        }
    }
}
