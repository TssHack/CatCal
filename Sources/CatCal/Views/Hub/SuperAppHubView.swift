import SwiftUI

struct SuperAppHubView: View {
    @EnvironmentObject private var settings: AppSettings

    private struct HubModule: Identifiable {
        let id = UUID()
        let icon: String
        let titleFa: String
        let titleEn: String
        let subFa: String
        let subEn: String
        let tint: Color
    }

    private let modules: [HubModule] = [
        HubModule(
            icon: "tram.fill",
            titleFa: "مترو تبریز",
            titleEn: "Tabriz Metro",
            subFa: "نقشه خطوط، ایستگاه‌ها و زمان‌بندی قطارها",
            subEn: "Lines, stations & live schedules",
            tint: CatCalPalette.skyBlue
        ),
        HubModule(
            icon: "dollarsign.circle.fill",
            titleFa: "تتر، ارز و طلا",
            titleEn: "USDT, FX & Gold",
            subFa: "قیمت لحظه‌ای تتر، دلار، سکه و طلای ۱۸ عیار",
            subEn: "Live Tether, currency & gold prices",
            tint: CatCalPalette.butterCream
        ),
        HubModule(
            icon: "cloud.sun.fill",
            titleFa: "آب و هوا",
            titleEn: "Weather",
            subFa: "پیش‌بینی ساعتی و هفتگی با واکنش گربه",
            subEn: "Hourly & weekly forecast with cat moods",
            tint: CatCalPalette.lilac
        ),
        HubModule(
            icon: "checklist",
            titleFa: "کارها و عادت‌ساز",
            titleEn: "To-Do & Habits",
            subFa: "زمان‌بندی روزانه و ثبت عادت‌ها با استریک",
            subEn: "Daily planner & streak habit tracker",
            tint: CatCalPalette.lime
        ),
        HubModule(
            icon: "rectangle.3.group.fill",
            titleFa: "ویجت لاک‌اسکرین",
            titleEn: "Lock Screen Widgets",
            subFa: "تاریخ جلالی و گربه پاستلی روی صفحه قفل",
            subEn: "Jalali date & pastel cat on Lock Screen",
            tint: CatCalPalette.babyPink
        )
    ]

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        let lang = settings.language

        NavigationStack {
            ZStack {
                PastelGlassBackground()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 12) {
                            CatBlobView(
                                catColor: .lime,
                                expression: .wink,
                                accessory: .crown
                            )
                            .frame(width: 72, height: 72)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(AppStrings.hubTitle(lang))
                                    .font(.title3.weight(.black))
                                Text(AppStrings.hubSubtitle(lang))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .liquidGlassCard(tint: CatCalPalette.lime, cornerRadius: 24, padding: 16)

                        LazyVGrid(columns: columns, spacing: 14) {
                            // Live Tabriz Metro Line 1 Module
                            NavigationLink {
                                TabrizMetroView()
                            } label: {
                                VStack(alignment: .leading, spacing: 10) {
                                    Image(systemName: "tram.fill")
                                        .font(.title2.weight(.bold))
                                        .foregroundStyle(CatCalPalette.ink)
                                        .frame(width: 44, height: 44)
                                        .background(CatCalPalette.skyBlue.opacity(0.75), in: RoundedRectangle(cornerRadius: 14))

                                    Text(lang == .fa ? "مترو تبریز" : "Tabriz Metro")
                                        .font(.headline.weight(.bold))
                                        .foregroundStyle(.primary)

                                    Text(lang == .fa ? "زمان‌بندی زنده خط ۱، مسیریاب و نقشه ۱۸ ایستگاه" : "Live Line 1 schedule, route planner & map")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .multilineTextAlignment(.leading)
                                        .lineLimit(2)

                                    Spacer(minLength: 4)

                                    Text(lang == .fa ? "فعال • خط ۱ ✨" : "Live • Line 1 ✨")
                                        .font(.caption2.weight(.heavy))
                                        .foregroundStyle(CatCalPalette.ink)
                                        .padding(.horizontal, 9)
                                        .padding(.vertical, 4)
                                        .background(CatCalPalette.lime.opacity(0.85), in: Capsule())
                                }
                                .frame(maxWidth: .infinity, minHeight: 164, alignment: .topLeading)
                                .liquidGlassCard(tint: CatCalPalette.skyBlue, cornerRadius: 22, padding: 14)
                            }
                            .buttonStyle(.plain)

                            ForEach(modules.dropFirst()) { mod in
                                VStack(alignment: .leading, spacing: 10) {
                                    Image(systemName: mod.icon)
                                        .font(.title2.weight(.bold))
                                        .foregroundStyle(CatCalPalette.ink)
                                        .frame(width: 44, height: 44)
                                        .background(mod.tint.opacity(0.65), in: RoundedRectangle(cornerRadius: 14))

                                    Text(lang == .fa ? mod.titleFa : mod.titleEn)
                                        .font(.headline.weight(.bold))

                                    Text(lang == .fa ? mod.subFa : mod.subEn)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)

                                    Spacer(minLength: 4)

                                    Text(AppStrings.comingSoon(lang))
                                        .font(.caption2.weight(.bold))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.primary.opacity(0.06), in: Capsule())
                                }
                                .frame(maxWidth: .infinity, minHeight: 164, alignment: .topLeading)
                                .liquidGlassCard(tint: mod.tint, cornerRadius: 22, padding: 14)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 98)
                }
            }
            .navigationTitle(AppStrings.tabHub(lang))
        }
    }
}
