import SwiftUI

// Detailed metric model and factories for expanded forecast rows and detail sheets.
// The factory order controls the user-facing scan order for hourly and daily provider data.
struct WeatherDetail: Identifiable {
    let id: String
    let title: String
    let value: String
    let subtitle: String?
    let symbolName: String
    let tint: Color

    init(
        id: String,
        title: String,
        value: String,
        subtitle: String? = nil,
        symbolName: String,
        tint: Color = .secondary
    ) {
        self.id = id
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.symbolName = symbolName
        self.tint = tint
    }
}

extension WeatherDetail {

    static func hourlyDetails(for data: HourlyWeatherData) -> [WeatherDetail] {
        var items: [WeatherDetail] = []
        let condition = WeatherPresentation.hourlyCondition(for: data)

        // Canonical hourly row order: common user-facing details stay near the top, with niche provider fields lower.
        // Zero-value intensity and accumulation rows stay hidden so the sheet does not become a raw provider dump.
        items.append(WeatherDetail(id: "time", title: "Exact Time", value: WeatherPresentation.fullDateTimeLabel(for: data.startTime), symbolName: "clock.fill", tint: .secondary))
        items.append(WeatherDetail(id: "condition", title: "Condition", value: condition.title, symbolName: condition.symbolName, tint: condition.tint))

        if let temperature = WeatherPresentation.temperatureWithUnit(data.temperature) {
            items.append(WeatherDetail(id: "temperature", title: "Temperature", value: temperature, symbolName: "thermometer.medium", tint: .orange))
        }

        if let apparent = WeatherPresentation.temperatureWithUnit(data.temperatureApparent) {
            items.append(WeatherDetail(id: "feels-like", title: "Feels Like", value: apparent, symbolName: "thermometer.sun.fill", tint: .orange))
        }

        if let precipitation = WeatherPresentation.percent(data.precipitationProbability) {
            items.append(WeatherDetail(id: "precipitation-chance", title: "Precip Chance", value: precipitation, symbolName: "drop.fill", tint: .blue))
        }

        if let type = WeatherPresentation.precipitationType(data.precipitationType) {
            items.append(WeatherDetail(id: "precipitation-type", title: "Precip Type", value: type, symbolName: "cloud.rain.fill", tint: .blue))
        }

        if let intensity = WeatherPresentation.precipitationRate(data.precipitationIntensity) {
            items.append(WeatherDetail(id: "precipitation-rate", title: "Precip Rate", value: intensity, symbolName: "cloud.rain.fill", tint: .blue))
        }

        // Type-specific precipitation is only useful when the provider reports a meaningful non-zero value.
        if let rain = WeatherPresentation.precipitationRate(data.rainIntensity), (data.rainIntensity ?? 0) > 0 {
            items.append(WeatherDetail(id: "rain-intensity", title: "Rain", value: rain, symbolName: "cloud.rain.fill", tint: .blue))
        }

        if let snow = WeatherPresentation.precipitationRate(data.snowIntensity), (data.snowIntensity ?? 0) > 0 {
            items.append(WeatherDetail(id: "snow-intensity", title: "Snowfall", value: snow, symbolName: "cloud.snow.fill", tint: .cyan))
        }

        if let sleet = WeatherPresentation.precipitationRate(data.sleetIntensity), (data.sleetIntensity ?? 0) > 0 {
            items.append(WeatherDetail(id: "sleet-intensity", title: "Sleet", value: sleet, symbolName: "cloud.sleet.fill", tint: .teal))
        }

        if let freezingRain = WeatherPresentation.precipitationRate(data.freezingRainIntensity), (data.freezingRainIntensity ?? 0) > 0 {
            items.append(WeatherDetail(id: "freezing-rain-intensity", title: "Freezing Rain", value: freezingRain, symbolName: "cloud.sleet.fill", tint: .teal))
        }

        if let snow = WeatherPresentation.precipitationAmount(data.snowAccumulation), (data.snowAccumulation ?? 0) > 0 {
            items.append(WeatherDetail(id: "snow-accumulation", title: "Snow Accumulation", value: snow, symbolName: "snowflake", tint: .cyan))
        }

        if let snowLWE = WeatherPresentation.precipitationAmount(data.snowAccumulationLwe), (data.snowAccumulationLwe ?? 0) > 0 {
            items.append(WeatherDetail(id: "snow-lwe", title: "Snow Liquid Eq.", value: snowLWE, symbolName: "drop.fill", tint: .cyan))
        }

        if let sleet = WeatherPresentation.precipitationAmount(data.sleetAccumulation), (data.sleetAccumulation ?? 0) > 0 {
            items.append(WeatherDetail(id: "sleet-accumulation", title: "Sleet Accumulation", value: sleet, symbolName: "cloud.sleet.fill", tint: .teal))
        }

        if let sleetLWE = WeatherPresentation.precipitationAmount(data.sleetAccumulationLwe), (data.sleetAccumulationLwe ?? 0) > 0 {
            items.append(WeatherDetail(id: "sleet-lwe", title: "Sleet Liquid Eq.", value: sleetLWE, symbolName: "drop.fill", tint: .teal))
        }

        if let ice = WeatherPresentation.precipitationAmount(data.iceAccumulation), (data.iceAccumulation ?? 0) > 0 {
            items.append(WeatherDetail(id: "ice-accumulation", title: "Ice Accumulation", value: ice, symbolName: "cloud.hail.fill", tint: .mint))
        }

        if let iceLWE = WeatherPresentation.precipitationAmount(data.iceAccumulationLwe), (data.iceAccumulationLwe ?? 0) > 0 {
            items.append(WeatherDetail(id: "ice-lwe", title: "Ice Liquid Eq.", value: iceLWE, symbolName: "drop.fill", tint: .mint))
        }

        if let humidity = WeatherPresentation.percent(data.humidity) {
            items.append(WeatherDetail(id: "humidity", title: "Humidity", value: humidity, symbolName: "humidity.fill", tint: .blue))
        }

        if let dewPoint = WeatherPresentation.temperatureWithUnit(data.dewPoint) {
            items.append(WeatherDetail(id: "dew-point", title: "Dew Point", value: dewPoint, symbolName: "thermometer.variable", tint: .teal))
        }

        if let wind = WeatherPresentation.windSummary(speed: data.windSpeed, direction: data.windDirection) {
            items.append(WeatherDetail(id: "wind", title: "Wind", value: wind, symbolName: "wind", tint: .cyan))
        } else if let direction = WeatherPresentation.windDirection(data.windDirection) {
            items.append(WeatherDetail(id: "wind-direction", title: "Wind Direction", value: direction, subtitle: data.windDirection.map { "\(Int($0.rounded()))°" }, symbolName: "safari.fill", tint: .cyan))
        }

        if let gust = WeatherPresentation.speed(data.windGust) {
            items.append(WeatherDetail(id: "gusts", title: "Gusts", value: gust, symbolName: "tornado", tint: .teal))
        }

        if let uvIndex = data.uvIndex {
            items.append(WeatherDetail(id: "uv", title: "UV Index", value: "\(uvIndex)", subtitle: WeatherPresentation.uvConcern(data.uvHealthConcern), symbolName: "sun.max.fill", tint: .orange))
        }

        if let pressure = WeatherPresentation.pressure(data.pressureSeaLevel) {
            items.append(WeatherDetail(id: "pressure-sea", title: "Sea Pressure", value: pressure, symbolName: "gauge.with.dots.needle.bottom.50percent", tint: .mint))
        }

        if let pressure = WeatherPresentation.pressure(data.pressureSurfaceLevel) {
            items.append(WeatherDetail(id: "pressure-surface", title: "Surface Pressure", value: pressure, symbolName: "gauge.with.dots.needle.bottom.50percent", tint: .mint))
        }

        if let visibility = WeatherPresentation.distance(data.visibility) {
            items.append(WeatherDetail(id: "visibility", title: "Visibility", value: visibility, symbolName: "eye.fill", tint: .indigo))
        }

        if let cloudCover = WeatherPresentation.percent(data.cloudCover) {
            items.append(WeatherDetail(id: "cloud-cover", title: "Cloud Cover", value: cloudCover, symbolName: "cloud.fill", tint: .gray))
        }

        if let cloudBase = WeatherPresentation.distance(data.cloudBase) {
            items.append(WeatherDetail(id: "cloud-base", title: "Cloud Base", value: cloudBase, symbolName: "cloud.fill", tint: .gray))
        }

        if let cloudCeiling = WeatherPresentation.distance(data.cloudCeiling) {
            items.append(WeatherDetail(id: "cloud-ceiling", title: "Cloud Ceiling", value: cloudCeiling, symbolName: "cloud.fill", tint: .gray))
        }

        if let thunderstorm = WeatherPresentation.percent(data.thunderstormProbability) {
            items.append(WeatherDetail(id: "storm-risk", title: "Storm Risk", value: thunderstorm, symbolName: "cloud.bolt.rain.fill", tint: .purple))
        }

        if let evapotranspiration = WeatherPresentation.precipitationAmount(data.evapotranspiration) {
            items.append(WeatherDetail(id: "evapotranspiration", title: "Evapotranspiration", value: evapotranspiration, symbolName: "leaf.fill", tint: .green))
        }

        if let heatStress = WeatherPresentation.compactDecimal(data.ezHeatStressIndex) {
            items.append(WeatherDetail(id: "heat-stress", title: "Heat Stress", value: heatStress, symbolName: "heat.waves", tint: .orange))
        }

        return items
    }

