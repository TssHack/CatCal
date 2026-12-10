import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct WeatherView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var weatherStore: WeatherStore

    var body: some View {
        let lang = settings.language

        ZStack {
            PastelGlassBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // City Selector Strip
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(IranCity.defaults) { city in
                                let isSelected = city.id == weatherStore.selectedCity.id
                                Button {
                                    #if canImport(UIKit)
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    #endif
                                    Task { await weatherStore.fetchWeather(for: city) }
                                } label: {
                                    Text(city.localizedName(lang: lang))
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(isSelected ? .white : .primary)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(
                                            isSelected ? AnyShapeStyle(CatCalPalette.accentBlue) : AnyShapeStyle(.ultraThinMaterial),
                                            in: Capsule()
                                        )
                                        .overlay(Capsule().strokeBorder(Color.white.opacity(0.65), lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // Main Current Weather Glass Card
                    VStack(spacing: 14) {
                        HStack(alignment: .center) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(weatherStore.selectedCity.localizedName(lang: lang))
                                    .font(.title2.weight(.black))

                                HStack(spacing: 8) {
                                    Image(systemName: WeatherStore.symbol(for: weatherStore.weatherCode))
                                        .font(.title2)
                                        .symbolRenderingMode(.multicolor)
                                    Text(WeatherStore.conditionLabel(for: weatherStore.weatherCode, lang: lang))
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(.secondary)
                                }

                                Text("\(AppStrings.formatNumber(Int(round(weatherStore.currentTemp)), lang: lang))°")
                                    .font(.system(size: 56, weight: .black, design: .rounded))
                                    .contentTransition(.numericText())
                            }

                            Spacer()

                            CatBlobView(
                                catColor: weatherStore.currentTemp < 10 ? .skyBlue : .butterCream,
                                expression: weatherStore.weatherCode <= 2 ? .happy : .wink,
                                accessory: weatherStore.weatherCode >= 71 ? .purpleBow : .none
                            )
                            .frame(width: 96, height: 96)
                        }

                        Divider()

                        HStack {
                            metricPill(
                                icon: "thermometer.medium",
                                label: lang == .fa ? "دمای حسی" : "Feels like",
                                value: "\(AppStrings.formatNumber(Int(round(weatherStore.feelsLike)), lang: lang))°"
                            )
                            Spacer()
                            metricPill(
                                icon: "humidity.fill",
                                label: lang == .fa ? "رطوبت" : "Humidity",
                                value: "\(AppStrings.formatNumber(weatherStore.humidity, lang: lang))%"
                            )
                            Spacer()
                            metricPill(
                                icon: "wind",
                                label: lang == .fa ? "باد" : "Wind",
                                value: "\(AppStrings.formatNumber(Int(round(weatherStore.windSpeed)), lang: lang)) km/h"
                            )
                        }
                    }
                    .liquidGlassCard(tint: CatCalPalette.skyBlue, cornerRadius: 28, padding: 18)

                    // 5-Day Forecast
                    if !weatherStore.forecast.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Label(lang == .fa ? "پیش‌بینی ۵ روز آینده" : "5-Day Forecast", systemImage: "calendar")
                                .font(.subheadline.weight(.black))

                            ForEach(weatherStore.forecast) { day in
                                HStack {
                                    Text(AppStrings.formatDigits(day.dateStr, lang: lang))
                                        .font(.subheadline.weight(.semibold))
                                        .frame(width: 100, alignment: .leading)

                                    Image(systemName: WeatherStore.symbol(for: day.weatherCode))
                                        .symbolRenderingMode(.multicolor)
                                        .font(.body)

                                    Spacer()

                                    Text("\(AppStrings.formatNumber(Int(round(day.minTemp)), lang: lang))°")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.secondary)
                                        .frame(width: 34)

                                    Capsule()
                                        .fill(
                                            LinearGradient(
                                                colors: [CatCalPalette.skyBlue, CatCalPalette.babyPink],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .frame(width: 48, height: 6)

                                    Text("\(AppStrings.formatNumber(Int(round(day.maxTemp)), lang: lang))°")
                                        .font(.subheadline.weight(.black))
                                        .frame(width: 34)
                                }
                                .padding(.vertical, 3)
                            }
                        }
                        .liquidGlassCard(tint: CatCalPalette.lilac, cornerRadius: 24, padding: 16)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 98)
            }
            .refreshable {
                await weatherStore.fetchWeather()
            }
        }
        .navigationTitle(lang == .fa ? "آب و هوا" : "Weather")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if !weatherStore.isLive {
                await weatherStore.fetchWeather()
            }
        }
    }

    private func metricPill(icon: String, label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(CatCalPalette.accentBlue)
            Text(value)
                .font(.subheadline.weight(.black))
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
