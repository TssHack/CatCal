import SwiftUI
import MapKit
#if canImport(UIKit)
import UIKit
#endif

struct TabrizMetroView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var holidayStore: HolidayStore
    @EnvironmentObject private var metroStore: TabrizMetroStore

    var externalStationIndex: Binding<Int>? = nil

    private enum MetroTab: String, CaseIterable, Identifiable {
        case nextTrain
        case route
        case map

        var id: String { rawValue }
    }

    @State private var activeTab: MetroTab = .nextTrain
    @State private var localStationIndex: Int = 7 // Abrasan default
    @State private var direction: MetroDirection = .eylGoliToNoor
    @State private var scheduleMode: MetroScheduleMode = .auto
    @State private var fromIndex: Int = 0   // Eyl Goli
    @State private var toIndex: Int = 10    // Meydan-e Sa'at
    @State private var now: Date = Date()
    @State private var pulse = false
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

    private func setStationIndex(_ idx: Int) {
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
                                .liquidGlassPill(tint: CatCalPalette.skyBlue)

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
                        .frame(width: 72, height: 72)
                    }
                    .liquidGlassCard(tint: CatCalPalette.skyBlue, cornerRadius: 24, padding: 16)

                    // 2. Sub-tab Picker & Schedule Mode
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

                    // 3. Active Tab Content
                    switch activeTab {
                    case .nextTrain:
                        nextTrainSection(lang: lang, headway: activeSched?.headwayMinutes ?? 15)
                    case .route:
                        routePlannerSection(lang: lang)
                    case .map:
                        metroMapSection(lang: lang)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 98) // Room for floating Liquid Glass bottom bar
            }
        }
        .navigationTitle(lang == .fa ? "مترو تبریز" : "Tabriz Metro")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { pulse = true }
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
            // Favorite Stations Quick Strip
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
                                    isSelected ? AnyShapeStyle(CatCalPalette.accentBlue) : AnyShapeStyle(.ultraThinMaterial),
                                    in: Capsule()
                                )
                                .overlay(Capsule().strokeBorder(Color.white.opacity(0.6), lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            // Direction Toggle
            Picker("", selection: $direction) {
                ForEach(MetroDirection.allCases) { dir in
                    Text(dir.shortLabel(lang: lang)).tag(dir)
                }
            }
            .pickerStyle(.segmented)
            .liquidGlassCard(cornerRadius: 18, padding: 10)

            // Big Next Departure Card with Live Gliding Train Track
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
                        .foregroundStyle(.primary)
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
                    .liquidGlassPill(tint: CatCalPalette.lime)

                    // Live Animated Gliding Train Progress Bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.primary.opacity(0.08))
                                .frame(height: 8)
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [CatCalPalette.skyBlue, CatCalPalette.accentBlue],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: max(18, geo.size.width * progress), height: 8)
                            Image(systemName: "tram.fill")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white)
                                .padding(5)
                                .background(CatCalPalette.accentBlue, in: Circle())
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
                                    .background(Color.white.opacity(0.45), in: RoundedRectangle(cornerRadius: 12))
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
            .liquidGlassCard(tint: CatCalPalette.lime, cornerRadius: 26, padding: 18)

            // Connected Vertical Line 1 Station Timeline (with live next time per station!)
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
                            // Vertical connected line track
                            ZStack {
                                VStack(spacing: 0) {
                                    Rectangle()
                                        .fill(idx == 0 ? Color.clear : CatCalPalette.accentBlue.opacity(0.45))
                                        .frame(width: 3, height: 18)
                                    Rectangle()
                                        .fill(idx == metroStore.stations.count - 1 ? Color.clear : CatCalPalette.accentBlue.opacity(0.45))
                                        .frame(width: 3, height: 18)
                                }
                                Circle()
                                    .fill(isSelected ? CatCalPalette.accentBlue : (st.isTransferHub ? Color.orange : Color.white))
                                    .frame(width: isSelected ? 15 : 11, height: isSelected ? 15 : 11)
                                    .overlay(
                                        Circle().strokeBorder(
                                            st.isTransferHub ? Color.orange : CatCalPalette.accentBlue,
                                            lineWidth: 2.5
                                        )
                                    )
                            }
                            .frame(width: 20)

                            VStack(alignment: .leading, spacing: 2) {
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
                            }

                            Spacer()

                            if let next = nextForRow {
                                Text(AppStrings.formatDigits(next.timeText, lang: lang))
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(isSelected ? CatCalPalette.accentBlue : .secondary)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(
                                        isSelected ? CatCalPalette.skyBlue.opacity(0.35) : Color.primary.opacity(0.05),
                                        in: Capsule()
                                    )
                            }
                        }
                        .padding(.horizontal, 8)
                        .background(
                            isSelected ? CatCalPalette.skyBlue.opacity(0.22) : Color.clear,
                            in: RoundedRectangle(cornerRadius: 12)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .liquidGlassCard(cornerRadius: 24, padding: 14)
        }
    }

    // MARK: - Route Planner Tab

    @ViewBuilder
    private func routePlannerSection(lang: AppLanguage) -> some View {
        let plan = metroStore.planTrip(
            fromIndex: fromIndex,
            toIndex: toIndex,
            mode: scheduleMode,
            isHolidayToday: isHolidayToday,
            now: now
        )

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
                            .liquidGlassPill(tint: CatCalPalette.babyPink)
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
                                .liquidGlassPill(tint: CatCalPalette.skyBlue)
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

                    Divider()

                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(Array(plan.intermediateStations.enumerated()), id: \.element.id) { idx, st in
                            HStack(spacing: 10) {
                                Circle()
                                    .fill(
                                        idx == 0 ? Color.green :
                                            (idx == plan.intermediateStations.count - 1 ? CatCalPalette.holidayRed : CatCalPalette.accentBlue)
                                    )
                                    .frame(width: 9, height: 9)
                                Text(st.localizedName(lang: lang))
                                    .font(.caption.weight(idx == 0 || idx == plan.intermediateStations.count - 1 ? .bold : .regular))
                            }
                        }
                    }
                }
                .liquidGlassCard(tint: CatCalPalette.babyPink, cornerRadius: 24, padding: 16)
            } else {
                Text(lang == .fa ? "مبدأ و مقصد باید متفاوت باشند" : "Please choose two different stations")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .liquidGlassCard(cornerRadius: 20, padding: 16)
            }
        }
    }

    // MARK: - Live MapKit Map Tab with Floating Glass Station Callout

    @ViewBuilder
    private func metroMapSection(lang: AppLanguage) -> some View {
        let selectedSt = metroStore.stations.indices.contains(selectedStationIndex)
            ? metroStore.stations[selectedStationIndex]
            : nil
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
            ZStack(alignment: .bottom) {
                Map(position: $mapCamera) {
                    if !metroStore.routeCoordinates.isEmpty {
                        MapPolyline(coordinates: metroStore.routeCoordinates)
                            .stroke(CatCalPalette.accentBlue, lineWidth: 5)
                    }

                    ForEach(metroStore.stations) { st in
                        if let geo = metroStore.geoById[st.id] {
                            Annotation(st.localizedName(lang: lang), coordinate: geo.coordinate) {
                                Button {
                                    setStationIndex(st.index)
                                } label: {
                                    ZStack {
                                        Circle()
                                            .fill(st.index == selectedStationIndex ? CatCalPalette.holidayRed : CatCalPalette.skyBlue)
                                            .frame(width: st.index == selectedStationIndex ? 22 : (st.isTransferHub ? 18 : 14),
                                                   height: st.index == selectedStationIndex ? 22 : (st.isTransferHub ? 18 : 14))
                                        Circle()
                                            .strokeBorder(Color.black, lineWidth: 2)
                                            .frame(width: st.index == selectedStationIndex ? 22 : (st.isTransferHub ? 18 : 14),
                                                   height: st.index == selectedStationIndex ? 22 : (st.isTransferHub ? 18 : 14))
                                    }
                                }
                            }
                        }
                    }
                }
                .frame(height: 410)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                // Floating Liquid Glass Callout Card over Map
                if let st = selectedSt {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(st.localizedName(lang: lang))
                                .font(.subheadline.weight(.black))
                            Spacer()
                            Button {
                                withAnimation { activeTab = .nextTrain }
                            } label: {
                                Text(lang == .fa ? "زمان‌بندی کامل" : "Full Schedule")
                                    .font(.caption2.weight(.bold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .liquidGlassPill(tint: CatCalPalette.skyBlue)
                            }
                        }

                        HStack(spacing: 12) {
                            Label(
                                nextToNoor.map { AppStrings.formatDigits($0.timeText, lang: lang) } ?? "—",
                                systemImage: "arrow.forward.circle.fill"
                            )
                            .font(.caption.weight(.bold))
                            .foregroundStyle(CatCalPalette.accentBlue)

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
                    }
                    .liquidGlassCard(cornerRadius: 18, padding: 12)
                    .padding(10)
                }
            }

            Text("© OpenStreetMap contributors (ODbL)")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .liquidGlassCard(cornerRadius: 24, padding: 12)
    }
}
