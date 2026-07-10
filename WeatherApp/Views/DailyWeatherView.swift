import SwiftUI

struct DailyWeatherView: View {
    @ObservedObject var viewModel: WeatherViewModel
    @EnvironmentObject var locationManager: LocationManager

    var body: some View {
        VStack {
            if viewModel.dailyData.isEmpty {
                Text("Loading Daily Weather Data...")
            } else {
                List(viewModel.dailyData) { data in
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Date: \(data.startTime)")
                            .font(.headline)
                        Text("Temp: \(String(format: "%.1f", data.temperature ?? 0.0))°C")
                        Text("Feels Like: \(String(format: "%.1f", data.temperatureApparent ?? 0.0))°C")
                        Text("Max Temp: \(String(format: "%.1f", data.temperatureMax ?? 0.0))°C")
                        Text("Min Temp: \(String(format: "%.1f", data.temperatureMin ?? 0.0))°C")
                        Text("Dew Point: \(String(format: "%.1f", data.dewPoint ?? 0.0))°C")
                        Text("Humidity: \(String(format: "%.0f", data.humidity ?? 0))%")
                        Text("Wind Speed: \(String(format: "%.1f", data.windSpeed ?? 0.0)) km/h")
                        Text("Wind Gust: \(String(format: "%.1f", data.windGust ?? 0.0)) km/h")
                        Text("Wind Direction: \(String(format: "%.0f", data.windDirection ?? 0.0))°")
                        Text("Pressure (Sea Level): \(String(format: "%.1f", data.pressureSeaLevel ?? 0.0)) hPa")
                        Text("Pressure (Surface): \(String(format: "%.1f", data.pressureSurfaceLevel ?? 0.0)) hPa")
                        Text("Precipitation Probability: \(data.precipitationProbability ?? 0)%")
                        Text("Precipitation Type: \(data.precipitationType ?? 0)")
                        Text("Snow Accumulation: \(String(format: "%.1f", data.snowAccumulation ?? 0.0)) mm")
                        Text("Cloud Cover: \(String(format: "%.1f", data.cloudCover ?? 0.0))%")
                        Text("Cloud Base: \(String(format: "%.1f", data.cloudBase ?? 0.0)) km")
                        Text("Cloud Ceiling: \(String(format: "%.1f", data.cloudCeiling ?? 0.0)) km")
                        Text("Visibility: \(String(format: "%.1f", data.visibility ?? 0.0)) km")
                        Text("UV Index: \(data.uvIndex ?? 0)")
                        Text("UV Health Concern: \(data.uvHealthConcern ?? 0)")
                        Text("Thunderstorm Probability: \(data.thunderstormProbability ?? 0)%")
                        Text("Moon Phase: \(data.moonPhase ?? 0)")
                        Text("Evapotranspiration: \(String(format: "%.1f", data.evapotranspiration ?? 0.0)) mm")
                        Text("Heat Stress Index: \(String(format: "%.1f", data.ezHeatStressIndex ?? 0.0))")
                        Text("Sunrise: \(data.sunriseTime ?? "N/A")")
                        Text("Sunset: \(data.sunsetTime ?? "N/A")")
                    }
                    .padding(.vertical, 8)
                }
            }
        }
        .navigationTitle("Daily Weather")
    }
}
