import SwiftUI
import CoreLocation
import OSLog

/// ViewModel responsible for fetching and storing weather data
/// - Handles both daily and hourly weather data
/// - Prevents unnecessary API calls by storing data and checking before fetching
class WeatherViewModel: ObservableObject {
    
    @Published var dailyData: [DailyWeatherData] = []
    @Published var hourlyData: [HourlyWeatherData] = []
    @Published var errorMessage: String? = nil

    private let service = WeatherService()
    private var lastFetchedLocation: CLLocation?
    private var lastSuccessfulFetchAt: Date?
    private var isDailyDataLoaded = false
    private var isHourlyDataLoaded = false
    private var isDataFetching = false
    private var pendingFetchCount = 0
    private var fetchHadFailure = false
    private var activeFetchID = 0
    private let refreshInterval: TimeInterval = 15 * 60
    private let locationRefreshDistance: CLLocationDistance = 500.0

    /// Fetches all weather data for the specified location
    /// - Parameter location: User's current location
    /// - Parameter forceRefresh: Bypasses freshness checks when true.
    func fetchAllWeatherData(location: CLLocation?, forceRefresh: Bool = false) {
        guard let location = location else {
            AppLog.weather.debug("Weather refresh skipped: reason=missingLocation")
            return
        }

        guard !isDataFetching else {
            AppLog.weather.debug("Weather refresh skipped: reason=inFlight")
            return
        }

        guard let refreshReason = refreshReason(for: location, forceRefresh: forceRefresh) else {
            let age = cacheAgeDescription
            AppLog.weather.debug("Weather refresh skipped: reason=cacheFresh age=\(age, privacy: .public)")
            return
        }

        if hasMovedSignificantly(from: lastFetchedLocation, to: location) {
            AppLog.weather.info("Weather cache reset: reason=locationChanged")
            resetData()
        }

        if refreshReason == "cacheStale" {
            let age = cacheAgeDescription
            AppLog.weather.debug("Weather cache stale: attempting network refresh age=\(age, privacy: .public)")
        } else if refreshReason == "cacheMiss" {
            AppLog.weather.debug("Weather cache miss: noCompleteForecast")
        }

        AppLog.weather.info("Weather refresh started: reason=\(refreshReason, privacy: .public)")

        isDataFetching = true
        pendingFetchCount = 2
        fetchHadFailure = false
        activeFetchID += 1
        let fetchID = activeFetchID
        fetchDailyWeatherData(location: location, fetchID: fetchID)
        fetchHourlyWeatherData(location: location, fetchID: fetchID)
    }

