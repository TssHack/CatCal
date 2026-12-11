import SwiftUI

struct PrayerTimeItem: Identifiable {
    let id: String
    let nameFa: String
    let nameEn: String
    let icon: String
    let minutesSinceMidnight: Int

    var formattedTime: String {
        let clamped = ((minutesSinceMidnight % 1440) + 1440) % 1440
        return String(format: "%02d:%02d", clamped / 60, clamped % 60)
    }
}

/// Pure offline astronomical calculator using University of Tehran Geophysics angles
/// (Fajr: 17.7°, Sunrise: 0.833°, Maghrib: 4.5°, Midnight: Sunset->Fajr midpoint)
enum TehranPrayerCalculator {
    static func calculate(date: Date, lat: Double, lng: Double, tzHours: Double = 3.5) -> [PrayerTimeItem] {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Asia/Tehran") ?? .current
        let dayOfYear = Double(cal.ordinality(of: .day, in: .year, for: date) ?? 1)

        // Solar declination & equation of time (accurate to ~1 min)
        let gamma = 2.0 * .pi / 365.0 * (dayOfYear - 1.0)
        let eqTime = 229.18 * (
            0.000075
            + 0.001868 * cos(gamma)
            - 0.032077 * sin(gamma)
            - 0.014615 * cos(2 * gamma)
            - 0.040849 * sin(2 * gamma)
        )
        let decl = 0.006918
            - 0.399912 * cos(gamma)
            + 0.070257 * sin(gamma)
            - 0.006758 * cos(2 * gamma)
            + 0.000907 * sin(2 * gamma)
            - 0.002697 * cos(3 * gamma)
            + 0.00148 * sin(3 * gamma)

        let solarNoonMin = 720.0 - 4.0 * lng - eqTime + tzHours * 60.0

        func hourAngleMin(zenithDeg: Double) -> Double {
            let latRad = lat * .pi / 180.0
            let zenRad = zenithDeg * .pi / 180.0
            let cosH = (cos(zenRad) - sin(latRad) * sin(decl)) / (cos(latRad) * cos(decl))
            let clamped = max(-1.0, min(1.0, cosH))
            let deg = acos(clamped) * 180.0 / .pi
            return deg * 4.0
        }

        let fajr    = Int(round(solarNoonMin - hourAngleMin(zenithDeg: 90.0 + 17.7)))
        let sunrise = Int(round(solarNoonMin - hourAngleMin(zenithDeg: 90.833)))
        let dhuhr   = Int(round(solarNoonMin + 2.0))
        let sunset  = Int(round(solarNoonMin + hourAngleMin(zenithDeg: 90.833)))
        let maghrib = Int(round(solarNoonMin + hourAngleMin(zenithDeg: 90.0 + 4.5)))

        let nightLength = ((fajr + 1440) - sunset) % 1440
        let midnight = (sunset + nightLength / 2) % 1440

        return [
            PrayerTimeItem(id: "fajr",     nameFa: "اذان صبح",     nameEn: "Fajr",     icon: "moon.stars.fill", minutesSinceMidnight: fajr),
            PrayerTimeItem(id: "sunrise",  nameFa: "طلوع آفتاب",   nameEn: "Sunrise",  icon: "sunrise.fill",    minutesSinceMidnight: sunrise),
            PrayerTimeItem(id: "dhuhr",    nameFa: "اذان ظهر",     nameEn: "Dhuhr",    icon: "sun.max.fill",    minutesSinceMidnight: dhuhr),
            PrayerTimeItem(id: "sunset",   nameFa: "غروب آفتاب",   nameEn: "Sunset",   icon: "sunset.fill",     minutesSinceMidnight: sunset),
            PrayerTimeItem(id: "maghrib",  nameFa: "اذان مغرب",    nameEn: "Maghrib",  icon: "moon.fill",       minutesSinceMidnight: maghrib),
            PrayerTimeItem(id: "midnight", nameFa: "نیمه‌شب شرعی", nameEn: "Midnight", icon: "sparkles",        minutesSinceMidnight: midnight)
        ]
    }
}

