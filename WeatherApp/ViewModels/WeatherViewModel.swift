import SwiftUI
import CoreLocation

/// `WeatherViewModel` handles fetching and storing weather data for daily and hourly forecasts.
/// It also manages location updates and error handling.
class WeatherViewModel: ObservableObject {
    
    /// Published properties to be observed by the view
    @Published var dailyData: [DailyWeatherData] = []
    @Published var hourlyData: [HourlyWeatherData] = []
    @Published var errorMessage: String? = nil
    @Published var isLoading: Bool = false

    /// Instance of the WeatherService
    private let weatherService = WeatherService()
    /// Instance of the LocationManager
    private let locationManager = LocationManager()

    /// Fetches daily weather data for the user's current location
    func fetchDailyWeather() {
        guard let userLocation = locationManager.userLocation else {
            errorMessage = "Location not available. Ensure location permissions are granted."
            return
        }
        
        isLoading = true
        
        weatherService.fetchDailyWeather(for: userLocation) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success(let data):
                    self?.dailyData = data
                case .failure(let error):
                    self?.errorMessage = self?.handleError(error)
                }
            }
        }
    }

    /// Fetches hourly weather data for the user's current location
    func fetchHourlyWeather() {
        guard let userLocation = locationManager.userLocation else {
            errorMessage = "Location not available. Ensure location permissions are granted."
            return
        }
        
        isLoading = true
        
        weatherService.fetchHourlyWeather(for: userLocation) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success(let data):
                    self?.hourlyData = data
                case .failure(let error):
                    self?.errorMessage = self?.handleError(error)
                }
            }
        }
    }
    
    /// Initiates the process of requesting location permission and updating the location
    func requestLocationAndFetchWeather() {
        locationManager.requestLocationPermission()
        locationManager.startUpdatingLocation()
        
        // Listen for location updates and trigger weather fetches when location is available
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.fetchDailyWeather()
            self?.fetchHourlyWeather()
        }
    }
    
    /// Handles errors from the WeatherService and returns a user-friendly error message
    /// - Parameter error: The error encountered
    /// - Returns: A user-readable error message
    private func handleError(_ error: WeatherError) -> String {
        switch error {
        case .invalidURL:
            return "Failed to connect to the weather server. Check the URL or API Key."
        case .requestFailed:
            return "Network request failed. Please check your internet connection."
        case .decodingFailed:
            return "Failed to process weather data. Please try again."
        case .locationUnavailable:
            return "Unable to access location. Ensure permissions are granted."
        }
    }
}
