import SwiftUI
import CoreLocation

struct HourlyWeatherView: View {
    @ObservedObject var viewModel: WeatherViewModel
    @EnvironmentObject var locationManager: LocationManager

    var body: some View {
        VStack {
            if viewModel.hourlyData.isEmpty {
                Text("Loading Hourly Weather Data...")
            } else {
                List(viewModel.hourlyData) { data in
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Time: \(data.startTime)")
                            .font(.headline)
                        Text("Temperature: \(String(format: "%.1f", data.temperature ?? 0.0))°C")
                        Text("Feels Like: \(String(format: "%.1f", data.temperatureApparent ?? 0.0))°C")
                        Text("Dew Point: \(String(format: "%.1f", data.dewPoint ?? 0.0))°C")
                        Text("Humidity: \(String(format: "%.0f", data.humidity ?? 0))%")
                        Text("Wind Speed: \(String(format: "%.1f", data.windSpeed ?? 0.0)) km/h")
                        Text("Wind Gust: \(String(format: "%.1f", data.windGust ?? 0.0)) km/h")
                        Text("Wind Direction: \(String(format: "%.0f", data.windDirection ?? 0.0))°")
                        Text("Pressure (Sea Level): \(String(format: "%.1f", data.pressureSeaLevel ?? 0.0)) hPa")
                        Text("Pressure (Surface): \(String(format: "%.1f", data.pressureSurfaceLevel ?? 0.0)) hPa")
                        Text("Precipitation Intensity: \(String(format: "%.1f", data.precipitationIntensity ?? 0.0)) mm/h")
                        Text("Precipitation Probability: \(data.precipitationProbability ?? 0)%")
                        Text("Precipitation Type: \(data.precipitationType ?? 0)")
                        Text("Rain Intensity: \(String(format: "%.1f", data.rainIntensity ?? 0.0)) mm/h")
                        Text("Snow Intensity: \(String(format: "%.1f", data.snowIntensity ?? 0.0)) mm/h")
                        Text("Sleet Intensity: \(String(format: "%.1f", data.sleetIntensity ?? 0.0)) mm/h")
                        Text("Freezing Rain Intensity: \(String(format: "%.1f", data.freezingRainIntensity ?? 0.0)) mm/h")
                        Text("Snow Accumulation: \(String(format: "%.1f", data.snowAccumulation ?? 0.0)) mm")
                        Text("Cloud Cover: \(String(format: "%.0f", data.cloudCover ?? 0))%")
                        Text("Cloud Base: \(String(format: "%.1f", data.cloudBase ?? 0.0)) km")
                        Text("Cloud Ceiling: \(String(format: "%.1f", data.cloudCeiling ?? 0.0)) km")
                        Text("Visibility: \(String(format: "%.1f", data.visibility ?? 0.0)) km")
                        Text("UV Index: \(data.uvIndex ?? 0)")
                        Text("UV Health Concern: \(data.uvHealthConcern ?? 0)")
                        Text("Thunderstorm Probability: \(data.thunderstormProbability ?? 0)%")
                        Text("Evapotranspiration: \(String(format: "%.1f", data.evapotranspiration ?? 0.0)) mm")
                        Text("Heat Stress Index: \(String(format: "%.1f", data.ezHeatStressIndex ?? 0.0))")
                    }
                    .padding(.vertical, 8)
                }
            }
        }
        .navigationTitle("Hourly Weather")
    }
}
