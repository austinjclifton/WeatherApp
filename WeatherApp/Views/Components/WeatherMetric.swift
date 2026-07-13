import SwiftUI

// Compact metric model used by current-weather dashboard summaries.
// Detailed forecast rows use WeatherDetail so dense sheet content can evolve independently.
struct WeatherMetric: Identifiable {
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
        tint: Color
    ) {
        self.id = id
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.symbolName = symbolName
        self.tint = tint
    }
}
