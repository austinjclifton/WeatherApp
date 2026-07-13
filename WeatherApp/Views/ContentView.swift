import SwiftUI
import CoreLocation

struct ContentView: View {
    @EnvironmentObject var locationManager: LocationManager
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var viewModel = WeatherViewModel()

    var body: some View {
        ZStack {
            WeatherPageBackground(accent: backgroundAccent)

            VStack(spacing: 0) {
                if let errorMessage = viewModel.errorMessage {
                    WeatherErrorBanner(message: errorMessage)
                        .padding(.horizontal, WeatherDesign.pagePadding)
                        .padding(.top, 10)
                        .padding(.bottom, 6)
                }

                content
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .onAppear {
            refreshWeatherIfLocationExists()
        }
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase == .active else { return }
            refreshWeatherIfLocationExists()
        }
        .onReceive(NotificationCenter.default.publisher(for: .initialLocationFetched)) { notification in
            fetchWeather(from: notification)
        }
        .onReceive(NotificationCenter.default.publisher(for: .significantLocationChange)) { notification in
            viewModel.resetData()
            fetchWeather(from: notification, forceRefresh: true)
        }
        .preferredColorScheme(.dark)
        .tint(WeatherDesign.aquaAccent)
    }

    private var backgroundAccent: Color {
        WeatherPresentation.hourlyCondition(for: viewModel.hourlyData.first).tint
    }

    @ViewBuilder
    private var content: some View {
        RightNowWeatherView(viewModel: viewModel, locationName: locationManager.locationName)
    }

    private func refreshWeatherIfLocationExists() {
        guard let location = locationManager.userLocation else { return }
        viewModel.fetchAllWeatherData(location: location)
    }

    private func fetchWeather(from notification: Notification, forceRefresh: Bool = false) {
        guard let location = notification.object as? CLLocation else { return }
        viewModel.fetchAllWeatherData(location: location, forceRefresh: forceRefresh)
    }
}
