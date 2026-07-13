import SwiftUI

// Shared temperature range visualization for daily forecast cards.
// It maps a day's low/high into the full forecast bounds so rows are comparable.
struct TemperatureRangeBar: View {
    let low: Double
    let high: Double
    let bounds: ClosedRange<Double>

    var body: some View {
        GeometryReader { proxy in
            let width = max(proxy.size.width, 1)
            let values = positions(width: width)

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.12))

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [Color.blue.opacity(0.7), Color.orange.opacity(0.78)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: values.width)
                    .offset(x: values.offset)
            }
        }
        .frame(height: 7)
    }

    private func positions(width: CGFloat) -> (offset: CGFloat, width: CGFloat) {
        // Normalize provider values against the shared forecast span, ordering defensively if low/high arrive swapped.
        let lowerBound = bounds.lowerBound
        let upperBound = bounds.upperBound
        let orderedLow = min(low, high)
        let orderedHigh = max(low, high)
        let span = upperBound - lowerBound

        guard span > .ulpOfOne else {
            // Degenerate forecast spans still get a centered visible indicator instead of a zero-width bar.
            let activeWidth = min(width, max(10, width * 0.18))
            return ((width - activeWidth) / 2, activeWidth)
        }

        // Clamp ratios so outlier provider values cannot push the active segment outside the track.
        let lowerRatio = CGFloat(((orderedLow - lowerBound) / span).clamped(to: 0...1))
        let upperRatio = CGFloat(((orderedHigh - lowerBound) / span).clamped(to: 0...1))
        let rawOffset = lowerRatio * width
        // Preserve a visible segment for same-temperature or very small ranges while staying within the track.
        let rawWidth = max(10, (upperRatio - lowerRatio) * width)
        let activeWidth = min(width, rawWidth)
        let offset = min(max(0, rawOffset), max(0, width - activeWidth))

        return (offset, activeWidth)
    }
}

private extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
