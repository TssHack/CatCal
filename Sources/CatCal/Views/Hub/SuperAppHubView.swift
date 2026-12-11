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
                                catColor: settings.mascotColor,
                                expression: .excited,
                                accessory: .crown
                            )
                            .frame(width: 72, height: 72)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(AppStrings.hubTitle(lang))
                                    .font(.title3.weight(.black))
                                Text(
                                    lang == .fa
                                        ? "جعبه ابزار روزمره، سلامتی، مترو و تقویم ایرانی"
                                        : "Your everyday Persian calendar, wellness & city toolkit"
                                )
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .liquidGlassCard(cornerRadius: 24, padding: 16)

                        // Super-App Modules Grid
                        LazyVGrid(columns: columns, spacing: 14) {
                            NavigationLink {
                                TabrizMetroView()
                            } label: {
                                hubCard(
                                    icon: "tram.fill",
                                    title: lang == .fa ? "مترو تبریز" : "Tabriz Metro",
                                    subtitle: lang == .fa ? "زمان‌بندی زنده، نقشه GPS و مسیریابی" : "Live Line 1, GPS & walking route",
                                    badge: lang == .fa ? "خط ۱ ✨" : "Line 1 ✨",
                                    tint: CatCalPalette.skyBlue
                                )
                            }
                            .buttonStyle(GlassCardPressStyle())

                            NavigationLink {
                                TasksAndHabitsView()
                            } label: {
                                hubCard(
                                    icon: "checklist",
                                    title: lang == .fa ? "تایم‌لاین و عادت‌ها" : "Timeline & Habits",
                                    subtitle: lang == .fa ? "برنامه روزانه، ماتریس ۷روزه و پومودورو" : "Daily timeline, 7-day habits & focus",
                                    badge: lang == .fa ? "حرفه‌ای ✨" : "Pro ✨",
                                    tint: CatCalPalette.lime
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
                                    tint: CatCalPalette.babyPink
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
                                    badge: lang == .fa ? "زنده" : "Live",
                                    tint: CatCalPalette.lilac
                                )
                            }
                            .buttonStyle(GlassCardPressStyle())

                            NavigationLink {
                                MoodJournalView()
                            } label: {
                                hubCard(
                                    icon: "heart.text.square.fill",
                                    title: lang == .fa ? "دفترچه حال‌و‌هوا" : "Mood Journal",
                                    subtitle: lang == .fa ? "ثبت مود روزانه با گربه و یادداشت شکرگزاری" : "Daily cat mood check-in & notes",
                                    badge: lang == .fa ? "جدید ✨" : "New ✨",
                                    tint: CatCalPalette.babyPink
                                )
                            }
                            .buttonStyle(GlassCardPressStyle())

                            NavigationLink {
                                HydrationView()
                            } label: {
                                hubCard(
                                    icon: "drop.fill",
                                    title: lang == .fa ? "آب‌رسانی روزانه" : "Hydration",
                                    subtitle: lang == .fa ? "شمارنده لیوان آب با موج زنده و آمار ۷روزه" : "Water wave tracker & 7-day chart",
                                    badge: lang == .fa ? "جدید ✨" : "New ✨",
                                    tint: CatCalPalette.skyBlue
                                )
                            }
                            .buttonStyle(GlassCardPressStyle())

                            NavigationLink {
                                PrayerTimesView()
                            } label: {
                                hubCard(
                                    icon: "moon.stars.fill",
                                    title: lang == .fa ? "اوقات شرعی" : "Prayer Times",
                                    subtitle: lang == .fa ? "محاسبه دقیق آفلاین (ژئوفیزیک تهران)" : "Offline Tehran Geophysics times",
                                    badge: lang == .fa ? "آفلاین" : "Offline",
                                    tint: CatCalPalette.butterCream
                                )
                            }
                            .buttonStyle(GlassCardPressStyle())

                            NavigationLink {
                                ShareCardView()
                            } label: {
                                hubCard(
                                    icon: "sparkles.rectangle.stack.fill",
                                    title: lang == .fa ? "کارت تبریک گربه‌ای" : "Cat Card Studio",
                                    subtitle: lang == .fa ? "ساخت و ارسال کارت تبریک ۱۰۸۰×۱۰۸۰" : "Create & share 1080×1080 cards",
                                    badge: lang == .fa ? "اشتراک‌گذاری" : "Share",
                                    tint: CatCalPalette.lilac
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
                                    badge: lang == .fa ? "ابزار" : "Tool",
                                    tint: CatCalPalette.lime
                                )
                            }
                            .buttonStyle(GlassCardPressStyle())

                            NavigationLink {
                                SettingsScreen()
                            } label: {
                                hubCard(
                                    icon: "gearshape.fill",
                                    title: lang == .fa ? "تنظیمات و تم" : "Settings",
                                    subtitle: lang == .fa ? "دارک/لایت، بارش ۴فصل، نام و نوتیف" : "Dark/Light, seasons, name & alerts",
                                    badge: lang == .fa ? "شخصی‌سازی" : "Customize",
                                    tint: CatCalPalette.butterCream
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
        tint: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.title2.weight(.bold))
                .foregroundStyle(CatCalPalette.ink)
                .frame(width: 44, height: 44)
                .background(tint.opacity(0.72), in: RoundedRectangle(cornerRadius: 14))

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
                .font(.caption2.weight(.bold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(Color.primary.opacity(0.06), in: Capsule())
        }
        .frame(maxWidth: .infinity, minHeight: 164, alignment: .topLeading)
        .liquidGlassCard(tint: tint, cornerRadius: 22, padding: 14, interactive: true)
    }
}
