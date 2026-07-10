# TomorrowWeatherApp

A Swift-based weather application that provides both daily and hourly weather data using the Tomorrow\.io API. The app leverages Core Location to fetch the user's current location and makes API calls only when the user moves a significant distance or upon the initial launch.

---

## 📦 Project Structure

```
TomorrowWeatherApp/
├── Models/
│   ├── DailyWeatherData.swift
│   ├── HourlyWeatherData.swift
│   └── WeatherDataModel.swift
├── ViewModels/
│   └── WeatherViewModel.swift
├── Utilities/
│   ├── Constants.swift
│   ├── LocationManager.swift
│   └── WeatherService.swift
├── Views/
│   ├── ContentView.swift
│   ├── DailyWeatherView.swift
│   └── HourlyWeatherView.swift
├── WeatherAppApp.swift
└── README.md
```

---

## 🗂️ File Descriptions

### Models

* **DailyWeatherData.swift**: Defines the structure for daily weather data including properties such as `temperatureMax`, `temperatureMin`, `sunriseTime`, and `sunsetTime`.
* **HourlyWeatherData.swift**: Defines the structure for hourly weather data including properties like `temperature`, `uvIndex`, and `windSpeed`.
* **WeatherDataModel.swift**: Combines both daily and hourly data models, providing a unified data structure for API responses.

### ViewModels

* **WeatherViewModel.swift**: Handles all weather data fetching, storing, and state management. It uses the `WeatherService` for data retrieval and stores the data to avoid unnecessary API calls within the same session.

### Utilities

* **Constants.swift**: Exposes the backend proxy base URL. The value is sourced from `AppConfig.backendBaseURL`, which reads `BACKEND_BASE_URL` from `Info.plist` (substituted from `Config.xcconfig` at build time). **This file holds no provider API keys** — all provider traffic is routed through the backend proxy.
* **LocationManager.swift**: Handles location updates, determines significant distance changes, and broadcasts notifications when a significant change is detected.
* **WeatherService.swift**: Handles the API requests for both daily and hourly data. Ensures that data is only fetched when necessary to avoid excessive API calls.

### Views

* **ContentView\.swift**: The main entry point of the app. Displays the `DailyWeatherView` and `HourlyWeatherView` based on the selected tab. It listens for location change notifications to trigger data fetching.
* **DailyWeatherView\.swift**: Displays daily weather data. Only fetches data if it is not already available or if the location has changed significantly.
* **HourlyWeatherView\.swift**: Displays hourly weather data with similar logic as `DailyWeatherView.swift`.

---

## ✅ Setup and Installation

1. **Clone the repository:**

   ```bash
   git clone https://github.com/yourusername/TomorrowWeatherApp.git
   cd TomorrowWeatherApp
   ```

2. **Open the project in Xcode:**

   * Ensure you have the latest version of Xcode installed.
   * Open `TomorrowWeatherApp.xcodeproj`.

3. **Configure the backend proxy URL:**

   * Open `Config.xcconfig` at the project root.
   * Set `BACKEND_BASE_URL` to your backend weather proxy URL.
     * Local development default: `http://127.0.0.1:8787` (the `wrangler dev` server).
     * Production: the deployed Cloudflare Worker URL, e.g. `https://weather-proxy.<your-subdomain>.workers.dev`.
   * The iOS app reads this value at runtime through `AppConfig.backendBaseURL`. The key is injected into `Info.plist` at build time via `$(BACKEND_BASE_URL)`.
   * **Do not put any provider API key in this file or in `Constants.swift`.** The iOS bundle is shipped to end users; any key committed here would be public.

4. **Configure the Tomorrow\.io key on the backend:**

   * The Tomorrow\.io API key belongs **only** in the Cloudflare Worker's secret store (or in `backend/weather-proxy/.dev.vars` for local development). It must never appear in the iOS app.
   * Local development: create `backend/weather-proxy/.dev.vars` with `TOMORROW_IO_API_KEY=<your key>`. The `.gitignore` already excludes this file.
   * Production:
     ```sh
     cd backend/weather-proxy
     wrangler secret put TOMORROW_IO_API_KEY
     ```
   * Rotate the previous key (the one this app used to ship in source) at https://app.tomorrow.io before going to production.

5. **Run the backend locally (optional for iOS-only builds):**

   ```sh
   cd backend/weather-proxy
   wrangler dev
   ```

   The default port is `http://127.0.0.1:8787`, which matches the default `BACKEND_BASE_URL` in `Config.xcconfig`.

6. **Build and Run the App:**

   * Select a simulator or a physical device.
   * Press `Cmd + R` to build and run.

---

## 🌟 Features

* Fetches weather data only when the user moves more than 2500 meters to avoid excessive API calls.
* Efficient data handling by caching data during the session and preventing unnecessary calls.
* Real-time weather data with separate views for daily and hourly data.

---

## 🔐 Security Notes

* The iOS app **does not store any provider API keys** — neither Tomorrow\.io nor any future AI provider (GPT, OpenAI, Anthropic, etc.).
* The Tomorrow\.io key is held in the Cloudflare Worker's secret store (or in `backend/weather-proxy/.dev.vars` for local dev only).
* `backend/weather-proxy/.dev.vars` is listed in `.gitignore` and must never be committed. If you ever accidentally commit a key, rotate it immediately at the provider.
* Any GPT / OpenAI / AI provider key must follow the same pattern as the Tomorrow\.io key: live on the backend only, never in the iOS bundle, never in `Config.xcconfig`, never in `Constants.swift`, never in `Info.plist`.
* If you add a future AI summary endpoint, it goes on the backend (`/v1/summarize` in the same Cloudflare Worker) — not in the iOS app.

---

## ⚡ Optimization Considerations

* Implementing a splash screen to handle initial data load delays.
* Storing data persistently to maintain data across app restarts.
* Integrating error handling to manage API call failures and notify the user.

---
