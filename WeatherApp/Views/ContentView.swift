import SwiftUI
import CoreLocation

struct ContentView: View {
    @EnvironmentObject var locationManager: LocationManager
    @StateObject private var viewModel = WeatherViewModel()
    @State private var selectedTab: Tab = .daily

    enum Tab {
        case daily, hourly
    }

    var body: some View {
        ZStack {
            Group {
                switch selectedTab {
                case .daily:
                    DailyWeatherView(viewModel: viewModel)
                case .hourly:
                    HourlyWeatherView(viewModel: viewModel)
                }
            }
            .edgesIgnoringSafeArea(.all)

            VStack {
                Spacer()

                // location name
                Text(locationManager.locationName)
                    .font(.headline)
                    .foregroundColor(.black)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.gray.opacity(0.8))
                    .cornerRadius(16)

                // floating tab bar with hourly and daily tabs
                FloatingTabBar(selectedTab: $selectedTab)
                    .padding(.bottom, 16)
            }
        }
        .onAppear {
            setupObservers()
        }
    }

    // set up observers for location change notifications
    private func setupObservers() {
        NotificationCenter.default.addObserver(forName: .initialLocationFetched, object: nil, queue: .main) { notification in
            guard let location = notification.object as? CLLocation else { return }
            print("📡 ContentView: Initial location fetched successfully.")
            viewModel.fetchAllWeatherData(location: location)
        }

        NotificationCenter.default.addObserver(forName: .significantLocationChange, object: nil, queue: .main) { notification in
            guard let location = notification.object as? CLLocation else { return }
            print("📡 ContentView: Significant location change detected.")
            viewModel.fetchAllWeatherData(location: location)
        }
    }
}



struct FloatingTabBar: View {
    @Binding var selectedTab: ContentView.Tab
    
    var body: some View {
        HStack(spacing: 16) {
            TabButton(icon: "calendar", tab: .daily, selectedTab: $selectedTab)
            TabButton(icon: "clock", tab: .hourly, selectedTab: $selectedTab)
        }
        .frame(width: 200, height: 45)
        .background(Color.white)
        .cornerRadius(20)
    }
}

struct TabButton: View {
    var icon: String
    var tab: ContentView.Tab
    @Binding var selectedTab: ContentView.Tab

    var body: some View {
        Button(action: {
            selectedTab = tab
        }) {
            ZStack {
                if selectedTab == tab {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.blue.opacity(0.2))
                        .frame(height: 45)
                }

                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(selectedTab == tab ? .blue : .black)
                    .padding(.horizontal, 20)
            }
        }
    }
}