    /// Fetches daily weather data.
    /// - Parameter location: User's current location
    private func fetchDailyWeatherData(location: CLLocation, fetchID: Int) {
        let latitude = location.coordinate.latitude
        let longitude = location.coordinate.longitude

        service.fetchDailyWeather(latitude: latitude, longitude: longitude) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                guard self.activeFetchID == fetchID else {
                    AppLog.weather.debug("Weather response ignored: reason=staleFetch segment=daily")
                    return
                }

                switch result {
                case .success(let data):
                    self.dailyData = data
                    self.isDailyDataLoaded = true
                case .failure(let error):
                    self.errorMessage = "Daily: \(error.localizedDescription)"
                    let reason = Self.logDescription(for: error)
                    AppLog.weather.error("Weather refresh failed: segment=daily reason=\(reason, privacy: .public)")
                }
                self.finishFetchRequest(location: location, succeeded: result.isSuccess)
            }
        }
    }

    /// Fetches hourly weather data.
    /// - Parameter location: User's current location
    private func fetchHourlyWeatherData(location: CLLocation, fetchID: Int) {
        let latitude = location.coordinate.latitude
        let longitude = location.coordinate.longitude

        service.fetchHourlyWeather(latitude: latitude, longitude: longitude) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                guard self.activeFetchID == fetchID else {
                    AppLog.weather.debug("Weather response ignored: reason=staleFetch segment=hourly")
                    return
                }

                switch result {
                case .success(let data):
                    self.hourlyData = data
                    self.isHourlyDataLoaded = true
                case .failure(let error):
                    self.errorMessage = "Hourly: \(error.localizedDescription)"
                    let reason = Self.logDescription(for: error)
                    AppLog.weather.error("Weather refresh failed: segment=hourly reason=\(reason, privacy: .public)")
                }
                self.finishFetchRequest(location: location, succeeded: result.isSuccess)
            }
        }
    }

    /// Clears stored data when the location changes significantly
    func resetData() {
        dailyData.removeAll()
        hourlyData.removeAll()
        isDailyDataLoaded = false
        isHourlyDataLoaded = false
        isDataFetching = false
        pendingFetchCount = 0
        fetchHadFailure = false
        activeFetchID += 1
        lastFetchedLocation = nil
        lastSuccessfulFetchAt = nil
        errorMessage = nil
    }

    private var hasCompleteForecastData: Bool {
        isDailyDataLoaded && isHourlyDataLoaded && !dailyData.isEmpty && !hourlyData.isEmpty
    }

    private func refreshReason(for location: CLLocation, forceRefresh: Bool) -> String? {
        if forceRefresh { return "forceRefresh" }
        if !hasCompleteForecastData { return "cacheMiss" }
        if isDataStale { return "cacheStale" }
        if hasMovedSignificantly(from: lastFetchedLocation, to: location) { return "locationChanged" }
        return nil
    }

    private var isDataStale: Bool {
        guard let lastSuccessfulFetchAt else { return true }
        return Date().timeIntervalSince(lastSuccessfulFetchAt) >= refreshInterval
    }

    private func hasMovedSignificantly(from previousLocation: CLLocation?, to location: CLLocation) -> Bool {
        guard let previousLocation else { return false }
        return previousLocation.distance(from: location) >= locationRefreshDistance
    }

    private func finishFetchRequest(location: CLLocation, succeeded: Bool) {
        if !succeeded {
            fetchHadFailure = true
        }

        pendingFetchCount = max(0, pendingFetchCount - 1)

        guard pendingFetchCount == 0 else { return }

        isDataFetching = false

        if !fetchHadFailure {
            lastFetchedLocation = location
            lastSuccessfulFetchAt = Date()
            errorMessage = nil
            let currentState = hourlyData.first == nil ? "missing" : "available"
            AppLog.weather.info("Weather refresh completed: source=network current=\(currentState, privacy: .public) hourlyCount=\(self.hourlyData.count, privacy: .public) dailyCount=\(self.dailyData.count, privacy: .public)")
        } else {
            let cacheState = hasCompleteForecastData ? "retained" : "unavailable"
            let age = cacheAgeDescription
            AppLog.weather.warning("Weather refresh completed with failure: cache=\(cacheState, privacy: .public) age=\(age, privacy: .public)")
        }
    }

    private var cacheAgeDescription: String {
        guard let lastSuccessfulFetchAt else { return "unknown" }
        return Self.ageDescription(Date().timeIntervalSince(lastSuccessfulFetchAt))
    }

    private static func ageDescription(_ interval: TimeInterval) -> String {
        let seconds = max(0, Int(interval.rounded()))
        if seconds < 60 { return "\(seconds)s" }

        let minutes = seconds / 60
        if minutes < 60 { return "\(minutes)m" }

        let hours = minutes / 60
        let remainingMinutes = minutes % 60
        return "\(hours)h\(remainingMinutes)m"
    }

    private static func logDescription(for error: WeatherError) -> String {
        switch error {
        case .invalidURL:
            return "invalidURL"
        case .requestFailed:
            return "requestFailed"
        case .decodingFailed:
            return "decodingFailed"
        case .noLocation:
            return "noLocation"
        case .badResponse:
            return "badResponse"
        case .configurationMissing:
            return "configurationMissing"
        }
    }
}

private extension Result {
    var isSuccess: Bool {
        if case .success = self { return true }
        return false
    }
}
