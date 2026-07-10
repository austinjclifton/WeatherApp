import Foundation

/// Model for hourly weather data, structured similarly to `DailyWeatherData`
struct HourlyWeatherData: Identifiable, Decodable {
    var id = UUID()
    
    let startTime: String
    let temperature: Double?
    let precipitationIntensity: Double?
    let precipitationProbability: Int?
    let precipitationType: Int?
    let cloudBase: Double?
    let cloudCeiling: Double?
    let cloudCover: Int?
    let dewPoint: Double?
    let thunderstormProbability: Int?
    let uvHealthConcern: Int?
    let uvIndex: Int?
    let visibility: Double?
    let windDirection: Int?
    let windGust: Double?
    let windSpeed: Double?

    enum CodingKeys: String, CodingKey {
        case startTime, temperature, precipitationIntensity, precipitationProbability, precipitationType
        case cloudBase, cloudCeiling, cloudCover, dewPoint, thunderstormProbability
        case uvHealthConcern, uvIndex, visibility, windDirection, windGust, windSpeed
    }
}
