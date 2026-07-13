import SwiftUI

// Shared divider and surface styling for forecast cards and panels.
// The modifier keeps card backgrounds, borders, and padding consistent across weather components.
struct InlineWeatherDivider: View {
    var body: some View {
        Rectangle()
            .fill(WeatherDesign.subtleSeparator)
            .frame(height: 1)
    }
}

struct ForecastSurfaceModifier: ViewModifier {
    let padding: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: WeatherDesign.surfaceCornerRadius, style: .continuous)
                    .fill(WeatherDesign.surfaceFill)
            }
            .overlay {
                RoundedRectangle(cornerRadius: WeatherDesign.surfaceCornerRadius, style: .continuous)
                    .stroke(WeatherDesign.subtleSeparator, lineWidth: 1)
            }
    }
}

extension View {
    func forecastSurface(padding: CGFloat = WeatherDesign.surfacePadding) -> some View {
        modifier(ForecastSurfaceModifier(padding: padding))
    }
}