struct PrayerTimesView: View {
    @EnvironmentObject private var settings: AppSettings
    @State private var selectedCity: IranCity = IranCity.defaults[0] // Tabriz default
    @State private var now: Date = Date()

    private let ticker = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    var body: some View {
        let lang = settings.language
        let times = TehranPrayerCalculator.calculate(date: now, lat: selectedCity.lat, lng: selectedCity.lng)
        let nowMin = currentMinutesSinceMidnight(now)
        let nextItem = times.first(where: { $0.minutesSinceMidnight > nowMin }) ?? times.first

        ZStack {
            PastelGlassBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // City Selector Strip
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(IranCity.defaults) { city in
                                let isSelected = city.id == selectedCity.id
                                Button {
                                    withAnimation(.spring(response: 0.25)) {
                                        selectedCity = city
                                    }
                                } label: {
                                    Text(city.localizedName(lang: lang))
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(isSelected ? .white : .primary)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(
                                            isSelected ? AnyShapeStyle(Color.accentColor) : AnyShapeStyle(.thinMaterial),
                                            in: Capsule()
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // Next Prayer Highlight Card
                    if let next = nextItem {
                        let diff = next.minutesSinceMidnight > nowMin
                            ? (next.minutesSinceMidnight - nowMin)
                            : (1440 - nowMin + next.minutesSinceMidnight)
                        let hrs = diff / 60
                        let mins = diff % 60

                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(lang == .fa ? "وقت شرعی بعدی • \(selectedCity.nameFa)" : "Next Prayer • \(selectedCity.nameEn)")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.secondary)
                                Text(lang == .fa ? next.nameFa : next.nameEn)
                                    .font(.title2.weight(.black))
                                Text(
                                    lang == .fa
                                        ? "ساعت \(AppStrings.formatDigits(next.formattedTime, lang: .fa))  (\(AppStrings.formatNumber(hrs, lang: .fa)) ساعت و \(AppStrings.formatNumber(mins, lang: .fa)) دقیقه دیگر)"
                                        : "At \(next.formattedTime) (in \(hrs)h \(mins)m)"
                                )
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.accentColor)
                            }
                            Spacer()
                            Image(systemName: next.icon)
                                .font(.largeTitle)
                                .symbolRenderingMode(.multicolor)
                        }
                        .liquidGlassCard(cornerRadius: 24, padding: 18)
                    }

                    // All 6 Times List
                    VStack(spacing: 10) {
                        ForEach(times) { item in
                            let isNext = item.id == nextItem?.id
                            HStack(spacing: 12) {
                                Image(systemName: item.icon)
                                    .font(.body.weight(.bold))
                                    .symbolRenderingMode(.multicolor)
                                    .frame(width: 34, height: 34)
                                    .background(Color.primary.opacity(0.06), in: Circle())

                                Text(lang == .fa ? item.nameFa : item.nameEn)
                                    .font(.subheadline.weight(isNext ? .black : .semibold))

                                Spacer()

                                Text(AppStrings.formatDigits(item.formattedTime, lang: lang))
                                    .font(.headline.weight(.black).monospacedDigit())
                                    .foregroundStyle(isNext ? Color.accentColor : .primary)
                            }
                            .padding(.vertical, 6)
                            .padding(.horizontal, 10)
                            .background(
                                isNext ? Color.accentColor.opacity(0.12) : Color.clear,
                                in: RoundedRectangle(cornerRadius: 14)
                            )
                        }
                    }
                    .liquidGlassCard(cornerRadius: 24, padding: 14)

                    Text(lang == .fa ? "محاسبه آفلاین بر اساس مؤسسه ژئوفیزیک دانشگاه تهران" : "Offline calculation • Institute of Geophysics, Univ. of Tehran")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .navigationTitle(lang == .fa ? "اوقات شرعی" : "Prayer Times")
        .navigationBarTitleDisplayMode(.inline)
        .onReceive(ticker) { d in now = d }
    }

    private func currentMinutesSinceMidnight(_ date: Date) -> Int {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Asia/Tehran") ?? .current
        let c = cal.dateComponents([.hour, .minute], from: date)
        return (c.hour ?? 0) * 60 + (c.minute ?? 0)
    }
}
