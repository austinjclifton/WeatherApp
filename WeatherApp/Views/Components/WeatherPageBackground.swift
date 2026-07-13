import SwiftUI

// Shared background layer for weather screens.
// Accent tint lets each forecast section feel related while preserving the same base palette.
struct WeatherPageBackground: View {
    let accent: Color

    var body: some View {
        ZStack {
            WeatherDesign.navyBase

            LinearGradient(
                colors: [
                    WeatherDesign.navyTop,
                    WeatherDesign.navyBase
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            LinearGradient(
                colors: [
                    accent.opacity(0.22),
                    WeatherDesign.aquaAccent.opacity(0.06),
                    Color.clear
                ],
                startPoint: .top,
                endPoint: .center
            )
            // The accent wash stays subtle so foreground cards retain contrast.
            .blendMode(.screen)
            .opacity(0.5)
        }
        .ignoresSafeArea()
    }
}
