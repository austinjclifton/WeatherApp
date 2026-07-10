import Foundation

/// Reads build-time configuration injected via `Info.plist` (populated from `Config.xcconfig`).
///
/// The iOS app talks only to this backend URL. The Tomorrow.io API key lives only on the
/// backend. The OpenAI key (for the future AI summary service) will follow the same pattern
/// and never be stored in the iOS bundle.
enum AppConfig {

    /// Base URL of the backend weather proxy. The iOS app appends
    /// `/weather?latitude=…&longitude=…&fields=…&timesteps=…&units=…` to this value.
    ///
    /// The value is sourced from `BACKEND_BASE_URL` in `Info.plist`, which is substituted
    /// from `BACKEND_BASE_URL` in `Config.xcconfig` at build time.
    ///
    /// Returns `nil` if the value is missing or unresolved. Callers must handle that case —
    /// `WeatherService` surfaces it as `WeatherError.configurationMissing`.
    static var backendBaseURL: String? {
        guard let raw = Bundle.main.object(forInfoDictionaryKey: "BACKEND_BASE_URL") as? String else {
            return nil
        }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        // Detect an unresolved `$(...)` placeholder (xcconfig not wired up) and an empty string.
        guard !trimmed.isEmpty, !trimmed.contains("$(") else {
            return nil
        }
        return trimmed
    }
}
