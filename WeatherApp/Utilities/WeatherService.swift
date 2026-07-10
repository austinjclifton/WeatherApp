import Foundation
import CoreLocation

enum WeatherError: Error {
    case invalidURL
    case requestFailed
    case decodingFailed
    case noLocation
    case badResponse
    case configurationMissing
}

struct WeatherService {
    // The iOS bundle no longer holds a provider API key. All Tomorrow.io traffic is
    // routed through the backend proxy, which injects the key server-side.

    /// Human-readable breakdown of a `DecodingError`. Used by the debug logging in
    /// `fetchWeatherData` so the on-device console shows exactly which key and at
    /// which path failed to decode.
    private static func describe(_ error: DecodingError) -> String {
        switch error {
        case .typeMismatch(let type, let context):
            return "typeMismatch: expected \(type) at \(codingPath(context.codingPath)) — \(context.debugDescription)"
        case .valueNotFound(let type, let context):
            return "valueNotFound: \(type) at \(codingPath(context.codingPath)) — \(context.debugDescription)"
        case .keyNotFound(let key, let context):
            return "keyNotFound: '\(key.stringValue)' at \(codingPath(context.codingPath)) — \(context.debugDescription)"
        case .dataCorrupted(let context):
            return "dataCorrupted at \(codingPath(context.codingPath)) — \(context.debugDescription)"
        @unknown default:
            return "unknown DecodingError"
        }
    }

    private static func codingPath(_ path: [CodingKey]) -> String {
        if path.isEmpty { return "<root>" }
        return path.map { $0.intValue.map(String.init) ?? $0.stringValue }.joined(separator: ".")
    }

    // Fetch Weather Data (Daily or Hourly)
    func fetchWeatherData(
        latitude: Double,
        longitude: Double,
        timesteps: String,
        fields: [String],
        units: String = "imperial",
        completion: @escaping (Result<[Interval], WeatherError>) -> Void
    ) {
        let fieldsString = fields.joined(separator: ",")

        guard let baseURL = Constants.baseURL, !baseURL.isEmpty else {
            completion(.failure(.configurationMissing))
            print("❌ WeatherService: BACKEND_BASE_URL is not configured. Set it in Config.xcconfig.")
            return
        }

        let urlString = "\(baseURL)/weather?latitude=\(latitude)&longitude=\(longitude)&fields=\(fieldsString)&timesteps=\(timesteps)&units=\(units)"

        guard let url = URL(string: urlString) else {
            completion(.failure(.invalidURL))
            print("❌ WeatherService: Invalid URL: \(urlString)")
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            print("📡 WeatherService URL: \(url.absoluteString)")

            if let error = error {
                print("❌ WeatherService Transport Error: \(error.localizedDescription)")
                completion(.failure(.requestFailed))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                print("❌ WeatherService: Response was not an HTTPURLResponse")
                completion(.failure(.badResponse))
                return
            }

            print("📡 WeatherService HTTP Status: \(httpResponse.statusCode)")

            guard 200...299 ~= httpResponse.statusCode else {
                completion(.failure(.badResponse))
                return
            }

            guard let data = data else {
                print("❌ WeatherService: Response body was nil")
                completion(.failure(.requestFailed))
                return
            }

            // Print the first ~2000 chars of the body so the user can see what
            // shape is actually arriving. Trim aggressively to keep the console readable.
            let previewLen = min(data.count, 2000)
            let previewData = data.prefix(previewLen)
            let previewString = String(data: previewData, encoding: .utf8) ?? "<non-utf8 body of \(data.count) bytes>"
            print("📡 WeatherService Raw Body (\(data.count) bytes, first \(previewLen)):")
            print(previewString)
            if data.count > previewLen {
                print("… [truncated, total \(data.count) bytes]")
            }

            do {
                let responseData = try JSONDecoder().decode(WeatherResponse.self, from: data)
                let intervals = responseData.data.timelines.first?.intervals ?? []
                print("✅ WeatherService Decoded \(intervals.count) intervals")
                completion(.success(intervals))
            } catch {
                print("❌ WeatherService Decoding Error: \(error)")
                if let decodingError = error as? DecodingError {
                    print("❌ WeatherService Decoding Detail: \(Self.describe(decodingError))")
                }
                completion(.failure(.decodingFailed))
            }
        }.resume()
    }

