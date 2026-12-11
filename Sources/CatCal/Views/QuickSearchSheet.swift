import SwiftUI

struct QuickSearchView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var holidayStore: HolidayStore
    @EnvironmentObject private var metroStore: TabrizMetroStore
    @EnvironmentObject private var eventStore: EventStore

    @Binding var query: String
    var onSelectStation: (Int) -> Void

    var body: some View {
        let lang = settings.language
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let matchingStations = trimmed.isEmpty
            ? Array(metroStore.stations.prefix(5))
            : metroStore.stations.filter {
                $0.nameFa.localizedCaseInsensitiveContains(trimmed)
                    || $0.nameEn.localizedCaseInsensitiveContains(trimmed)
            }
        let matchingHolidays = holidayStore.searchHolidays(query: trimmed, limit: 15)
        let matchingEvents = trimmed.isEmpty
            ? eventStore.events
            : eventStore.events.filter { $0.title.localizedCaseInsensitiveContains(trimmed) }

        NavigationStack {
            ZStack {
                PastelGlassBackground()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        if !matchingStations.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Label(lang == .fa ? "ایستگاه‌های مترو تبریز" : "Tabriz Metro Stations", systemImage: "tram.fill")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.secondary)

                                ForEach(matchingStations) { st in
                                    Button {
                                        onSelectStation(st.index)
                                    } label: {
                                        HStack {
                                            Circle()
                                                .fill(Color.accentColor)
                                                .frame(width: 9, height: 9)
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
                            .liquidGlassCard(cornerRadius: 22, padding: 14)
                        }

                        if !matchingEvents.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Label(lang == .fa ? "تولدها و رویدادهای شما" : "Your Birthdays & Events", systemImage: "birthday.cake.fill")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.secondary)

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
                            .liquidGlassCard(cornerRadius: 22, padding: 14)
                        }

                        if !matchingHolidays.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Label(lang == .fa ? "تعطیلات رسمی (۱۴۰۴ تا ۱۴۱۰)" : "Iran Public Holidays (1404–1410)", systemImage: "star.fill")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.secondary)

                                ForEach(matchingHolidays) { h in
                                    HStack(alignment: .top, spacing: 10) {
                                        Text(AppStrings.formatDigits(h.jalali, lang: lang))
                                            .font(.caption.weight(.bold))
                                            .foregroundStyle(CatCalPalette.holidayRed)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(CatCalPalette.holidayRed.opacity(0.14), in: Capsule())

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
            .navigationTitle(lang == .fa ? "جستجو" : "Search")
            .searchable(
                text: $query,
                prompt: lang == .fa ? "تعطیلات، ایستگاه مترو یا رویداد..." : "Holidays, metro stations, events..."
            )
        }
    }
}
