import Foundation

/// Model for daily weather data, conforming to `Identifiable` for SwiftUI usage and `Decodable` for JSON parsing
struct DailyWeatherData: Identifiable, Decodable {
    var id = UUID()
    
    let startTime: String
    let temperatureMax: Double?
    let temperatureMin: Double?
    let precipitationAccumulation: Double?
    let sunriseTime: String?
    let sunsetTime: String?
    let weatherCodeFullDay: Int?

    enum CodingKeys: String, CodingKey {
        case startTime, temperatureMax, temperatureMin, precipitationAccumulation
        case sunriseTime, sunsetTime, weatherCodeFullDay
    }
}
