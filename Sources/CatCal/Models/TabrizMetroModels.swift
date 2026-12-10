import Foundation
import CoreLocation

struct TabrizMetroScheduleFile: Codable {
    let schemaVersion: Int
    let line: MetroLineMeta
    let stations: [MetroStation]
    let schedules: MetroScheduleCollection
}

struct MetroLineMeta: Codable {
    let number: Int
    let city: String
    let cityEn: String
    let nameFa: String
    let nameEn: String
    let routeFa: String
    let operatorFa: String
    let stationCount: Int
    let tripDurationMinutes: Int
}

struct MetroStation: Codable, Identifiable, Hashable {
    let index: Int
    let id: String
    let nameFa: String
    let nameEn: String
    let isHub: Bool?

    var isTransferHub: Bool { isHub ?? false }

    func localizedName(lang: AppLanguage) -> String {
        lang == .fa ? nameFa : nameEn
    }
}

struct MetroScheduleCollection: Codable {
    let weekday: MetroDaySchedule
    let holiday: MetroDaySchedule
}

struct MetroDaySchedule: Codable {
    let id: String
    let labelFa: String
    let updatedAtJalali: String
    let headwayMinutes: Int
    let directions: [String: MetroDirectionSchedule]
}

struct MetroDirectionSchedule: Codable {
    let firstDeparture: String
    let lastDeparture: String
    let tripCount: Int
    let trips: [[String]]
}

// MARK: - Geo JSON Models

struct TabrizMetroGeoFile: Codable {
    let schemaVersion: Int
    let attribution: String
    let stations: [MetroStationGeo]
    let shape: MetroRouteShape
}

struct MetroStationGeo: Codable, Identifiable {
    let id: String
    let lat: Double
    let lng: Double
    let osmName: String
    let verified: Bool

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: lat, longitude: lng)
    }
}

struct MetroRouteShape: Codable {
    let points: [[Double]]

    var coordinates: [CLLocationCoordinate2D] {
        points.compactMap { pair in
            guard pair.count >= 2 else { return nil }
            return CLLocationCoordinate2D(latitude: pair[0], longitude: pair[1])
        }
    }
}

// MARK: - Runtime Enums & Results

enum MetroDirection: String, CaseIterable, Identifiable {
    case eylGoliToNoor = "eyl-goli-to-noor"
    case noorToEylGoli = "noor-to-eyl-goli"

    var id: String { rawValue }

    func shortLabel(lang: AppLanguage) -> String {
        switch (self, lang) {
        case (.eylGoliToNoor, .fa): return "ائل گؤلی ← نور"
        case (.noorToEylGoli, .fa): return "نور ← ائل گؤلی"
        case (.eylGoliToNoor, .en): return "Eyl Goli → Noor"
        case (.noorToEylGoli, .en): return "Noor → Eyl Goli"
        }
    }
}

enum MetroScheduleMode: String, CaseIterable, Identifiable {
    case auto
    case weekday
    case holiday

    var id: String { rawValue }

    func label(lang: AppLanguage) -> String {
        switch (self, lang) {
        case (.auto, .fa):    return "خودکار"
        case (.weekday, .fa): return "روز عادی"
        case (.holiday, .fa): return "جمعه / تعطیل"
        case (.auto, .en):    return "Auto"
        case (.weekday, .en): return "Weekday"
        case (.holiday, .en): return "Holiday"
        }
    }
}

struct UpcomingDeparture: Identifiable {
    let id: String
    let timeText: String
    let minutesFromNow: Int
}

struct MetroTripPlan {
    let fromStation: MetroStation
    let toStation: MetroStation
    let direction: MetroDirection
    let departureTime: String
    let arrivalTime: String
    let waitMinutes: Int
    let durationMinutes: Int
    let stopCount: Int
    let intermediateStations: [MetroStation]
}
