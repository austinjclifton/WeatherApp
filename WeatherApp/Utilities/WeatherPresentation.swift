import Foundation
import SwiftUI

struct WeatherCondition {
    let title: String
    let symbolName: String
    let tint: Color
}

enum WeatherPresentation {
    private static let isoFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    private static let fractionalISOFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static let hourFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "ha"
        return formatter
    }()

    private static let fullHourFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter
    }()

    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter
    }()

    private static let shortDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter
    }()

    private static let fullDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter
    }()

    private static let fullDateTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d 'at' h:mm a"
        return formatter
    }()

    static func temperature(_ value: Double?) -> String {
        guard let value else { return "--" }
        return "\(Int(value.rounded()))°"
    }

    static func temperatureWithUnit(_ value: Double?) -> String? {
        guard let value else { return nil }
        return "\(Int(value.rounded()))°"
    }

    static func percent(_ value: Int?) -> String? {
        guard let value else { return nil }
        return "\(value)%"
    }

    static func percent(_ value: Double?) -> String? {
        guard let value else { return nil }
        return "\(Int(value.rounded()))%"
    }

    static func relevantPercent(_ value: Int?, minimum: Int = 20) -> String? {
        guard let value, value >= minimum else { return nil }
        return "\(value)%"
    }

    static func relevantPercent(_ value: Double?, minimum: Double = 20) -> String? {
        guard let value, value >= minimum else { return nil }
        return "\(Int(value.rounded()))%"
    }

    static func speed(_ value: Double?) -> String? {
        guard let value else { return nil }
        return "\(Int(value.rounded())) mph"
    }

    static func compactSpeed(_ value: Double?) -> String? {
        guard let value else { return nil }
        return "\(Int(value.rounded()))"
    }

    static func pressure(_ value: Double?) -> String? {
        guard let value else { return nil }
        return "\(Int(value.rounded())) hPa"
    }

    static func distance(_ value: Double?) -> String? {
        guard let value else { return nil }
        return "\(oneDecimal(value)) mi"
    }

    static func precipitationRate(_ value: Double?) -> String? {
        guard let value else { return nil }
        if value > 0, value < 0.01 { return "Trace" }
        return "\(twoDecimals(value)) in/hr"
    }

    static func precipitationAmount(_ value: Double?) -> String? {
        guard let value else { return nil }
        if value > 0, value < 0.01 { return "Trace" }
        return "\(twoDecimals(value)) in"
    }

    static func compactDecimal(_ value: Double?, unit: String? = nil) -> String? {
        guard let value else { return nil }
        let formatted = oneDecimal(value)
        guard let unit else { return formatted }
        return "\(formatted) \(unit)"
    }

    static func hourLabel(for isoString: String, isCurrent: Bool = false) -> String {
        if isCurrent { return "Now" }
        guard let date = date(from: isoString) else { return "--" }
        return hourFormatter.string(from: date).lowercased()
    }

    static func timeLabel(for isoString: String?) -> String? {
        guard let isoString, let date = date(from: isoString) else { return nil }
        return fullHourFormatter.string(from: date)
    }

    static func dateValue(for isoString: String) -> Date? {
        date(from: isoString)
    }

    static func dayLabel(for isoString: String) -> String {
        guard let date = date(from: isoString) else { return "Forecast" }

        if Calendar.current.isDateInToday(date) {
            return "Today"
        }

        if Calendar.current.isDateInTomorrow(date) {
            return "Tomorrow"
        }

        return dayFormatter.string(from: date)
    }

    static func shortDateLabel(for isoString: String) -> String {
        guard let date = date(from: isoString) else { return "" }
        return shortDateFormatter.string(from: date)
    }

    static func fullDateLabel(for isoString: String) -> String {
        guard let date = date(from: isoString) else { return "Forecast" }
        return fullDateFormatter.string(from: date)
    }

    static func fullDateTimeLabel(for isoString: String) -> String {
        guard let date = date(from: isoString) else { return "Forecast time unavailable" }
        return fullDateTimeFormatter.string(from: date)
    }

    static func windDirection(_ degrees: Double?) -> String? {
        guard let degrees else { return nil }
        let directions = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        let index = Int((degrees / 45.0).rounded()) % directions.count
        return directions[index]
    }

    static func windSummary(speed value: Double?, direction: Double?) -> String? {
        guard let speed = speed(value) else { return nil }
        guard let direction = windDirection(direction) else { return speed }
        return "\(speed) \(direction)"
    }

    static func uvConcern(_ value: Int?) -> String? {
        guard let value else { return nil }

        switch value {
        case ..<1:
            return nil
        case 1:
            return "Low concern"
        case 2:
            return "Moderate concern"
        case 3:
            return "High concern"
        case 4:
            return "Very high concern"
        default:
            return "Extreme concern"
        }
    }

    static func precipitationType(_ value: Int?) -> String? {
        guard let value else { return nil }

        switch value {
        case 0:
            return "None"
        case 1:
            return "Rain"
        case 2:
            return "Snow"
        case 3:
            return "Freezing Rain"
        case 4:
            return "Ice Pellets"
        default:
            return "Type \(value)"
        }
    }

    static func moonPhase(_ value: Int?) -> String? {
        guard let value else { return nil }

        switch value {
        case 0:
            return "New Moon"
        case 1:
            return "Waxing Crescent"
        case 2:
            return "First Quarter"
        case 3:
            return "Waxing Gibbous"
        case 4:
            return "Full Moon"
        case 5:
            return "Waning Gibbous"
        case 6:
            return "Third Quarter"
        case 7:
            return "Waning Crescent"
        default:
            return "Phase \(value)"
        }
    }

    static func dailyCondition(for daily: DailyWeatherData?) -> WeatherCondition {
        guard let daily else {
            return WeatherCondition(title: "Current Conditions", symbolName: "cloud.sun.fill", tint: .secondary)
        }

        if let code = daily.weatherCodeFullDay {
            return condition(forWeatherCode: code)
        }

        return inferredCondition(
            precipitationType: daily.precipitationType,
            precipitationProbability: daily.precipitationProbability,
            precipitationIntensity: nil,
            cloudCover: daily.cloudCover
        )
    }

    static func hourlyCondition(for hourly: HourlyWeatherData?) -> WeatherCondition {
        guard let hourly else {
            return WeatherCondition(title: "Current Conditions", symbolName: "cloud.sun.fill", tint: .secondary)
        }

        // Prefer the per-hour weatherCode from Tomorrow.io when present — it is
        // the authoritative summary for that interval. Fall back to the
        // precipitation/cloudCover heuristic when the code is missing (e.g.
        // older cached responses, or a field-list regression).
        if let code = hourly.weatherCode {
            return condition(forWeatherCode: code)
        }

        return inferredCondition(
            precipitationType: hourly.precipitationType,
            precipitationProbability: hourly.precipitationProbability,
            precipitationIntensity: hourly.precipitationIntensity,
            cloudCover: hourly.cloudCover
        )
    }

    private static func condition(forWeatherCode code: Int) -> WeatherCondition {
        switch code {
        case 1000:
            return WeatherCondition(title: "Clear", symbolName: "sun.max.fill", tint: .orange)
        case 1100:
            return WeatherCondition(title: "Mostly Clear", symbolName: "sun.max.fill", tint: .orange)
        case 1101:
            return WeatherCondition(title: "Partly Cloudy", symbolName: "cloud.sun.fill", tint: .orange)
        case 1102:
            return WeatherCondition(title: "Mostly Cloudy", symbolName: "cloud.fill", tint: .gray)
        case 1001:
            return WeatherCondition(title: "Cloudy", symbolName: "cloud.fill", tint: .gray)
        case 2000:
            return WeatherCondition(title: "Fog", symbolName: "cloud.fog.fill", tint: .gray)
        case 2100:
            return WeatherCondition(title: "Light Fog", symbolName: "cloud.fog.fill", tint: .gray)
        case 4000:
            return WeatherCondition(title: "Drizzle", symbolName: "cloud.drizzle.fill", tint: .blue)
        case 4001:
            return WeatherCondition(title: "Rain", symbolName: "cloud.rain.fill", tint: .blue)
        case 4200:
            return WeatherCondition(title: "Light Rain", symbolName: "cloud.drizzle.fill", tint: .blue)
        case 4201:
            return WeatherCondition(title: "Heavy Rain", symbolName: "cloud.heavyrain.fill", tint: .blue)
        case 5000:
            return WeatherCondition(title: "Snow", symbolName: "cloud.snow.fill", tint: .cyan)
        case 5001:
            return WeatherCondition(title: "Flurries", symbolName: "cloud.snow.fill", tint: .cyan)
        case 5100:
            return WeatherCondition(title: "Light Snow", symbolName: "cloud.snow.fill", tint: .cyan)
        case 5101:
            return WeatherCondition(title: "Heavy Snow", symbolName: "cloud.snow.fill", tint: .cyan)
        case 6000:
            return WeatherCondition(title: "Freezing Drizzle", symbolName: "cloud.sleet.fill", tint: .teal)
        case 6001:
            return WeatherCondition(title: "Freezing Rain", symbolName: "cloud.sleet.fill", tint: .teal)
        case 6200:
            return WeatherCondition(title: "Light Freezing Rain", symbolName: "cloud.sleet.fill", tint: .teal)
        case 6201:
            return WeatherCondition(title: "Heavy Freezing Rain", symbolName: "cloud.sleet.fill", tint: .teal)
        case 7000:
            return WeatherCondition(title: "Ice Pellets", symbolName: "cloud.hail.fill", tint: .mint)
        case 7101:
            return WeatherCondition(title: "Heavy Ice Pellets", symbolName: "cloud.hail.fill", tint: .mint)
        case 7102:
            return WeatherCondition(title: "Light Ice Pellets", symbolName: "cloud.hail.fill", tint: .mint)
        case 8000:
            return WeatherCondition(title: "Thunderstorm", symbolName: "cloud.bolt.rain.fill", tint: .purple)
        default:
            return WeatherCondition(title: "Forecast", symbolName: "cloud.sun.fill", tint: .secondary)
        }
    }

    private static func inferredCondition(
        precipitationType: Int?,
        precipitationProbability: Int?,
        precipitationIntensity: Double?,
        cloudCover: Double?
    ) -> WeatherCondition {
        let hasPrecipitation = (precipitationIntensity ?? 0) > 0.01 || (precipitationProbability ?? 0) >= 50

        if hasPrecipitation {
            switch precipitationType {
            case 2:
                return WeatherCondition(title: "Snow Possible", symbolName: "cloud.snow.fill", tint: .cyan)
            case 3, 4:
                return WeatherCondition(title: "Wintry Mix", symbolName: "cloud.sleet.fill", tint: .teal)
            default:
                return WeatherCondition(title: "Rain Possible", symbolName: "cloud.rain.fill", tint: .blue)
            }
        }

        guard let cloudCover else {
            return WeatherCondition(title: "Current Conditions", symbolName: "cloud.sun.fill", tint: .secondary)
        }

        switch cloudCover {
        case 75...:
            return WeatherCondition(title: "Cloudy", symbolName: "cloud.fill", tint: .gray)
        case 45..<75:
            return WeatherCondition(title: "Partly Cloudy", symbolName: "cloud.sun.fill", tint: .orange)
        case 20..<45:
            return WeatherCondition(title: "Mostly Clear", symbolName: "sun.max.fill", tint: .orange)
        default:
            return WeatherCondition(title: "Clear", symbolName: "sun.max.fill", tint: .orange)
        }
    }

    private static func date(from isoString: String) -> Date? {
        isoFormatter.date(from: isoString) ?? fractionalISOFormatter.date(from: isoString)
    }

    private static func oneDecimal(_ value: Double) -> String {
        String(format: "%.1f", value)
    }

    private static func twoDecimals(_ value: Double) -> String {
        String(format: "%.2f", value)
    }
}
