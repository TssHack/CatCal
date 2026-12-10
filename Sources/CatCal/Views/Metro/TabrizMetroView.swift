import SwiftUI
import MapKit

struct TabrizMetroView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var holidayStore: HolidayStore
    @EnvironmentObject private var metroStore: TabrizMetroStore

    private enum MetroTab: String, CaseIterable, Identifiable {
        case nextTrain
        case route
        case map

        var id: String { rawValue }
    }

    @State private var activeTab: MetroTab = .nextTrain
    @State private var selectedStationIndex: Int = 7 // Abrasan default
    @State private var direction: MetroDirection = .eylGoliToNoor
    @State private var scheduleMode: MetroScheduleMode = .auto
    @State private var fromIndex: Int = 0   // Eyl Goli
    @State private var toIndex: Int = 10    // Meydan-e Sa'at
    @State private var now: Date = Date()

    @State private var mapCamera: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 38.055, longitude: 46.298),
            span: MKCoordinateSpan(latitudeDelta: 0.095, longitudeDelta: 0.165)
        )
    )

    private let ticker = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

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
                    // 1. Hero Glass Banner with CatBlob + Live Schedule Badge
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 6) {
                                Text(lang == .fa ? "خط ۱ مترو تبریز" : "Tabriz Metro • Line 1")
                                    .font(.caption.weight(.heavy))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .liquidGlassPill(tint: CatCalPalette.skyBlue)

                                if let sched = activeSched {
                                    Text(
                                        lang == .fa
                                            ? "هر \(AppStrings.formatNumber(sched.headwayMinutes, lang: .fa)) دقیقه"
                                            : "Every \(sched.headwayMinutes) min"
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
                        nextTrainSection(lang: lang)
                    case .route:
                        routePlannerSection(lang: lang)
                    case .map:
                        metroMapSection(lang: lang)
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle(lang == .fa ? "مترو تبریز" : "Tabriz Metro")
        .navigationBarTitleDisplayMode(.inline)
        .onReceive(ticker) { date in
            now = date
        }
    }

    // MARK: - Next Train Tab

    @ViewBuilder
    private func nextTrainSection(lang: AppLanguage) -> some View {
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

        VStack(spacing: 14) {
            // Direction + Station Selector
            VStack(spacing: 12) {
                Picker("", selection: $direction) {
                    ForEach(MetroDirection.allCases) { dir in
                        Text(dir.shortLabel(lang: lang)).tag(dir)
                    }
                }
                .pickerStyle(.segmented)

                HStack {
                    Text(lang == .fa ? "ایستگاه فعلی:" : "Station:")
                        .font(.subheadline.weight(.bold))
                    Spacer()
                    Picker("", selection: $selectedStationIndex) {
                        ForEach(metroStore.stations) { st in
                            Text(st.localizedName(lang: lang)).tag(st.index)
                        }
                    }
                    .pickerStyle(.menu)
                }
            }
            .liquidGlassCard(cornerRadius: 22, padding: 14)

            // Big Next Departure Card
            VStack(spacing: 10) {
                if let first = upcoming.first {
                    Text(lang == .fa ? "قطار بعدی از \(currentStation?.localizedName(lang: .fa) ?? "")" : "Next train from \(currentStation?.localizedName(lang: .en) ?? "")")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.secondary)

                    Text(AppStrings.formatDigits(first.timeText, lang: lang))
                        .font(.system(size: 46, weight: .black, design: .rounded))
                        .foregroundStyle(.primary)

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

                    if upcoming.count > 1 {
                        Divider().padding(.vertical, 6)
                        Text(lang == .fa ? "قطارهای بعدی" : "Following departures")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.secondary)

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
                                    .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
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

            // Quick Station List
            VStack(alignment: .leading, spacing: 8) {
                Text(lang == .fa ? "همه ایستگاه‌های خط ۱" : "All Line 1 Stations")
                    .font(.subheadline.weight(.black))

                ForEach(metroStore.stations) { st in
                    let isSelected = st.index == selectedStationIndex
                    Button {
                        withAnimation(.spring(response: 0.25)) {
                            selectedStationIndex = st.index
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Circle()
                                .fill(isSelected ? CatCalPalette.accentBlue : (st.isTransferHub ? Color.orange : CatCalPalette.skyBlue))
                                .frame(width: isSelected ? 12 : 9, height: isSelected ? 12 : 9)

                            Text(st.localizedName(lang: lang))
                                .font(.subheadline.weight(isSelected ? .heavy : .medium))
                                .foregroundStyle(.primary)

                            if st.isTransferHub {
                                Text(lang == .fa ? "قطب" : "Hub")
                                    .font(.caption2.weight(.bold))
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 2)
                                    .background(Color.orange.opacity(0.18), in: Capsule())
                            }

                            Spacer()

                            if isSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(CatCalPalette.accentBlue)
                            }
                        }
                        .padding(.vertical, 6)
                        .padding(.horizontal, 10)
                        .background(
                            isSelected ? CatCalPalette.skyBlue.opacity(0.22) : Color.clear,
                            in: RoundedRectangle(cornerRadius: 12)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .liquidGlassCard(cornerRadius: 22, padding: 14)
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

                    // Route stops timeline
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

    // MARK: - Live MapKit Map Tab

    @ViewBuilder
    private func metroMapSection(lang: AppLanguage) -> some View {
        VStack(spacing: 10) {
            Map(position: $mapCamera) {
                if !metroStore.routeCoordinates.isEmpty {
                    MapPolyline(coordinates: metroStore.routeCoordinates)
                        .stroke(CatCalPalette.accentBlue, lineWidth: 5)
                }

                ForEach(metroStore.stations) { st in
                    if let geo = metroStore.geoById[st.id] {
                        Annotation(st.localizedName(lang: lang), coordinate: geo.coordinate) {
                            Button {
                                selectedStationIndex = st.index
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(st.index == selectedStationIndex ? CatCalPalette.holidayRed : CatCalPalette.skyBlue)
                                        .frame(width: st.isTransferHub ? 20 : 14, height: st.isTransferHub ? 20 : 14)
                                    Circle()
                                        .strokeBorder(Color.black, lineWidth: 2)
                                        .frame(width: st.isTransferHub ? 20 : 14, height: st.isTransferHub ? 20 : 14)
                                }
                            }
                        }
                    }
                }
            }
            .frame(height: 360)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.6), lineWidth: 1.2)
            )

            Text("© OpenStreetMap contributors (ODbL)")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .liquidGlassCard(cornerRadius: 24, padding: 12)
    }
}
