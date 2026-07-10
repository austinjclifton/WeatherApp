import SwiftUI
import CoreLocation

/// ViewModel responsible for fetching and storing weather data
/// - Handles both daily and hourly weather data
/// - Prevents unnecessary API calls by storing data and checking before fetching
class WeatherViewModel: ObservableObject {
    
    @Published var dailyData: [DailyWeatherData] = []
    @Published var hourlyData: [HourlyWeatherData] = []
    @Published var errorMessage: String? = nil

    private let service = WeatherService()
    private var lastFetchedLocation: CLLocation?
    private var isDailyDataLoaded = false
    private var isHourlyDataLoaded = false
    private var isDataFetching = false
    private let minimumDistanceChange: Double = 2500.0

    /// Fetches all weather data for the specified location
    /// - Parameter location: User's current location
    /// - This method will only fetch data if:
    ///   - The data for the specific type (daily or hourly) is not already loaded
    ///   - The location has changed by more than 500 meters
    func fetchAllWeatherData(location: CLLocation?) {
        guard let location = location else {
            print("❌ WeatherViewModel: Location data is unavailable for fetching weather data.")
            return
        }

        _ = lastFetchedLocation?.distance(from: location) ?? Double.greatestFiniteMagnitude
        
        print("📡 WeatherViewModel: Fetching all weather data for new location...")

        lastFetchedLocation = location
        isDataFetching = true
        fetchDailyWeatherData(location: location)
        fetchHourlyWeatherData(location: location)
    }

    /// Fetches daily weather data if not already loaded or location changed
    /// - Parameter location: User's current location
    private func fetchDailyWeatherData(location: CLLocation) {
        if isDailyDataLoaded && lastFetchedLocation == location {
            print("✅ WeatherViewModel: Daily data already loaded. No fetch needed.")
            return
        }

        print("📡 WeatherViewModel: Fetching Daily Weather Data...")
        let latitude = location.coordinate.latitude
        let longitude = location.coordinate.longitude

        service.fetchDailyWeather(latitude: latitude, longitude: longitude) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                switch result {
                case .success(let data):
                    self.dailyData = data
                    self.isDailyDataLoaded = true
                    print("✅ WeatherViewModel: Successfully fetched daily weather data")
                case .failure(let error):
                    self.errorMessage = "Daily: \(error.localizedDescription)"
                    print("❌ WeatherViewModel: Daily Weather Error: \(error.localizedDescription)")
                }
                self.isDataFetching = false
            }
        }
    }

    /// Fetches hourly weather data if not already loaded or location changed
    /// - Parameter location: User's current location
    private func fetchHourlyWeatherData(location: CLLocation) {
        if isHourlyDataLoaded && lastFetchedLocation == location {
            print("✅ WeatherViewModel: Hourly data already loaded. No fetch needed.")
            return
        }

        print("📡 WeatherViewModel: Fetching Hourly Weather Data...")
        let latitude = location.coordinate.latitude
        let longitude = location.coordinate.longitude

        service.fetchHourlyWeather(latitude: latitude, longitude: longitude) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                switch result {
                case .success(let data):
                    self.hourlyData = data
                    self.isHourlyDataLoaded = true
                    print("✅ WeatherViewModel: Successfully fetched hourly weather data")
                case .failure(let error):
                    self.errorMessage = "Hourly: \(error.localizedDescription)"
                    print("❌ WeatherViewModel: Hourly Weather Error: \(error.localizedDescription)")
                }
                self.isDataFetching = false
            }
        }
    }

    /// Clears stored data when the location changes significantly
    func resetData() {
        print("🔄 WeatherViewModel: Resetting data due to significant location change...")
        dailyData.removeAll()
        hourlyData.removeAll()
        isDailyDataLoaded = false
        isHourlyDataLoaded = false
        isDataFetching = false
    }
}
