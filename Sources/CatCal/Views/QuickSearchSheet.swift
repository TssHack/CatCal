import SwiftUI

struct QuickSearchSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var holidayStore: HolidayStore
    @EnvironmentObject private var metroStore: TabrizMetroStore
    @EnvironmentObject private var eventStore: EventStore

    var onSelectStation: (Int) -> Void

    @State private var query: String = ""

    var body: some View {
        let lang = settings.language
        let matchingStations = query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? Array(metroStore.stations.prefix(4))
            : metroStore.stations.filter {
                $0.nameFa.localizedCaseInsensitiveContains(query)
                    || $0.nameEn.localizedCaseInsensitiveContains(query)
            }
        let matchingHolidays = holidayStore.searchHolidays(query: query, limit: 12)
        let matchingEvents = query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? eventStore.events
            : eventStore.events.filter { $0.title.localizedCaseInsensitiveContains(query) }

        NavigationStack {
            ZStack {
                PastelGlassBackground()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        // Glass Search Bar
                        HStack(spacing: 10) {
                            Image(systemName: "magnifyingglass")
                                .foregroundStyle(.secondary)
                            TextField(
                                lang == .fa ? "جستجو در تعطیلات، ایستگاه‌های مترو، رویدادها..." : "Search holidays, metro stations, events...",
                                text: $query
                            )
                            .font(.body.weight(.medium))
                            if !query.isEmpty {
                                Button {
                                    query = ""
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .liquidGlassPill()

                        // Metro Stations Matches
                        if !matchingStations.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Label(lang == .fa ? "ایستگاه‌های مترو تبریز" : "Tabriz Metro Stations", systemImage: "tram.fill")
                                    .font(.subheadline.weight(.black))

                                ForEach(matchingStations) { st in
                                    Button {
                                        onSelectStation(st.index)
                                        dismiss()
                                    } label: {
                                        HStack {
                                            Circle()
                                                .fill(CatCalPalette.skyBlue)
                                                .frame(width: 10, height: 10)
                                            Text(st.localizedName(lang: lang))
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundStyle(.primary)
                                            Spacer()
                                            Image(systemName: lang == .fa ? "chevron.left" : "chevron.right")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        .padding(.vertical, 6)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .liquidGlassCard(tint: CatCalPalette.skyBlue, cornerRadius: 22, padding: 14)
                        }

                        // Personal Events Matches
                        if !matchingEvents.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Label(lang == .fa ? "تولدها و رویدادهای شما" : "Your Birthdays & Events", systemImage: "birthday.cake.fill")
                                    .font(.subheadline.weight(.black))

                                ForEach(matchingEvents) { ev in
                                    HStack {
                                        Text(ev.title)
                                            .font(.subheadline.weight(.semibold))
                                        Spacer()
                                        Text(JalaliCalendarEngine.formattedJalaliFull(ev.date, lang: lang))
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                            .liquidGlassCard(tint: CatCalPalette.babyPink, cornerRadius: 22, padding: 14)
                        }

                        // Holidays Matches (1404..1410)
                        if !matchingHolidays.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Label(lang == .fa ? "تعطیلات رسمی (۱۴۰۴ تا ۱۴۱۰)" : "Iran Public Holidays (1404–1410)", systemImage: "star.fill")
                                    .font(.subheadline.weight(.black))

                                ForEach(matchingHolidays) { h in
                                    HStack(alignment: .top, spacing: 10) {
                                        Text(AppStrings.formatDigits(h.jalali, lang: lang))
                                            .font(.caption.weight(.bold))
                                            .foregroundStyle(CatCalPalette.holidayRed)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(CatCalPalette.holidayRed.opacity(0.12), in: Capsule())

                                        Text(h.localizedName(lang: lang))
                                            .font(.subheadline.weight(.medium))
                                            .foregroundStyle(.primary)

                                        Spacer()
                                    }
                                    .padding(.vertical, 2)
                                }
                            }
                            .liquidGlassCard(cornerRadius: 22, padding: 14)
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle(lang == .fa ? "جستجوی سریع" : "Quick Search")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(lang == .fa ? "بستن" : "Done") { dismiss() }
                        .fontWeight(.bold)
                }
            }
        }
    }
}
