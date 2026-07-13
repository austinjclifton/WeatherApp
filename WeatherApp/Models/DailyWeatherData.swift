import Foundation

/// Model for daily weather data, conforming to `Identifiable` for SwiftUI usage and `Decodable` for JSON parsing.
/// This model aggregates all relevant fields from the API, including temperature min/max, precipitation, wind, pressure, etc.
struct DailyWeatherData: Identifiable, Decodable {
    var id = UUID()
    
    /// Core Weather Data
    let startTime: String
    let temperature: Double?            // Current temperature
    let temperatureApparent: Double?    // Feels like temperature
    let temperatureMax: Double?         // Maximum temperature for the day
    let temperatureMin: Double?         // Minimum temperature for the day
    let dewPoint: Double?               // Dew point temperature
    let humidity: Double?               // Humidity percentage
    let windSpeed: Double?              // Wind speed in configured provider units
    let windDirection: Double?          // Wind direction in degrees
    let windGust: Double?               // Wind gust in configured provider units
    let pressureSeaLevel: Double?       // Sea level pressure
    let pressureSurfaceLevel: Double?   // Surface level pressure
    let precipitationProbability: Int?  // Precipitation probability percentage
    let precipitationType: Int?         // Precipitation type (1: Rain, 2: Snow, etc.)
    let precipitationAccumulation: Double?  // Accumulated precipitation in configured provider units
    let cloudCover: Double?             // Cloud cover percentage
    let cloudBase: Double?              // Cloud base height in configured provider units
    let cloudCeiling: Double?           // Cloud ceiling height in configured provider units
    let visibility: Double?             // Visibility distance in configured provider units
    let uvIndex: Int?                   // UV index
    let uvHealthConcern: Int?           // UV health concern level
    let thunderstormProbability: Int?   // Thunderstorm probability percentage
    let moonPhase: Int?                 // Moon phase indicator (0-7)
    let snowAccumulation: Double?       // Accumulated snowfall in configured provider units
    let snowAccumulationLwe: Double?    // Liquid water equivalent of snow accumulation in configured provider units
    let iceAccumulation: Double?        // Ice accumulation in configured provider units
    let iceAccumulationLwe: Double?     // Liquid water equivalent of ice accumulation in configured provider units
    let weatherCodeFullDay: Int?        // Weather code representing the day's weather
    let sunriseTime: String?            // Sunrise time in ISO 8601 format
    let sunsetTime: String?             // Sunset time in ISO 8601 format
    let evapotranspiration: Double?     // Evapotranspiration in configured provider units
    let ezHeatStressIndex: Double?      // Ezra-Zohar heat stress index

    /// Coding keys are used to map JSON keys to model properties.
    /// This is necessary when the JSON keys differ from the property names or when we need to handle snake_case vs camelCase conversions.
    enum CodingKeys: String, CodingKey {
        case startTime, temperature, temperatureApparent, temperatureMax, temperatureMin
        case dewPoint, humidity, windSpeed, windDirection, windGust
        case pressureSeaLevel, pressureSurfaceLevel
        case precipitationProbability, precipitationType, precipitationAccumulation
        case cloudCover, cloudBase, cloudCeiling, visibility
        case uvIndex, uvHealthConcern, thunderstormProbability, moonPhase
        case snowAccumulation, snowAccumulationLwe, iceAccumulation, iceAccumulationLwe
        case weatherCodeFullDay, sunriseTime, sunsetTime, evapotranspiration, ezHeatStressIndex
    }
}
