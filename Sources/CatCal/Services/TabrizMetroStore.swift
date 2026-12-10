import Foundation
import CoreLocation

@MainActor
final class TabrizMetroStore: ObservableObject {
    @Published private(set) var scheduleData: TabrizMetroScheduleFile?
    @Published private(set) var geoData: TabrizMetroGeoFile?
    @Published private(set) var geoById: [String: MetroStationGeo] = [:]

    init() {
        loadBundledMetroData()
    }

    private func loadBundledMetroData() {
        if let url = Bundle.catCalResources.url(forResource: "tabriz_metro_schedules", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode(TabrizMetroScheduleFile.self, from: data) {
            self.scheduleData = decoded
        }

        if let url = Bundle.catCalResources.url(forResource: "tabriz_metro_geo", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode(TabrizMetroGeoFile.self, from: data) {
            self.geoData = decoded
            self.geoById = Dictionary(uniqueKeysWithValues: decoded.stations.map { ($0.id, $0) })
        }
    }

    var stations: [MetroStation] {
        scheduleData?.stations ?? []
    }

    var routeCoordinates: [CLLocationCoordinate2D] {
        geoData?.shape.coordinates ?? []
    }

    func activeSchedule(mode: MetroScheduleMode, isHolidayToday: Bool) -> MetroDaySchedule? {
        guard let schedules = scheduleData?.schedules else { return nil }
        switch mode {
        case .auto:
            return isHolidayToday ? schedules.holiday : schedules.weekday
        case .weekday:
            return schedules.weekday
        case .holiday:
            return schedules.holiday
        }
    }

    func upcomingDepartures(
        stationIndex: Int,
        direction: MetroDirection,
        mode: MetroScheduleMode,
        isHolidayToday: Bool,
        now: Date = Date(),
        limit: Int = 5
    ) -> [UpcomingDeparture] {
        guard let daySchedule = activeSchedule(mode: mode, isHolidayToday: isHolidayToday),
              let dirSchedule = daySchedule.directions[direction.rawValue],
              stationIndex >= 0 && stationIndex < 18 else {
            return []
        }

        let nowMin = minutesSinceMidnight(for: now)
        var results: [UpcomingDeparture] = []

        for (idx, trip) in dirSchedule.trips.enumerated() {
            guard stationIndex < trip.count else { continue }
            let timeStr = trip[stationIndex]
            let tripMin = parseMinutes(timeStr)
            if tripMin >= nowMin {
                results.append(
                    UpcomingDeparture(
                        id: "\(direction.rawValue)-\(idx)-\(timeStr)",
                        timeText: timeStr,
                        minutesFromNow: tripMin - nowMin
                    )
                )
                if results.count >= limit { break }
            }
        }
        return results
    }

    func planTrip(
        fromIndex: Int,
        toIndex: Int,
        mode: MetroScheduleMode,
        isHolidayToday: Bool,
        now: Date = Date()
    ) -> MetroTripPlan? {
        guard fromIndex != toIndex,
              fromIndex >= 0, toIndex >= 0,
              fromIndex < stations.count, toIndex < stations.count,
              let daySchedule = activeSchedule(mode: mode, isHolidayToday: isHolidayToday) else {
            return nil
        }

        let direction: MetroDirection = toIndex > fromIndex ? .eylGoliToNoor : .noorToEylGoli
        guard let dirSchedule = daySchedule.directions[direction.rawValue] else { return nil }

        let nowMin = minutesSinceMidnight(for: now)
        let matchingTrip = dirSchedule.trips.first { trip in
            guard fromIndex < trip.count, toIndex < trip.count else { return false }
            return parseMinutes(trip[fromIndex]) >= nowMin
        } ?? dirSchedule.trips.first

        guard let trip = matchingTrip else { return nil }

        let depStr = trip[fromIndex]
        let arrStr = trip[toIndex]
        let depMin = parseMinutes(depStr)
        let arrMin = parseMinutes(arrStr)
        let wait = depMin >= nowMin ? (depMin - nowMin) : (24 * 60 - nowMin + depMin)

        let step = toIndex > fromIndex ? 1 : -1
        let intermediates = stride(from: fromIndex, through: toIndex, by: step).map { stations[$0] }

        return MetroTripPlan(
            fromStation: stations[fromIndex],
            toStation: stations[toIndex],
            direction: direction,
            departureTime: depStr,
            arrivalTime: arrStr,
            waitMinutes: wait,
            durationMinutes: max(1, arrMin - depMin),
            stopCount: abs(toIndex - fromIndex),
            intermediateStations: intermediates
        )
    }

    private func minutesSinceMidnight(for date: Date) -> Int {
        let cal = JalaliCalendarEngine.gregorianCalendar
        let c = cal.dateComponents([.hour, .minute], from: date)
        return (c.hour ?? 0) * 60 + (c.minute ?? 0)
    }

    private func parseMinutes(_ hhmm: String) -> Int {
        let parts = hhmm.split(separator: ":")
        guard parts.count == 2, let h = Int(parts[0]), let m = Int(parts[1]) else { return 0 }
        return h * 60 + m
    }
}
