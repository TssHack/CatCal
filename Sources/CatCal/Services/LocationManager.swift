import Foundation
import CoreLocation

struct NearestStationResult {
    let station: MetroStation
    let distanceMeters: Double

    var walkingMinutes: Int {
        max(1, Int(ceil(distanceMeters / 80.0))) // ~4.8 km/h walking speed
    }

    func formattedDistance(lang: AppLanguage) -> String {
        if distanceMeters < 1000 {
            let m = Int(round(distanceMeters))
            return lang == .fa
                ? "\(AppStrings.formatNumber(m, lang: .fa)) متر"
                : "\(m) m"
        } else {
            let km = String(format: "%.1f", distanceMeters / 1000.0)
            return lang == .fa
                ? "\(AppStrings.formatDigits(km, lang: .fa)) کیلومتر"
                : "\(km) km"
        }
    }
}

@MainActor
final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var hasAskedOnce = false

    @Published var userLocation: CLLocation? = nil
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        manager.distanceFilter = 150
        authorizationStatus = manager.authorizationStatus

        // Auto-start silently if already authorized — never asks again!
        if authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways {
            manager.startUpdatingLocation()
            if let cached = manager.location {
                userLocation = cached
            }
        }
    }

    /// Automatically uses existing permission or requests once cleanly without nagging
    func autoStartIfPossible() {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.startUpdatingLocation()
            if let cached = manager.location {
                userLocation = cached
            }
        case .notDetermined:
            if !hasAskedOnce {
                hasAskedOnce = true
                manager.requestWhenInUseAuthorization()
            }
        default:
            break
        }
    }

    func requestLocation() {
        switch manager.authorizationStatus {
        case .notDetermined:
            hasAskedOnce = true
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.startUpdatingLocation()
            if let cached = manager.location {
                userLocation = cached
            }
        default:
            break
        }
    }

    func nearestStation(
        stations: [MetroStation],
        geoById: [String: MetroStationGeo]
    ) -> NearestStationResult? {
        guard let loc = userLocation else { return nil }
        var best: NearestStationResult? = nil

        for st in stations {
            guard let geo = geoById[st.id] else { continue }
            let stLoc = CLLocation(latitude: geo.lat, longitude: geo.lng)
            let dist = loc.distance(from: stLoc)
            if best == nil || dist < best!.distanceMeters {
                best = NearestStationResult(station: st, distanceMeters: dist)
            }
        }
        return best
    }

    func distance(to geo: MetroStationGeo) -> Double? {
        guard let loc = userLocation else { return nil }
        return loc.distance(from: CLLocation(latitude: geo.lat, longitude: geo.lng))
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            self.authorizationStatus = status
            if status == .authorizedWhenInUse || status == .authorizedAlways {
                manager.startUpdatingLocation()
                if let cached = manager.location {
                    self.userLocation = cached
                }
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let latest = locations.last else { return }
        Task { @MainActor in
            self.userLocation = latest
        }
    }
}