    // Fetch Daily Weather
    func fetchDailyWeather(latitude: Double, longitude: Double, completion: @escaping (Result<[DailyWeatherData], WeatherError>) -> Void) {
        let fields = [
            "temperature", "temperatureApparent", "temperatureMax", "temperatureMin",
            "dewPoint", "humidity", "windSpeed", "windDirection", "windGust",
            "pressureSeaLevel", "pressureSurfaceLevel",
            "precipitationProbability", "precipitationType", "precipitationAccumulation",
            "cloudCover", "cloudBase", "cloudCeiling", "visibility",
            "uvIndex", "uvHealthConcern", "thunderstormProbability",
            "moonPhase", "snowAccumulation", "snowAccumulationLwe",
            "iceAccumulation", "iceAccumulationLwe",
            "weatherCodeFullDay", "sunriseTime", "sunsetTime",
            "evapotranspiration", "ezHeatStressIndex"
        ]

        fetchWeatherData(latitude: latitude, longitude: longitude, timesteps: "1d", fields: fields) { result in
            switch result {
            case .success(let intervals):
                let dailyData = intervals.compactMap { interval in
                    DailyWeatherData(
                        startTime: interval.startTime,
                        temperature: interval.values.temperature,
                        temperatureApparent: interval.values.temperatureApparent,
                        temperatureMax: interval.values.temperatureMax,
                        temperatureMin: interval.values.temperatureMin,
                        dewPoint: interval.values.dewPoint,
                        humidity: interval.values.humidity,
                        windSpeed: interval.values.windSpeed,
                        windDirection: interval.values.windDirection,
                        windGust: interval.values.windGust,
                        pressureSeaLevel: interval.values.pressureSeaLevel,
                        pressureSurfaceLevel: interval.values.pressureSurfaceLevel,
                        precipitationProbability: interval.values.precipitationProbability,
                        precipitationType: interval.values.precipitationType,
                        precipitationAccumulation: interval.values.precipitationAccumulation,
                        cloudCover: interval.values.cloudCover,
                        cloudBase: interval.values.cloudBase,
                        cloudCeiling: interval.values.cloudCeiling,
                        visibility: interval.values.visibility,
                        uvIndex: interval.values.uvIndex,
                        uvHealthConcern: interval.values.uvHealthConcern,
                        thunderstormProbability: interval.values.thunderstormProbability,
                        moonPhase: interval.values.moonPhase,
                        snowAccumulation: interval.values.snowAccumulation,
                        snowAccumulationLwe: interval.values.snowAccumulationLwe,
                        iceAccumulation: interval.values.iceAccumulation,
                        iceAccumulationLwe: interval.values.iceAccumulationLwe,
                        weatherCodeFullDay: interval.values.weatherCodeFullDay,
                        sunriseTime: interval.values.sunriseTime,
                        sunsetTime: interval.values.sunsetTime,
                        evapotranspiration: interval.values.evapotranspiration,
                        ezHeatStressIndex: interval.values.ezHeatStressIndex
                    )
                }
                completion(.success(dailyData))

            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    // Fetch Hourly Weather
    func fetchHourlyWeather(latitude: Double, longitude: Double, completion: @escaping (Result<[HourlyWeatherData], WeatherError>) -> Void) {
        let fields = [
            "temperature", "temperatureApparent", "dewPoint", "humidity",
            "windSpeed", "windDirection", "windGust",
            "pressureSeaLevel", "pressureSurfaceLevel",
            "precipitationIntensity", "precipitationProbability", "precipitationType",
            "rainIntensity", "freezingRainIntensity", "sleetIntensity", "snowIntensity",
            "snowAccumulation", "snowAccumulationLwe",
            "iceAccumulation", "iceAccumulationLwe",
            "sleetAccumulation", "sleetAccumulationLwe",
            "cloudBase", "cloudCeiling", "cloudCover", "visibility",
            "uvIndex", "uvHealthConcern", "thunderstormProbability",
            "evapotranspiration", "ezHeatStressIndex"
        ]

        fetchWeatherData(latitude: latitude, longitude: longitude, timesteps: "1h", fields: fields) { result in
            switch result {
            case .success(let intervals):
                let hourlyData = intervals.compactMap { interval in
                    HourlyWeatherData(
                        startTime: interval.startTime,
                        temperature: interval.values.temperature,
                        temperatureApparent: interval.values.temperatureApparent,
                        dewPoint: interval.values.dewPoint,
                        humidity: interval.values.humidity,
                        windSpeed: interval.values.windSpeed,
                        windDirection: interval.values.windDirection,
                        windGust: interval.values.windGust,
                        pressureSeaLevel: interval.values.pressureSeaLevel,
                        pressureSurfaceLevel: interval.values.pressureSurfaceLevel,
                        precipitationIntensity: interval.values.precipitationIntensity,
                        precipitationProbability: interval.values.precipitationProbability,
                        precipitationType: interval.values.precipitationType,
                        rainIntensity: interval.values.rainIntensity,
                        freezingRainIntensity: interval.values.freezingRainIntensity,
                        sleetIntensity: interval.values.sleetIntensity,
                        snowIntensity: interval.values.snowIntensity,
                        snowAccumulation: interval.values.snowAccumulation,
                        snowAccumulationLwe: interval.values.snowAccumulationLwe,
                        iceAccumulation: interval.values.iceAccumulation,
                        iceAccumulationLwe: interval.values.iceAccumulationLwe,
                        sleetAccumulation: interval.values.sleetAccumulation,
                        sleetAccumulationLwe: interval.values.sleetAccumulationLwe,
                        cloudBase: interval.values.cloudBase,
                        cloudCeiling: interval.values.cloudCeiling,
                        cloudCover: interval.values.cloudCover,
                        visibility: interval.values.visibility,
                        uvIndex: interval.values.uvIndex,
                        uvHealthConcern: interval.values.uvHealthConcern,
                        thunderstormProbability: interval.values.thunderstormProbability,
                        evapotranspiration: interval.values.evapotranspiration,
                        ezHeatStressIndex: interval.values.ezHeatStressIndex
                    )
                }
                completion(.success(hourlyData))

            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