    static func dailyDetails(for data: DailyWeatherData) -> [WeatherDetail] {
        var items: [WeatherDetail] = []
        let condition = WeatherPresentation.dailyCondition(for: data)

        // Canonical daily row order: headline weather details come first, specialized provider fields stay lower.
        // Keep zero accumulation fields out of the UI so dry days remain concise.
        items.append(WeatherDetail(id: "date", title: "Date", value: WeatherPresentation.fullDateLabel(for: data.startTime), symbolName: "calendar", tint: .secondary))
        items.append(WeatherDetail(id: "condition", title: "Condition", value: condition.title, symbolName: condition.symbolName, tint: condition.tint))

        if let high = WeatherPresentation.temperatureWithUnit(data.temperatureMax) {
            items.append(WeatherDetail(id: "high", title: "High", value: high, symbolName: "thermometer.sun.fill", tint: .orange))
        }

        if let low = WeatherPresentation.temperatureWithUnit(data.temperatureMin) {
            items.append(WeatherDetail(id: "low", title: "Low", value: low, symbolName: "thermometer.snowflake", tint: .blue))
        }

        if let temperature = WeatherPresentation.temperatureWithUnit(data.temperature) {
            items.append(WeatherDetail(id: "temperature", title: "Temperature", value: temperature, symbolName: "thermometer.medium", tint: .orange))
        }

        if let apparent = WeatherPresentation.temperatureWithUnit(data.temperatureApparent) {
            items.append(WeatherDetail(id: "feels-like", title: "Feels Like", value: apparent, symbolName: "thermometer.sun.fill", tint: .orange))
        }

        if let precipitation = WeatherPresentation.percent(data.precipitationProbability) {
            items.append(WeatherDetail(id: "precipitation-chance", title: "Precip Chance", value: precipitation, symbolName: "drop.fill", tint: .blue))
        }

        if let type = WeatherPresentation.precipitationType(data.precipitationType) {
            items.append(WeatherDetail(id: "precipitation-type", title: "Precip Type", value: type, symbolName: "cloud.rain.fill", tint: .blue))
        }

        if let accumulation = WeatherPresentation.precipitationAmount(data.precipitationAccumulation), data.precipitationAccumulation ?? 0 > 0 {
            items.append(WeatherDetail(id: "precipitation-total", title: "Precip Total", value: accumulation, symbolName: "cloud.rain.fill", tint: .blue))
        }

        if let snow = WeatherPresentation.precipitationAmount(data.snowAccumulation), data.snowAccumulation ?? 0 > 0 {
            items.append(WeatherDetail(id: "snow", title: "Snow", value: snow, symbolName: "snowflake", tint: .cyan))
        }

        if let snowLWE = WeatherPresentation.precipitationAmount(data.snowAccumulationLwe), data.snowAccumulationLwe ?? 0 > 0 {
            items.append(WeatherDetail(id: "snow-lwe", title: "Snow Liquid Eq.", value: snowLWE, symbolName: "drop.fill", tint: .cyan))
        }

        if let ice = WeatherPresentation.precipitationAmount(data.iceAccumulation), data.iceAccumulation ?? 0 > 0 {
            items.append(WeatherDetail(id: "ice", title: "Ice", value: ice, symbolName: "cloud.hail.fill", tint: .mint))
        }

        if let iceLWE = WeatherPresentation.precipitationAmount(data.iceAccumulationLwe), data.iceAccumulationLwe ?? 0 > 0 {
            items.append(WeatherDetail(id: "ice-lwe", title: "Ice Liquid Eq.", value: iceLWE, symbolName: "drop.fill", tint: .mint))
        }

        if let humidity = WeatherPresentation.percent(data.humidity) {
            items.append(WeatherDetail(id: "humidity", title: "Humidity", value: humidity, symbolName: "humidity.fill", tint: .blue))
        }

        if let dewPoint = WeatherPresentation.temperatureWithUnit(data.dewPoint) {
            items.append(WeatherDetail(id: "dew-point", title: "Dew Point", value: dewPoint, symbolName: "thermometer.variable", tint: .teal))
        }

        if let wind = WeatherPresentation.windSummary(speed: data.windSpeed, direction: data.windDirection) {
            items.append(WeatherDetail(id: "wind", title: "Wind", value: wind, symbolName: "wind", tint: .cyan))
        } else if let direction = WeatherPresentation.windDirection(data.windDirection) {
            items.append(WeatherDetail(id: "wind-direction", title: "Wind Direction", value: direction, subtitle: data.windDirection.map { "\(Int($0.rounded()))°" }, symbolName: "safari.fill", tint: .cyan))
        }

        if let gust = WeatherPresentation.speed(data.windGust) {
            items.append(WeatherDetail(id: "gusts", title: "Gusts", value: gust, symbolName: "tornado", tint: .teal))
        }

        if let uvIndex = data.uvIndex {
            items.append(WeatherDetail(id: "uv", title: "UV Index", value: "\(uvIndex)", subtitle: WeatherPresentation.uvConcern(data.uvHealthConcern), symbolName: "sun.max.fill", tint: .orange))
        }

        if let sunrise = WeatherPresentation.timeLabel(for: data.sunriseTime) {
            items.append(WeatherDetail(id: "sunrise", title: "Sunrise", value: sunrise, symbolName: "sunrise.fill", tint: .orange))
        }

        if let sunset = WeatherPresentation.timeLabel(for: data.sunsetTime) {
            items.append(WeatherDetail(id: "sunset", title: "Sunset", value: sunset, symbolName: "sunset.fill", tint: .pink))
        }

        if let pressure = WeatherPresentation.pressure(data.pressureSeaLevel) {
            items.append(WeatherDetail(id: "pressure-sea", title: "Sea Pressure", value: pressure, symbolName: "gauge.with.dots.needle.bottom.50percent", tint: .mint))
        }

        if let pressure = WeatherPresentation.pressure(data.pressureSurfaceLevel) {
            items.append(WeatherDetail(id: "pressure-surface", title: "Surface Pressure", value: pressure, symbolName: "gauge.with.dots.needle.bottom.50percent", tint: .mint))
        }

        if let visibility = WeatherPresentation.distance(data.visibility) {
            items.append(WeatherDetail(id: "visibility", title: "Visibility", value: visibility, symbolName: "eye.fill", tint: .indigo))
        }

        if let cloudCover = WeatherPresentation.percent(data.cloudCover) {
            items.append(WeatherDetail(id: "cloud-cover", title: "Cloud Cover", value: cloudCover, symbolName: "cloud.fill", tint: .gray))
        }

        if let cloudBase = WeatherPresentation.distance(data.cloudBase) {
            items.append(WeatherDetail(id: "cloud-base", title: "Cloud Base", value: cloudBase, symbolName: "cloud.fill", tint: .gray))
        }

        if let cloudCeiling = WeatherPresentation.distance(data.cloudCeiling) {
            items.append(WeatherDetail(id: "cloud-ceiling", title: "Cloud Ceiling", value: cloudCeiling, symbolName: "cloud.fill", tint: .gray))
        }

        if let thunderstorm = WeatherPresentation.percent(data.thunderstormProbability) {
            items.append(WeatherDetail(id: "storm-risk", title: "Storm Risk", value: thunderstorm, symbolName: "cloud.bolt.rain.fill", tint: .purple))
        }

        if let moonPhase = WeatherPresentation.moonPhase(data.moonPhase) {
            items.append(WeatherDetail(id: "moon-phase", title: "Moon Phase", value: moonPhase, symbolName: "moon.fill", tint: .indigo))
        }

        if let evapotranspiration = WeatherPresentation.precipitationAmount(data.evapotranspiration) {
            items.append(WeatherDetail(id: "evapotranspiration", title: "Evapotranspiration", value: evapotranspiration, symbolName: "leaf.fill", tint: .green))
        }

        if let heatStress = WeatherPresentation.compactDecimal(data.ezHeatStressIndex) {
            items.append(WeatherDetail(id: "heat-stress", title: "Heat Stress", value: heatStress, symbolName: "heat.waves", tint: .orange))
        }

        return items
    }
}
