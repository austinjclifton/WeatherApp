import Foundation

/// Centralised, read-only configuration values for the app.
///
/// `baseURL` is the only network entry point. The iOS bundle no longer contains
/// any provider API keys (Tomorrow.io, and later OpenAI). The backend proxy
/// holds those keys and is reached via `AppConfig.backendBaseURL`.
struct Constants {
    /// Backend proxy base URL. Sourced from `AppConfig.backendBaseURL` (Info.plist
    /// key `BACKEND_BASE_URL`, populated from `Config.xcconfig` at build time).
    ///
    /// `WeatherService` checks for `nil` and surfaces `WeatherError.configurationMissing`
    /// if the value is missing or unresolved.
    static var baseURL: String? { AppConfig.backendBaseURL }
}
