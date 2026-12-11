import SwiftUI
import MapKit
#if canImport(UIKit)
import UIKit
#endif

struct TabrizMetroView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var holidayStore: HolidayStore
    @EnvironmentObject private var metroStore: TabrizMetroStore
    @EnvironmentObject private var locationManager: LocationManager

    var externalStationIndex: Binding<Int>? = nil

    private enum MetroTab: String, CaseIterable, Identifiable {
        case nextTrain
        case route
        case map

        var id: String { rawValue }
    }

    @State private var activeTab: MetroTab = .nextTrain
    @State private var localStationIndex: Int = 7 // Abrasan default
    @State private var userPickedStationManually = false
    @State private var direction: MetroDirection = .eylGoliToNoor
    @State private var scheduleMode: MetroScheduleMode = .auto
    @State private var fromIndex: Int = 0   // Eyl Goli
    @State private var toIndex: Int = 10    // Meydan-e Sa'at
    @State private var now: Date = Date()
    @State private var pulse = false
    @State private var walkingRoute: MKRoute? = nil
    @State private var isCalculatingWalk = false
    @State private var favoriteIndices: Set<Int> = {
        let saved = UserDefaults.standard.array(forKey: "catcal_metro_favs") as? [Int] ?? [0, 6, 7, 10]
        return Set(saved)
    }()

    @State private var mapCamera: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 38.055, longitude: 46.298),
            span: MKCoordinateSpan(latitudeDelta: 0.095, longitudeDelta: 0.165)
        )
    )

    private let ticker = Timer.publish(every: 20, on: .main, in: .common).autoconnect()

    private var selectedStationIndex: Int {
        externalStationIndex?.wrappedValue ?? localStationIndex
    }

    private func setStationIndex(_ idx: Int, manual: Bool = true) {
        if manual { userPickedStationManually = true }
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
        withAnimation(.spring(response: 0.28, dampingFraction: 0.74)) {
            if let ext = externalStationIndex {
                ext.wrappedValue = idx
            } else {
                localStationIndex = idx
            }
        }
    }

    private func toggleFavorite(_ idx: Int) {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        #endif
        withAnimation(.spring(response: 0.25)) {
            if favoriteIndices.contains(idx) {
                favoriteIndices.remove(idx)
            } else {
                favoriteIndices.insert(idx)
            }
            UserDefaults.standard.set(Array(favoriteIndices), forKey: "catcal_metro_favs")
        }
    }

    private var isHolidayToday: Bool {
        JalaliCalendarEngine.isFriday(now) || holidayStore.isOfficialHoliday(now)
    }

    var body: some View {
        let lang = settings.language
        let activeSched = metroStore.activeSchedule(mode: scheduleMode, isHolidayToday: isHolidayToday)
        let nearest = locationManager.nearestStation(stations: metroStore.stations, geoById: metroStore.geoById)

        ZStack {
            PastelGlassBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // 1. Hero Glass Banner with Live Pulse & CatBlob
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 6) {
                                HStack(spacing: 5) {
                                    Circle()
                                        .fill(Color.green)
                                        .frame(width: 7, height: 7)
                                        .scaleEffect(pulse ? 1.35 : 0.85)
                                        .animation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true), value: pulse)
                                    Text(lang == .fa ? "خط ۱ مترو تبریز" : "Tabriz Metro • Line 1")
                                        .font(.caption.weight(.heavy))
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .liquidGlassPill()

                                if let sched = activeSched {
                                    Text(
                                        lang == .fa
                                            ? "هر \(AppStrings.formatNumber(sched.headwayMinutes, lang: .fa)) دق"
                                            : "Every \(sched.headwayMinutes)m"
                                    )
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(.secondary)
                                }
                            }

                            Text(
                                lang == .fa
                                    ? (activeSched?.id == "holiday" ? "برنامه جمعه و تعطیلات" : "برنامه روزهای عادی")
                                    : (activeSched?.id == "holiday" ? "Holiday / Friday Schedule" : "Weekday Schedule")
                            )
                            .font(.headline.weight(.black))

                            Text(
                                lang == .fa
                                    ? "۱۸ ایستگاه • ائل گؤلی تا نور لاله (۳۵ دقیقه)"
                                    : "18 Stations • Eyl Goli to Noor (35 min)"
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 4)

                        CatBlobView(
                            catColor: .skyBlue,
                            expression: .excited,
                            accessory: .none
                        )
                        .frame(width: 70, height: 70)
                    }
                    .liquidGlassCard(cornerRadius: 24, padding: 16)

                    // 2. GPS Nearest Station Live Card
                    if let nearest {
                        HStack(spacing: 12) {
                            Image(systemName: "location.fill")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(width: 38, height: 38)
                                .background(Color.accentColor, in: Circle())

                            VStack(alignment: .leading, spacing: 2) {
                                Text(lang == .fa ? "نزدیک‌ترین ایستگاه به شما" : "Nearest Station to You")
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(.secondary)
                                Text(nearest.station.localizedName(lang: lang))
                                    .font(.subheadline.weight(.black))
                                Text(
                                    lang == .fa
                                        ? "\(nearest.formattedDistance(lang: .fa)) • حدود \(AppStrings.formatNumber(nearest.walkingMinutes, lang: .fa)) دقیقه پیاده‌روی"
                                        : "\(nearest.formattedDistance(lang: .en)) • ~\(nearest.walkingMinutes) min walk"
                                )
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Button {
                                fromIndex = nearest.station.index
                                setStationIndex(nearest.station.index)
                                withAnimation(.spring(response: 0.3)) {
                                    activeTab = .route
                                }
                            } label: {
                                Text(lang == .fa ? "مسیریابی" : "Route")
                                    .font(.caption.weight(.bold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .liquidGlassPill()
                            }
                        }
                        .liquidGlassCard(cornerRadius: 20, padding: 12)
                    } else {
                        Button {
                            locationManager.requestLocation()
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "location.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(Color.accentColor)
                                Text(lang == .fa ? "یافتن نزدیک‌ترین ایستگاه با GPS" : "Find Nearest Station with GPS")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: lang == .fa ? "chevron.left" : "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .liquidGlassCard(cornerRadius: 18, padding: 12, interactive: true)
                        }
                        .buttonStyle(GlassCardPressStyle())
                    }

                    // 3. Sub-tab Picker & Schedule Mode
                    VStack(spacing: 10) {
                        Picker("", selection: $activeTab) {
                            Text(lang == .fa ? "قطار بعدی" : "Next Train").tag(MetroTab.nextTrain)
                            Text(lang == .fa ? "مسیریاب" : "Route").tag(MetroTab.route)
                            Text(lang == .fa ? "نقشه خط ۱" : "Map").tag(MetroTab.map)
                        }
                        .pickerStyle(.segmented)

                        HStack {
                            Text(lang == .fa ? "نوع برنامه:" : "Schedule:")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.secondary)
                            Spacer()
                            Picker("", selection: $scheduleMode) {
                                ForEach(MetroScheduleMode.allCases) { m in
                                    Text(m.label(lang: lang)).tag(m)
                                }
                            }
                            .pickerStyle(.segmented)
                            .frame(maxWidth: 230)
                        }
                    }
                    .liquidGlassCard(cornerRadius: 20, padding: 12)

                    // 4. Active Tab Content
                    switch activeTab {
                    case .nextTrain:
                        nextTrainSection(lang: lang, headway: activeSched?.headwayMinutes ?? 15)
                    case .route:
                        routePlannerSection(lang: lang, nearest: nearest)
                    case .map:
                        metroMapSection(lang: lang)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .navigationTitle(lang == .fa ? "مترو تبریز" : "Tabriz Metro")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            pulse = true
            locationManager.autoStartIfPossible()
            if !userPickedStationManually,
               let n = locationManager.nearestStation(stations: metroStore.stations, geoById: metroStore.geoById) {
                setStationIndex(n.station.index, manual: false)
                fromIndex = n.station.index
            }
        }
        .onChange(of: locationManager.userLocation) { _, _ in
            if !userPickedStationManually,
               let n = locationManager.nearestStation(stations: metroStore.stations, geoById: metroStore.geoById) {
                setStationIndex(n.station.index, manual: false)
                fromIndex = n.station.index
            }
        }
        .onReceive(ticker) { date in now = date }
    }

    // MARK: - Next Train Tab

    @ViewBuilder
    private func nextTrainSection(lang: AppLanguage, headway: Int) -> some View {
        let upcoming = metroStore.upcomingDepartures(
            stationIndex: selectedStationIndex,
            direction: direction,
            mode: scheduleMode,
            isHolidayToday: isHolidayToday,
            now: now,
            limit: 6
        )
        let currentStation = metroStore.stations.indices.contains(selectedStationIndex)
            ? metroStore.stations[selectedStationIndex]
            : nil
        let favStations = metroStore.stations.filter { favoriteIndices.contains($0.index) }

        VStack(spacing: 14) {
            if !favStations.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(favStations) { st in
                            let isSelected = st.index == selectedStationIndex
                            Button {
                                setStationIndex(st.index)
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "star.fill")
                                        .font(.caption2)
                                        .foregroundStyle(.orange)
                                    Text(st.localizedName(lang: lang))
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(isSelected ? .white : .primary)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(
                                    isSelected ? AnyShapeStyle(Color.accentColor) : AnyShapeStyle(.thinMaterial),
                                    in: Capsule()
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            Picker("", selection: $direction) {
                ForEach(MetroDirection.allCases) { dir in
                    Text(dir.shortLabel(lang: lang)).tag(dir)
                }
            }
            .pickerStyle(.segmented)
            .liquidGlassCard(cornerRadius: 18, padding: 10)

            VStack(spacing: 12) {
                HStack {
                    Text(currentStation?.localizedName(lang: lang) ?? "")
                        .font(.headline.weight(.black))
                    Spacer()
                    Button {
                        toggleFavorite(selectedStationIndex)
                    } label: {
                        Image(systemName: favoriteIndices.contains(selectedStationIndex) ? "star.fill" : "star")
                            .foregroundStyle(favoriteIndices.contains(selectedStationIndex) ? .orange : .secondary)
                            .padding(7)
                            .liquidGlassPill()
                    }
                }

                if let first = upcoming.first {
                    let progress = max(0.06, min(1.0, 1.0 - (Double(first.minutesFromNow) / Double(max(1, headway)))))

                    Text(AppStrings.formatDigits(first.timeText, lang: lang))
                        .font(.system(size: 48, weight: .black, design: .rounded))
                        .contentTransition(.numericText())

                    Text(
                        first.minutesFromNow == 0
                            ? (lang == .fa ? "هم‌اکنون در ایستگاه! 🚇" : "Arriving now! 🚇")
                            : (lang == .fa
                                ? "تا حرکت: \(AppStrings.formatNumber(first.minutesFromNow, lang: .fa)) دقیقه دیگر"
                                : "Departs in \(first.minutesFromNow) min")
                    )
                    .font(.subheadline.weight(.heavy))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .liquidGlassPill()

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.primary.opacity(0.08))
                                .frame(height: 8)
                            Capsule()
                                .fill(Color.accentColor)
                                .frame(width: max(18, geo.size.width * progress), height: 8)
                            Image(systemName: "tram.fill")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white)
                                .padding(5)
                                .background(Color.accentColor, in: Circle())
                                .offset(x: max(0, geo.size.width * progress - 14))
                        }
                    }
                    .frame(height: 26)
                    .padding(.top, 4)

                    if upcoming.count > 1 {
                        Divider().padding(.vertical, 4)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(upcoming.dropFirst()) { dep in
                                    VStack(spacing: 2) {
                                        Text(AppStrings.formatDigits(dep.timeText, lang: lang))
                                            .font(.subheadline.weight(.bold))
                                        Text(lang == .fa ? "+\(AppStrings.formatNumber(dep.minutesFromNow, lang: .fa)) دق" : "+\(dep.minutesFromNow)m")
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                                }
                            }
                        }
                    }
                } else {
                    CatBlobView(catColor: .lilac, expression: .sleepy, accessory: .purpleBow, interactive: false)
                        .frame(width: 72, height: 72)
                    Text(lang == .fa ? "ساعات کاری مترو برای امروز به پایان رسیده 🌙" : "Metro service has ended for today 🌙")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .liquidGlassCard(cornerRadius: 26, padding: 18)

            // Connected Vertical Line 1 Station Timeline
            VStack(alignment: .leading, spacing: 0) {
                Text(lang == .fa ? "خط ۱ • تمام ۱۸ ایستگاه" : "Line 1 • All 18 Stations")
                    .font(.subheadline.weight(.black))
                    .padding(.bottom, 12)

                ForEach(Array(metroStore.stations.enumerated()), id: \.element.id) { idx, st in
                    let isSelected = st.index == selectedStationIndex
                    let nextForRow = metroStore.upcomingDepartures(
                        stationIndex: st.index,
                        direction: direction,
                        mode: scheduleMode,
                        isHolidayToday: isHolidayToday,
                        now: now,
                        limit: 1
                    ).first

                    Button {
                        setStationIndex(st.index)
                    } label: {
                        HStack(spacing: 12) {
                            ZStack {
                                VStack(spacing: 0) {
                                    Rectangle()
                                        .fill(idx == 0 ? Color.clear : Color.accentColor.opacity(0.45))
                                        .frame(width: 3, height: 18)
                                    Rectangle()
                                        .fill(idx == metroStore.stations.count - 1 ? Color.clear : Color.accentColor.opacity(0.45))
                                        .frame(width: 3, height: 18)
                                }
                                Circle()
                                    .fill(isSelected ? Color.accentColor : (st.isTransferHub ? Color.orange : Color(.systemBackground)))
                                    .frame(width: isSelected ? 15 : 11, height: isSelected ? 15 : 11)
                                    .overlay(
                                        Circle().strokeBorder(
                                            st.isTransferHub ? Color.orange : Color.accentColor,
                                            lineWidth: 2.5
                                        )
                                    )
                            }
                            .frame(width: 20)

                            HStack(spacing: 6) {
                                Text(st.localizedName(lang: lang))
                                    .font(.subheadline.weight(isSelected ? .heavy : .semibold))
                                    .foregroundStyle(.primary)

                                if st.isTransferHub {
                                    Text(lang == .fa ? "قطب" : "Hub")
                                        .font(.caption2.weight(.bold))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 1)
                                        .background(Color.orange.opacity(0.18), in: Capsule())
                                }
                            }

                            Spacer()

                            if let next = nextForRow {
                                Text(AppStrings.formatDigits(next.timeText, lang: lang))
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(isSelected ? Color.accentColor : .secondary)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(
                                        isSelected ? Color.accentColor.opacity(0.16) : Color.primary.opacity(0.06),
                                        in: Capsule()
                                    )
                            }
                        }
                        .padding(.horizontal, 8)
                        .background(
                            isSelected ? Color.accentColor.opacity(0.12) : Color.clear,
                            in: RoundedRectangle(cornerRadius: 12)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .liquidGlassCard(cornerRadius: 24, padding: 14)
        }
    }

    // MARK: - Route Planner Tab (Door-to-Door ETA with Walking + Wait + Ride)

    @ViewBuilder
    private func routePlannerSection(lang: AppLanguage, nearest: NearestStationResult?) -> some View {
        let plan = metroStore.planTrip(
            fromIndex: fromIndex,
            toIndex: toIndex,
            mode: scheduleMode,
            isHolidayToday: isHolidayToday,
            now: now
        )
        let fromGeo = metroStore.stations.indices.contains(fromIndex) ? metroStore.geoById[metroStore.stations[fromIndex].id] : nil
        let walkMeters = fromGeo.flatMap { locationManager.distance(to: $0) }
        let walkMin = walkMeters.map { max(1, Int(ceil($0 / 80.0))) }

        VStack(spacing: 14) {
            VStack(spacing: 12) {
                HStack {
                    Label(lang == .fa ? "مبدأ" : "From", systemImage: "circle.fill")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.green)
                    Spacer()
                    Picker("", selection: $fromIndex) {
                        ForEach(metroStore.stations) { st in
                            Text(st.localizedName(lang: lang)).tag(st.index)
                        }
                    }
                    .pickerStyle(.menu)
                }

                HStack {
                    Divider()
                    Button {
                        #if canImport(UIKit)
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        #endif
                        withAnimation(.spring(response: 0.25)) {
                            swap(&fromIndex, &toIndex)
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down")
                            .font(.caption.weight(.bold))
                            .padding(8)
                            .liquidGlassPill()
                    }
                    Divider()
                }

                HStack {
                    Label(lang == .fa ? "مقصد" : "To", systemImage: "mappin.circle.fill")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(CatCalPalette.holidayRed)
                    Spacer()
                    Picker("", selection: $toIndex) {
                        ForEach(metroStore.stations) { st in
                            Text(st.localizedName(lang: lang)).tag(st.index)
                        }
                    }
                    .pickerStyle(.menu)
                }
            }
            .liquidGlassCard(cornerRadius: 22, padding: 14)

            if let plan {
                let totalEta = (walkMin ?? 0) + plan.waitMinutes + plan.durationMinutes

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(lang == .fa ? "حرکت" : "Departure")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(AppStrings.formatDigits(plan.departureTime, lang: lang))
                                .font(.title2.weight(.black))
                        }

                        Spacer()

                        VStack(spacing: 2) {
                            Text(lang == .fa ? "\(AppStrings.formatNumber(plan.durationMinutes, lang: .fa)) دقیقه" : "\(plan.durationMinutes) min")
                                .font(.caption.weight(.heavy))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .liquidGlassPill()
                            Text(lang == .fa ? "\(AppStrings.formatNumber(plan.stopCount, lang: .fa)) ایستگاه" : "\(plan.stopCount) stops")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 2) {
                            Text(lang == .fa ? "رسیدن" : "Arrival")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(AppStrings.formatDigits(plan.arrivalTime, lang: lang))
                                .font(.title2.weight(.black))
                        }
                    }

                    // Breakdown strip: Walk + Wait + Ride = Total ETA
                    HStack(spacing: 10) {
                        if let w = walkMin {
                            Label(
                                lang == .fa ? "پیاده: \(AppStrings.formatNumber(w, lang: .fa)) دق" : "Walk: \(w)m",
                                systemImage: "figure.walk"
                            )
                            .font(.caption2.weight(.bold))
                        }
                        Label(
                            lang == .fa ? "انتظار: \(AppStrings.formatNumber(plan.waitMinutes, lang: .fa)) دق" : "Wait: \(plan.waitMinutes)m",
                            systemImage: "clock"
                        )
                        .font(.caption2.weight(.bold))

                        Spacer()

                        Text(lang == .fa ? "کل سفر: \(AppStrings.formatNumber(totalEta, lang: .fa)) دق" : "Total: \(totalEta)m")
                            .font(.caption.weight(.black))
                            .foregroundStyle(Color.accentColor)
                    }
                    .padding(10)
                    .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))

                    Divider()

                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(Array(plan.intermediateStations.enumerated()), id: \.element.id) { idx, st in
                            HStack(spacing: 10) {
                                Circle()
                                    .fill(
                                        idx == 0 ? Color.green :
                                            (idx == plan.intermediateStations.count - 1 ? CatCalPalette.holidayRed : Color.accentColor)
                                    )
                                    .frame(width: 9, height: 9)
                                Text(st.localizedName(lang: lang))
                                    .font(.caption.weight(idx == 0 || idx == plan.intermediateStations.count - 1 ? .bold : .regular))
                            }
                        }
                    }
                }
                .liquidGlassCard(cornerRadius: 24, padding: 16)
            } else {
                Text(lang == .fa ? "مبدأ و مقصد باید متفاوت باشند" : "Please choose two different stations")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .liquidGlassCard(cornerRadius: 20, padding: 16)
            }
        }
    }

    // MARK: - Complete Interactive MapKit Map with Live GPS, Active Route Highlight & Callout

    @ViewBuilder
    private func metroMapSection(lang: AppLanguage) -> some View {
        let selectedSt = metroStore.stations.indices.contains(selectedStationIndex)
            ? metroStore.stations[selectedStationIndex]
            : nil
        let selectedGeo = selectedSt.flatMap { metroStore.geoById[$0.id] }
        let distToSelected = selectedGeo.flatMap { locationManager.distance(to: $0) }
        let activeSegmentCoords = activeRouteCoordinates()

        let nextToNoor = metroStore.upcomingDepartures(
            stationIndex: selectedStationIndex,
            direction: .eylGoliToNoor,
            mode: scheduleMode,
            isHolidayToday: isHolidayToday,
            now: now,
            limit: 1
        ).first
        let nextToEyl = metroStore.upcomingDepartures(
            stationIndex: selectedStationIndex,
            direction: .noorToEylGoli,
            mode: scheduleMode,
            isHolidayToday: isHolidayToday,
            now: now,
            limit: 1
        ).first

        VStack(spacing: 10) {
            ZStack {
                Map(position: $mapCamera) {
                    UserAnnotation()

                    if !metroStore.routeCoordinates.isEmpty {
                        MapPolyline(coordinates: metroStore.routeCoordinates)
                            .stroke(Color.accentColor.opacity(0.45), lineWidth: 5)
                    }

                    if activeSegmentCoords.count >= 2 {
                        MapPolyline(coordinates: activeSegmentCoords)
                            .stroke(Color.green, lineWidth: 6)
                    }

                    if let walk = walkingRoute {
                        MapPolyline(walk.polyline)
                            .stroke(Color.orange, style: StrokeStyle(lineWidth: 4.5, lineCap: .round, dash: [8, 6]))
                    }

                    ForEach(metroStore.stations) { st in
                        if let geo = metroStore.geoById[st.id] {
                            let isSelected = st.index == selectedStationIndex
                            let isFrom = st.index == fromIndex
                            let isTo = st.index == toIndex

                            Annotation(st.localizedName(lang: lang), coordinate: geo.coordinate) {
                                Button {
                                    setStationIndex(st.index)
                                } label: {
                                    ZStack {
                                        Circle()
                                            .fill(
                                                isFrom ? Color.green :
                                                    (isTo ? CatCalPalette.holidayRed :
                                                        (isSelected ? Color.accentColor : CatCalPalette.skyBlue))
                                            )
                                            .frame(width: isSelected || isFrom || isTo ? 22 : 14,
                                                   height: isSelected || isFrom || isTo ? 22 : 14)
                                        Circle()
                                            .strokeBorder(Color.white, lineWidth: 2.2)
                                            .frame(width: isSelected || isFrom || isTo ? 22 : 14,
                                                   height: isSelected || isFrom || isTo ? 22 : 14)
                                    }
                                    .shadow(radius: 3)
                                }
                            }
                        }
                    }
                }
                .frame(height: 440)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                // Top-Right Floating Map Controls (Locate Me & Fit Full Line)
                VStack(spacing: 8) {
                    Button {
                        locationManager.requestLocation()
                        if let loc = locationManager.userLocation {
                            withAnimation {
                                mapCamera = .region(
                                    MKCoordinateRegion(
                                        center: loc.coordinate,
                                        span: MKCoordinateSpan(latitudeDelta: 0.035, longitudeDelta: 0.035)
                                    )
                                )
                            }
                        }
                    } label: {
                        Image(systemName: "location.fill")
                            .font(.subheadline.weight(.bold))
                            .frame(width: 40, height: 40)
                            .liquidGlassPill()
                    }

                    Button {
                        withAnimation {
                            mapCamera = .region(
                                MKCoordinateRegion(
                                    center: CLLocationCoordinate2D(latitude: 38.055, longitude: 46.298),
                                    span: MKCoordinateSpan(latitudeDelta: 0.095, longitudeDelta: 0.165)
                                )
                            )
                        }
                    } label: {
                        Image(systemName: "map.fill")
                            .font(.subheadline.weight(.bold))
                            .frame(width: 40, height: 40)
                            .liquidGlassPill()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(12)

                // Bottom Floating Liquid Glass Station Callout Card
                if let st = selectedSt {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(st.localizedName(lang: lang))
                                    .font(.subheadline.weight(.black))
                                if let d = distToSelected {
                                    let res = NearestStationResult(station: st, distanceMeters: d)
                                    Text(
                                        lang == .fa
                                            ? "\(res.formattedDistance(lang: .fa)) • \(AppStrings.formatNumber(res.walkingMinutes, lang: .fa)) دقیقه پیاده"
                                            : "\(res.formattedDistance(lang: .en)) • \(res.walkingMinutes)m walk"
                                    )
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            HStack(spacing: 6) {
                                Button {
                                    fromIndex = st.index
                                    withAnimation { activeTab = .route }
                                } label: {
                                    Text(lang == .fa ? "مبدأ" : "From")
                                        .font(.caption2.weight(.bold))
                                        .padding(.horizontal, 9)
                                        .padding(.vertical, 5)
                                        .background(Color.green.opacity(0.22), in: Capsule())
                                }
                                Button {
                                    toIndex = st.index
                                    withAnimation { activeTab = .route }
                                } label: {
                                    Text(lang == .fa ? "مقصد" : "To")
                                        .font(.caption2.weight(.bold))
                                        .padding(.horizontal, 9)
                                        .padding(.vertical, 5)
                                        .background(CatCalPalette.holidayRed.opacity(0.20), in: Capsule())
                                }
                            }
                        }

                        HStack(spacing: 12) {
                            Label(
                                nextToNoor.map { AppStrings.formatDigits($0.timeText, lang: lang) } ?? "—",
                                systemImage: "arrow.forward.circle.fill"
                            )
                            .font(.caption.weight(.bold))
                            .foregroundStyle(Color.accentColor)

                            Text(lang == .fa ? "به نور" : "to Noor")
                                .font(.caption2)
                                .foregroundStyle(.secondary)

                            Spacer()

                            Label(
                                nextToEyl.map { AppStrings.formatDigits($0.timeText, lang: lang) } ?? "—",
                                systemImage: "arrow.backward.circle.fill"
                            )
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.purple)

                            Text(lang == .fa ? "به ائل گؤلی" : "to Eyl Goli")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        // Real MKDirections Walking Route on Map
                        HStack(spacing: 8) {
                            Button {
                                calculateWalkingRoute(to: st)
                            } label: {
                                HStack(spacing: 5) {
                                    if isCalculatingWalk {
                                        ProgressView().controlSize(.mini)
                                    } else {
                                        Image(systemName: "figure.walk")
                                    }
                                    if let w = walkingRoute {
                                        let wMin = max(1, Int(ceil(w.expectedTravelTime / 60)))
                                        Text(lang == .fa ? "مسیر پیاده: \(AppStrings.formatNumber(wMin, lang: .fa)) دق" : "Walk: \(wMin)m")
                                    } else {
                                        Text(lang == .fa ? "مسیریابی پیاده روی نقشه" : "Show Walking Route")
                                    }
                                }
                                .font(.caption2.weight(.bold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.orange.opacity(0.20), in: Capsule())
                            }

                            if let geo = selectedGeo {
                                Button {
                                    let placemark = MKPlacemark(coordinate: geo.coordinate)
                                    let item = MKMapItem(placemark: placemark)
                                    item.name = st.localizedName(lang: lang)
                                    item.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeWalking])
                                } label: {
                                    Label(lang == .fa ? "Apple Maps" : "Maps", systemImage: "arrow.triangle.turn.up.right.diamond.fill")
                                        .font(.caption2.weight(.bold))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Color.accentColor.opacity(0.16), in: Capsule())
                                }
                            }
                        }
                    }
                    .liquidGlassCard(cornerRadius: 18, padding: 12)
                    .padding(10)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                }
            }

            Text("© OpenStreetMap contributors (ODbL)")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .liquidGlassCard(cornerRadius: 24, padding: 12)
    }

    private func activeRouteCoordinates() -> [CLLocationCoordinate2D] {
        guard fromIndex != toIndex else { return [] }
        let lo = min(fromIndex, toIndex)
        let hi = max(fromIndex, toIndex)
        return (lo...hi).compactMap { idx in
            guard metroStore.stations.indices.contains(idx) else { return nil }
            return metroStore.geoById[metroStore.stations[idx].id]?.coordinate
        }
    }

    private func calculateWalkingRoute(to station: MetroStation) {
        locationManager.requestLocation()
        guard let userLoc = locationManager.userLocation,
              let geo = metroStore.geoById[station.id] else {
            return
        }
        isCalculatingWalk = true
        let req = MKDirections.Request()
        req.source = MKMapItem(placemark: MKPlacemark(coordinate: userLoc.coordinate))
        req.destination = MKMapItem(placemark: MKPlacemark(coordinate: geo.coordinate))
        req.transportType = .walking

        MKDirections(request: req).calculate { response, _ in
            DispatchQueue.main.async {
                self.isCalculatingWalk = false
                if let route = response?.routes.first {
                    withAnimation {
                        self.walkingRoute = route
                        let rect = route.polyline.boundingMapRect
                        self.mapCamera = .rect(rect.insetBy(dx: -rect.size.width * 0.25, dy: -rect.size.height * 0.25))
                    }
                }
            }
        }
    }
}
