import Foundation
import CoreLocation
import SwiftUI

extension Notification.Name {
    static let initialLocationFetched = Notification.Name("initialLocationFetched")
    static let significantLocationChange = Notification.Name("significantLocationChange")
}

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private var locationManager = CLLocationManager()
    private let geocoder = CLGeocoder()
    private var lastKnownLocation: CLLocation?

    @Published var userLocation: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus?
    @Published var locationName: String = "Unknown Location"

    private let minimumDistanceChange: Double = 500.0

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        locationManager.distanceFilter = minimumDistanceChange

        self.authorizationStatus = locationManager.authorizationStatus

        if authorizationStatus == .notDetermined {
            requestLocationPermission()
        }
    } //override init()

    func requestLocationPermission() {
        locationManager.requestWhenInUseAuthorization()
    }

    func startUpdatingLocation() {
        locationManager.startUpdatingLocation()
    }

    func stopUpdatingLocation() {
        locationManager.stopUpdatingLocation()
    }

    private func fetchLocationName(from location: CLLocation) {
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            guard let self = self else { return }
            if let error = error {
                self.locationName = "Unknown Location"
                return
            }

            if let placemark = placemarks?.first {
                let city = placemark.locality ?? "Unknown City"
                let state = placemark.administrativeArea ?? "Unknown State"
                self.locationName = "\(city), \(state)"
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }

        let distanceMoved = lastKnownLocation?.distance(from: location) ?? Double.greatestFiniteMagnitude

        if lastKnownLocation == nil {
            lastKnownLocation = location
            NotificationCenter.default.post(name: .initialLocationFetched, object: location)
            fetchLocationName(from: location)
            return
        }

        if distanceMoved >= minimumDistanceChange {
            print("📍 LocationManager: Significant location change detected (\(distanceMoved) meters).")
            
            lastKnownLocation = location
            NotificationCenter.default.post(name: .significantLocationChange, object: location)
            fetchLocationName(from: location)
        }
    }

    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        self.authorizationStatus = status

        switch status {
            case .authorizedWhenInUse, .authorizedAlways:
                startUpdatingLocation()
            case .denied, .restricted:
                userLocation = nil
            case .notDetermined:
                requestLocationPermission()
            @unknown default:
                break
        }
    }
}
