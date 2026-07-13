import Foundation
import OSLog

enum AppLog {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "WeatherApp"

    static let weather = Logger(subsystem: subsystem, category: "Weather")
    static let network = Logger(subsystem: subsystem, category: "WeatherAPI")
    static let location = Logger(subsystem: subsystem, category: "Location")
}
