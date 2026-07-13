import Foundation
import CoreLocation
import OSLog

enum WeatherError: Error {
    case invalidURL
    case requestFailed
    case decodingFailed
    case noLocation
    case badResponse
    case configurationMissing
}

struct WeatherService {
    /// Human-readable breakdown of a `DecodingError` without logging the response body.
    private static func describe(_ error: DecodingError) -> String {
        switch error {
        case .typeMismatch(let type, let context):
            return "typeMismatch: expected \(type) at \(codingPath(context.codingPath)) - \(context.debugDescription)"
        case .valueNotFound(let type, let context):
            return "valueNotFound: \(type) at \(codingPath(context.codingPath)) - \(context.debugDescription)"
        case .keyNotFound(let key, let context):
            return "keyNotFound: '\(key.stringValue)' at \(codingPath(context.codingPath)) - \(context.debugDescription)"
        case .dataCorrupted(let context):
            return "dataCorrupted at \(codingPath(context.codingPath)) - \(context.debugDescription)"
        @unknown default:
            return "unknown DecodingError"
        }
    }

    private static func codingPath(_ path: [CodingKey]) -> String {
        if path.isEmpty { return "<root>" }
        return path.map { $0.intValue.map(String.init) ?? $0.stringValue }.joined(separator: ".")
    }

    private static func httpFailureReason(statusCode: Int) -> String {
        switch statusCode {
        case 408:
            return "timeout"
        case 429:
            return "rateLimited"
        case 500...599:
            return "serviceUnavailable"
        default:
            return "httpStatus"
        }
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
            AppLog.network.error("Weather API request failed: reason=missingBackendBaseURL")
            return
        }

        let urlString = "\(baseURL)/weather?latitude=\(latitude)&longitude=\(longitude)&fields=\(fieldsString)&timesteps=\(timesteps)&units=\(units)"

        guard let url = URL(string: urlString) else {
            completion(.failure(.invalidURL))
            AppLog.network.error("Weather API request failed: timestep=\(timesteps, privacy: .public) reason=invalidURL")
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                let detail = error.localizedDescription
                AppLog.network.error("Weather API request failed: timestep=\(timesteps, privacy: .public) reason=transport detail=\(detail, privacy: .public)")
                completion(.failure(.requestFailed))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                AppLog.network.error("Weather API request failed: timestep=\(timesteps, privacy: .public) reason=badResponse")
                completion(.failure(.badResponse))
                return
            }

            let cacheHeader = httpResponse.value(forHTTPHeaderField: "X-Weather-Cache") ?? "unknown"
            let providerCallHeader = httpResponse.value(forHTTPHeaderField: "X-Provider-Call") ?? "unknown"

            guard 200...299 ~= httpResponse.statusCode else {
                let reason = Self.httpFailureReason(statusCode: httpResponse.statusCode)
                let bodyBytes = data?.count ?? 0
                AppLog.network.error("Weather API request failed: timestep=\(timesteps, privacy: .public) status=\(httpResponse.statusCode, privacy: .public) reason=\(reason, privacy: .public) cache=\(cacheHeader, privacy: .public) providerCall=\(providerCallHeader, privacy: .public) bodyBytes=\(bodyBytes, privacy: .public)")
                completion(.failure(.badResponse))
                return
            }

            guard let data = data else {
                AppLog.network.error("Weather API request failed: timestep=\(timesteps, privacy: .public) reason=missingBody cache=\(cacheHeader, privacy: .public) providerCall=\(providerCallHeader, privacy: .public)")
                completion(.failure(.requestFailed))
                return
            }

            AppLog.network.debug("Weather API response received: timestep=\(timesteps, privacy: .public) status=\(httpResponse.statusCode, privacy: .public) cache=\(cacheHeader, privacy: .public) providerCall=\(providerCallHeader, privacy: .public) bytes=\(data.count, privacy: .public)")

            do {
                let responseData = try JSONDecoder().decode(WeatherResponse.self, from: data)
                let intervals = responseData.data.timelines.first?.intervals ?? []
                completion(.success(intervals))
            } catch {
                if let decodingError = error as? DecodingError {
                    let detail = Self.describe(decodingError)
                    AppLog.network.error("Weather API decode failed: timestep=\(timesteps, privacy: .public) detail=\(detail, privacy: .public) bytes=\(data.count, privacy: .public)")
                } else {
                    let detail = String(describing: error)
                    AppLog.network.error("Weather API decode failed: timestep=\(timesteps, privacy: .public) detail=\(detail, privacy: .public) bytes=\(data.count, privacy: .public)")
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
            "evapotranspiration", "ezHeatStressIndex",
            "weatherCode"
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
                        ezHeatStressIndex: interval.values.ezHeatStressIndex,
                        weatherCode: interval.values.weatherCode
                    )
                }
                completion(.success(hourlyData))

            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
