import SwiftUI

// Horizontal daily forecast strip for the main weather screen.
// Compact cards stay minimal; the detail sheet owns the full daily provider data.
struct DailyForecastStrip: View {
    let days: [DailyWeatherData]
    let rangeBounds: ClosedRange<Double>?
    var onSelect: (DailyWeatherData) -> Void = { _ in }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text("Daily Forecast")
                    .font(.headline.weight(.semibold))

                Text("\(days.count) days")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer(minLength: 0)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 8) {
                    ForEach(days) { day in
                        Button {
                            onSelect(day)
                        } label: {
                            DailyForecastCompactCard(data: day, rangeBounds: rangeBounds)
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint("Shows detailed daily forecast")
                    }
                }
                .padding(.vertical, 1)
            }
        }
    }
}
