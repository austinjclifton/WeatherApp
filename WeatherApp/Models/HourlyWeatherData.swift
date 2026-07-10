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
    let windSpeed: Double?               // Wind speed in km/h
    let windDirection: Double?           // Wind direction in degrees
    let windGust: Double?                // Wind gust in km/h
    let pressureSeaLevel: Double?        // Sea level pressure in hPa
    let pressureSurfaceLevel: Double?    // Surface level pressure in hPa

    /// Precipitation Data
    let precipitationIntensity: Double?  // Precipitation intensity in mm/hr
    let precipitationProbability: Int?   // Precipitation probability percentage
    let precipitationType: Int?          // Precipitation type (1: Rain, 2: Snow, etc.)
    let rainIntensity: Double?           // Rain intensity in mm/hr
    let freezingRainIntensity: Double?   // Freezing rain intensity in mm/hr
    let sleetIntensity: Double?          // Sleet intensity in mm/hr
    let snowIntensity: Double?           // Snow intensity in mm/hr

    /// Accumulation Data
    let snowAccumulation: Double?        // Snow accumulation in mm
    let snowAccumulationLwe: Double?     // Liquid water equivalent of snow accumulation in mm
    let iceAccumulation: Double?         // Ice accumulation in mm
    let iceAccumulationLwe: Double?      // Liquid water equivalent of ice accumulation in mm
    let sleetAccumulation: Double?       // Sleet accumulation in mm
    let sleetAccumulationLwe: Double?    // Liquid water equivalent of sleet accumulation in mm

    /// Cloud and Visibility Data
    let cloudBase: Double?               // Cloud base height in km
    let cloudCeiling: Double?            // Cloud ceiling height in km
    let cloudCover: Double?              // Cloud cover percentage 0-100. Tomorrow.io returns fractional values like 25.08, so this is Double, not Int.
    let visibility: Double?              // Visibility distance in km

    /// UV and Heat Stress Data
    let uvIndex: Int?                    // UV index
    let uvHealthConcern: Int?            // UV health concern level
    let thunderstormProbability: Int?    // Thunderstorm probability percentage
    let evapotranspiration: Double?      // Evapotranspiration in mm
    let ezHeatStressIndex: Double?       // Ezra-Zohar heat stress index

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
    }
}
