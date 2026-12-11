import SwiftUI

struct SuperAppHubView: View {
    @EnvironmentObject private var settings: AppSettings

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
                        // Hub Hero Banner
                        HStack(spacing: 12) {
                            CatBlobView(
                                catColor: .lime,
                                expression: .excited,
                                accessory: .crown
                            )
                            .frame(width: 74, height: 74)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(AppStrings.hubTitle(lang))
                                    .font(.title3.weight(.black))
                                Text(
                                    lang == .fa
                                        ? "همه ابزارهای روزمره ایرانی با طراحی Liquid Glass"
                                        : "All your daily Iranian tools in Liquid Glass"
                                )
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .liquidGlassCard(tint: CatCalPalette.lime, cornerRadius: 24, padding: 16)

                        // Live Super-App Modules Grid
                        LazyVGrid(columns: columns, spacing: 14) {
                            NavigationLink {
                                TabrizMetroView()
                            } label: {
                                hubCard(
                                    icon: "tram.fill",
                                    title: lang == .fa ? "مترو تبریز" : "Tabriz Metro",
                                    subtitle: lang == .fa ? "زمان‌بندی زنده خط ۱، مسیریاب و نقشه" : "Live Line 1 schedule, route & map",
                                    badge: lang == .fa ? "فعال • خط ۱ ✨" : "Live • Line 1 ✨",
                                    tint: CatCalPalette.skyBlue,
                                    isLive: true
                                )
                            }
                            .buttonStyle(GlassCardPressStyle())

                            NavigationLink {
                                MarketPricesView()
                            } label: {
                                hubCard(
                                    icon: "dollarsign.circle.fill",
                                    title: lang == .fa ? "تتر، ارز و طلا" : "USDT & Gold",
                                    subtitle: lang == .fa ? "نرخ زنده نوبیتکس + مبدل سریع تومان" : "Live Nobitex rates + Toman converter",
                                    badge: lang == .fa ? "زنده ✨" : "Live ✨",
                                    tint: CatCalPalette.butterCream,
                                    isLive: true
                                )
                            }
                            .buttonStyle(GlassCardPressStyle())

                            NavigationLink {
                                WeatherView()
                            } label: {
                                hubCard(
                                    icon: "cloud.sun.fill",
                                    title: lang == .fa ? "آب و هوا" : "Weather",
                                    subtitle: lang == .fa ? "تبریز و شهرهای ایران + پیش‌بینی ۵ روزه" : "Tabriz & Iran cities + 5-day forecast",
                                    badge: lang == .fa ? "زنده ✨" : "Live ✨",
                                    tint: CatCalPalette.lilac,
                                    isLive: true
                                )
                            }
                            .buttonStyle(GlassCardPressStyle())

                            NavigationLink {
                                TasksAndHabitsView()
                            } label: {
                                hubCard(
                                    icon: "checklist",
                                    title: lang == .fa ? "کارها و عادت‌ساز" : "Tasks & Habits",
                                    subtitle: lang == .fa ? "تودولیست روزانه و استریک عادت‌ها" : "Daily to-do & habit streak coach",
                                    badge: lang == .fa ? "فعال ✨" : "Active ✨",
                                    tint: CatCalPalette.lime,
                                    isLive: true
                                )
                            }
                            .buttonStyle(GlassCardPressStyle())

                            NavigationLink {
                                CountdownsView()
                            } label: {
                                hubCard(
                                    icon: "timer",
                                    title: lang == .fa ? "روزشمارها" : "Countdowns",
                                    subtitle: lang == .fa ? "نوروز، کریسمس، یلدا و روزشمار شخصی" : "Nowruz, Christmas, Yalda & custom",
                                    badge: lang == .fa ? "زنده ✨" : "Live ✨",
                                    tint: CatCalPalette.babyPink,
                                    isLive: true
                                )
                            }
                            .buttonStyle(GlassCardPressStyle())

                            NavigationLink {
                                DateConverterView()
                            } label: {
                                hubCard(
                                    icon: "calendar.badge.clock",
                                    title: lang == .fa ? "تبدیل تاریخ و سن" : "Date & Age",
                                    subtitle: lang == .fa ? "تبدیل شمسی/میلادی/قمری و محاسبه سن" : "Jalali ↔ Gregorian & Age Calc",
                                    badge: lang == .fa ? "فعال ✨" : "Active ✨",
                                    tint: CatCalPalette.skyBlue,
                                    isLive: true
                                )
                            }
                            .buttonStyle(GlassCardPressStyle())

                            NavigationLink {
                                SettingsScreen()
                            } label: {
                                hubCard(
                                    icon: "gearshape.fill",
                                    title: lang == .fa ? "تنظیمات و تم" : "Settings",
                                    subtitle: lang == .fa ? "زبان فارسی/انگلیسی، رنگ گربه و نوتیف" : "Language, mascot color & alerts",
                                    badge: lang == .fa ? "شخصی‌سازی" : "Customize",
                                    tint: CatCalPalette.babyPink,
                                    isLive: false
                                )
                            }
                            .buttonStyle(GlassCardPressStyle())
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
            }
            .navigationTitle(AppStrings.tabHub(lang))
        }
    }

    private func hubCard(
        icon: String,
        title: String,
        subtitle: String,
        badge: String,
        tint: Color,
        isLive: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.title2.weight(.bold))
                .foregroundStyle(CatCalPalette.ink)
                .frame(width: 44, height: 44)
                .background(tint.opacity(0.75), in: RoundedRectangle(cornerRadius: 14))

            Text(title)
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)

            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.leading)
                .lineLimit(2)

            Spacer(minLength: 4)

            Text(badge)
                .font(.caption2.weight(.heavy))
                .foregroundStyle(isLive ? CatCalPalette.ink : .secondary)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(
                    isLive ? CatCalPalette.lime.opacity(0.85) : Color.primary.opacity(0.06),
                    in: Capsule()
                )
        }
        .frame(maxWidth: .infinity, minHeight: 168, alignment: .topLeading)
        .liquidGlassCard(tint: tint, cornerRadius: 22, padding: 14, interactive: true)
    }
}
