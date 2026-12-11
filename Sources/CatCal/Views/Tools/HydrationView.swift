import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

@MainActor
final class HydrationStore: ObservableObject {
    @Published var glassesByIsoDate: [String: Int] = [:]
    @Published var dailyGoal: Int = 8 {
        didSet { UserDefaults.standard.set(dailyGoal, forKey: "catcal_water_goal") }
    }

    private let logKey = "catcal_water_log_v1"

    init() {
        let g = UserDefaults.standard.integer(forKey: "catcal_water_goal")
        if g > 0 { dailyGoal = g }
        if let data = UserDefaults.standard.data(forKey: logKey),
           let decoded = try? JSONDecoder().decode([String: Int].self, from: data) {
            glassesByIsoDate = decoded
        }
    }

    func glasses(on date: Date = Date()) -> Int {
        glassesByIsoDate[JalaliCalendarEngine.isoKey(for: date)] ?? 0
    }

    func addGlass() {
        let k = JalaliCalendarEngine.isoKey(for: Date())
        glassesByIsoDate[k] = (glassesByIsoDate[k] ?? 0) + 1
        save()
    }

    func removeGlass() {
        let k = JalaliCalendarEngine.isoKey(for: Date())
        let cur = glassesByIsoDate[k] ?? 0
        if cur > 0 {
            glassesByIsoDate[k] = cur - 1
            save()
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(glassesByIsoDate) {
            UserDefaults.standard.set(data, forKey: logKey)
        }
    }
}

struct HydrationView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: HydrationStore
    @State private var wavePhase: CGFloat = 0

    var body: some View {
        let lang = settings.language
        let todayCount = store.glasses()
        let goal = max(1, store.dailyGoal)
        let ratio = min(1.0, Double(todayCount) / Double(goal))
        let totalMl = todayCount * 250
        let last7 = (0..<7).reversed().compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: Date()) }

        ZStack {
            PastelGlassBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // Main Animated Liquid Water Cup Card
                    VStack(spacing: 16) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(lang == .fa ? "آبِ امروزت چقدر بوده؟" : "Today's Hydration")
                                    .font(.title3.weight(.black))
                                Text(
                                    todayCount >= goal
                                        ? (lang == .fa ? "آفرین! به هدف آب امروزت رسیدی 💧✨" : "Goal reached! Stay glowing 💧✨")
                                        : (lang == .fa
                                            ? "\(AppStrings.formatNumber(totalMl, lang: .fa)) میلی‌لیتر از \(AppStrings.formatNumber(goal * 250, lang: .fa)) میلی‌لیتر"
                                            : "\(totalMl) ml of \(goal * 250) ml")
                                )
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            }
                            Spacer()
                            CatBlobView(
                                catColor: .skyBlue,
                                expression: todayCount >= goal ? .excited : .happy,
                                accessory: todayCount >= goal ? .crown : .none
                            )
                            .frame(width: 72, height: 72)
                        }

                        // Circular Rising Water Fill Gauge
                        ZStack {
                            Circle()
                                .fill(Color.primary.opacity(0.06))

                            WaterWaveShape(progress: ratio, phase: wavePhase)
                                .fill(
                                    LinearGradient(
                                        colors: [CatCalPalette.skyBlue, Color.accentColor.opacity(0.75)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .clipShape(Circle())
                                .animation(.spring(response: 0.55, dampingFraction: 0.72), value: ratio)

                            Circle()
                                .strokeBorder(Color.primary.opacity(0.12), lineWidth: 2)

                            VStack(spacing: 2) {
                                Text("\(AppStrings.formatNumber(todayCount, lang: lang)) / \(AppStrings.formatNumber(goal, lang: lang))")
                                    .font(.title.weight(.black).monospacedDigit())
                                    .contentTransition(.numericText())
                                Text(lang == .fa ? "لیوان آب" : "glasses")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .frame(width: 176, height: 176)

                        HStack(spacing: 14) {
                            Button {
                                #if canImport(UIKit)
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                #endif
                                store.removeGlass()
                            } label: {
                                Image(systemName: "minus")
                                    .font(.headline.weight(.bold))
                                    .frame(width: 48, height: 48)
                                    .liquidGlassPill()
                            }

                            Button {
                                #if canImport(UIKit)
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                #endif
                                store.addGlass()
                            } label: {
                                Label(lang == .fa ? "+۱ لیوان (۲۵۰ml)" : "+1 Glass (250ml)", systemImage: "drop.fill")
                                    .font(.subheadline.weight(.heavy))
                                    .padding(.horizontal, 22)
                                    .padding(.vertical, 13)
                                    .liquidGlassPill(tint: CatCalPalette.skyBlue)
                            }
                        }
                    }
                    .liquidGlassCard(cornerRadius: 26, padding: 18)

                    // 7-Day Hydration Chart
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label(lang == .fa ? "آمار ۷ روز اخیر" : "Last 7 Days", systemImage: "chart.bar.fill")
                                .font(.subheadline.weight(.black))
                            Spacer()
                            Stepper(
                                lang == .fa ? "هدف: \(AppStrings.formatNumber(store.dailyGoal, lang: .fa))" : "Goal: \(store.dailyGoal)",
                                value: $store.dailyGoal,
                                in: 4...16
                            )
                            .font(.caption.weight(.bold))
                            .fixedSize()
                        }

                        HStack(alignment: .bottom, spacing: 8) {
                            ForEach(last7, id: \.self) { day in
                                let count = store.glasses(on: day)
                                let hRatio = min(1.0, Double(count) / Double(goal))
                                let jDay = JalaliCalendarEngine.jalaliComponents(from: day).day
                                VStack(spacing: 4) {
                                    Text(AppStrings.formatNumber(count, lang: lang))
                                        .font(.caption2.weight(.bold))
                                        .foregroundStyle(.secondary)
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(count >= goal ? Color.accentColor : CatCalPalette.skyBlue.opacity(0.65))
                                        .frame(height: max(10, 88 * hRatio))
                                    Text(AppStrings.formatNumber(jDay, lang: lang))
                                        .font(.caption2.weight(.bold))
                                        .foregroundStyle(.secondary)
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .frame(height: 125, alignment: .bottom)
                    }
                    .liquidGlassCard(cornerRadius: 24, padding: 16)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .navigationTitle(lang == .fa ? "آب‌رسانی روزانه" : "Hydration")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            withAnimation(.linear(duration: 2.8).repeatForever(autoreverses: false)) {
                wavePhase = .pi * 2
            }
        }
    }
}

private struct WaterWaveShape: Shape {
    var progress: Double
    var phase: CGFloat

    var animatableData: AnimatablePair<Double, CGFloat> {
        get { AnimatablePair(progress, phase) }
        set {
            progress = newValue.first
            phase = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let waterHeight = rect.height * (1.0 - CGFloat(progress))
        let amp: CGFloat = progress > 0.02 && progress < 0.98 ? 6 : 0

        path.move(to: CGPoint(x: 0, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: waterHeight))

        for x in stride(from: 0, through: rect.width, by: 4) {
            let rel = x / rect.width
            let y = waterHeight + sin(rel * .pi * 2 + phase) * amp
            path.addLine(to: CGPoint(x: x, y: y))
        }

        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.closeSubpath()
        return path
    }
}
