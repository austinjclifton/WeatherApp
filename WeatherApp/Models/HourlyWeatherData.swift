import Foundation

/// Model for hourly weather data, structured to align with the API response and handle all relevant fields.
struct HourlyWeatherData: Identifiable, Decodable {
    var id = UUID()
    
    /// Core Weather Data
    let startTime: String
    let temperature: Double?             // Current temperature
    let temperatureApparent: Double?     // Feels like temperature
    let dewPoint: Double?                // Dew point temperature
    let humidity: Double?                // Humidity percentage
    let windSpeed: Double?               // Wind speed in configured provider units
    let windDirection: Double?           // Wind direction in degrees
    let windGust: Double?                // Wind gust in configured provider units
    let pressureSeaLevel: Double?        // Sea level pressure in hPa
    let pressureSurfaceLevel: Double?    // Surface level pressure in hPa

    /// Precipitation Data
    let precipitationIntensity: Double?  // Precipitation intensity in configured provider units
    let precipitationProbability: Int?   // Precipitation probability percentage
    let precipitationType: Int?          // Precipitation type (1: Rain, 2: Snow, etc.)
    let rainIntensity: Double?           // Rain intensity in configured provider units
    let freezingRainIntensity: Double?   // Freezing rain intensity in configured provider units
    let sleetIntensity: Double?          // Sleet intensity in configured provider units
    let snowIntensity: Double?           // Snow intensity in configured provider units

    /// Accumulation Data
    let snowAccumulation: Double?        // Snow accumulation in configured provider units
    let snowAccumulationLwe: Double?     // Liquid water equivalent of snow accumulation in configured provider units
    let iceAccumulation: Double?         // Ice accumulation in configured provider units
    let iceAccumulationLwe: Double?      // Liquid water equivalent of ice accumulation in configured provider units
    let sleetAccumulation: Double?       // Sleet accumulation in configured provider units
    let sleetAccumulationLwe: Double?    // Liquid water equivalent of sleet accumulation in configured provider units

    /// Cloud and Visibility Data
    let cloudBase: Double?               // Cloud base height in configured provider units
    let cloudCeiling: Double?            // Cloud ceiling height in configured provider units
    let cloudCover: Double?              // Cloud cover percentage 0-100. Tomorrow.io returns fractional values like 25.08, so this is Double, not Int.
    let visibility: Double?              // Visibility distance in configured provider units

    /// UV and Heat Stress Data
    let uvIndex: Int?                    // UV index
    let uvHealthConcern: Int?            // UV health concern level
    let thunderstormProbability: Int?    // Thunderstorm probability percentage
    let evapotranspiration: Double?      // Evapotranspiration in configured provider units
    let ezHeatStressIndex: Double?       // Ezra-Zohar heat stress index
    let weatherCode: Int?                // Per-hour weather code from Tomorrow.io. Drives the condition icon/title; falls back to inferred logic when nil.

    /// Coding keys map JSON keys to Swift property names
    enum CodingKeys: String, CodingKey {
        case startTime, temperature, temperatureApparent, dewPoint, humidity
        case windSpeed, windDirection, windGust, pressureSeaLevel, pressureSurfaceLevel
        case precipitationIntensity, precipitationProbability, precipitationType
        case rainIntensity, freezingRainIntensity, sleetIntensity, snowIntensity
        case snowAccumulation, snowAccumulationLwe, iceAccumulation, iceAccumulationLwe
        case sleetAccumulation, sleetAccumulationLwe
        case cloudBase, cloudCeiling, cloudCover, visibility
        case uvIndex, uvHealthConcern, thunderstormProbability
        case evapotranspiration, ezHeatStressIndex
        case weatherCode
    }
}
