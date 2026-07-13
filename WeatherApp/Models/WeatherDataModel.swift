import Foundation

/// Response model for the entire weather data response
struct WeatherResponse: Decodable {
    let data: WeatherData
}

/// Contains all the timelines data
struct WeatherData: Decodable {
    let timelines: [Timeline]
}

/// A single timeline with a specific timestep (e.g., 1h or 1d)
struct Timeline: Decodable {
    let timestep: String
    let intervals: [Interval]
}

/// A single interval containing the weather data at a specific time
struct Interval: Decodable {
    let startTime: String
    let values: IntervalValues
}

/// Combined model for both daily and hourly data.
/// This model consolidates all possible fields from both endpoints.
struct IntervalValues: Decodable {
    
    // Daily Data Fields
    let temperatureMax: Double?              // Maximum temperature (1d)
    let temperatureMin: Double?              // Minimum temperature (1d)
    let precipitationAccumulation: Double?   // Total precipitation accumulation (1d)
    let sunriseTime: String?                 // Sunrise time (1d)
    let sunsetTime: String?                  // Sunset time (1d)
    let weatherCodeFullDay: Int?             // Weather code for the entire day (1d)
    
    // Core Weather Fields (Shared by 1h and 1d)
    let temperature: Double?                 // Temperature (1h, 1d)
    let temperatureApparent: Double?         // Apparent temperature (1h, 1d)
    let dewPoint: Double?                    // Dew point temperature (1h, 1d)
    let humidity: Double?                    // Humidity percentage (1h, 1d)
    let windSpeed: Double?                   // Wind speed in configured provider units (1h, 1d)
    let windDirection: Double?               // Wind direction in degrees (1h, 1d)
    let windGust: Double?                    // Wind gust in configured provider units (1h, 1d)
    let pressureSeaLevel: Double?            // Sea level pressure in hPa (1h, 1d)
    let pressureSurfaceLevel: Double?        // Surface level pressure in hPa (1h, 1d)

    // Precipitation Data
    let precipitationIntensity: Double?      // Precipitation intensity in configured provider units (1h)
    let precipitationProbability: Int?       // Precipitation probability percentage (1h, 1d)
    let precipitationType: Int?              // Precipitation type (1h, 1d)
    let rainIntensity: Double?               // Rain intensity in configured provider units (1h)
    let freezingRainIntensity: Double?       // Freezing rain intensity in configured provider units (1h)
    let sleetIntensity: Double?              // Sleet intensity in configured provider units (1h)
    let snowIntensity: Double?               // Snow intensity in configured provider units (1h)

    // Accumulation Data
    let snowAccumulation: Double?            // Snow accumulation in configured provider units (1h, 1d)
    let snowAccumulationLwe: Double?         // Liquid water equivalent of snow (1h, 1d)
    let iceAccumulation: Double?             // Ice accumulation in configured provider units (1h, 1d)
    let iceAccumulationLwe: Double?          // Liquid water equivalent of ice (1h, 1d)
    let sleetAccumulation: Double?           // Sleet accumulation in configured provider units (1h, 1d)
    let sleetAccumulationLwe: Double?        // Liquid water equivalent of sleet (1h, 1d)

    // Cloud and Visibility Data
    let cloudBase: Double?                   // Cloud base height in configured provider units (1h, 1d)
    let cloudCeiling: Double?                // Cloud ceiling height in configured provider units (1h, 1d)
    let cloudCover: Double?                  // Cloud cover percentage 0-100 (1h, 1d). Tomorrow.io returns fractional values like 25.08, so this is Double, not Int.
    let visibility: Double?                  // Visibility distance in configured provider units (1h, 1d)

    // UV and Heat Stress Data
    let uvIndex: Int?                        // UV index (1h, 1d)
    let uvHealthConcern: Int?                // UV health concern level (1h, 1d)
    let thunderstormProbability: Int?        // Thunderstorm probability percentage (1h, 1d)
    let evapotranspiration: Double?          // Evapotranspiration in configured provider units (1h, 1d)
    let ezHeatStressIndex: Double?           // Ezra-Zohar heat stress index (1h, 1d)
    let moonPhase: Int?                      // Moon phase (1d only)
    let weatherCode: Int?                    // Per-interval weather code (1h only). Daily uses weatherCodeFullDay instead.

    /// Coding keys map JSON keys to Swift property names
    enum CodingKeys: String, CodingKey {
        case temperatureMax, temperatureMin, precipitationAccumulation
        case sunriseTime, sunsetTime, weatherCodeFullDay
        case temperature, temperatureApparent, dewPoint, humidity
        case windSpeed, windDirection, windGust, pressureSeaLevel, pressureSurfaceLevel
        case precipitationIntensity, precipitationProbability, precipitationType
        case rainIntensity, freezingRainIntensity, sleetIntensity, snowIntensity
        case snowAccumulation, snowAccumulationLwe, iceAccumulation, iceAccumulationLwe
        case sleetAccumulation, sleetAccumulationLwe
        case cloudBase, cloudCeiling, cloudCover, visibility
        case uvIndex, uvHealthConcern, thunderstormProbability
        case evapotranspiration, ezHeatStressIndex, moonPhase
        case weatherCode
    }
}
