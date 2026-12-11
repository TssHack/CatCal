import SwiftUI

enum AppAppearanceMode: String, CaseIterable, Codable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light:  return .light
        case .dark:   return .dark
        }
    }

    func label(lang: AppLanguage) -> String {
        switch (self, lang) {
        case (.system, .fa): return "سیستم"
        case (.light, .fa):  return "روشن"
        case (.dark, .fa):   return "تاریک"
        case (.system, .en): return "System"
        case (.light, .en):  return "Light"
        case (.dark, .en):   return "Dark"
        }
    }
}

enum AmbientAccentStyle: String, CaseIterable, Codable, Identifiable {
    case pureApple
    case skyBlue
    case babyPink
    case lilac
    case mint

    var id: String { rawValue }

    var tintColor: Color? {
        switch self {
        case .pureApple: return nil
        case .skyBlue:   return CatCalPalette.skyBlue
        case .babyPink:  return CatCalPalette.babyPink
        case .lilac:     return CatCalPalette.lilac
        case .mint:      return CatCalPalette.lime
        }
    }

    var accentColor: Color {
        switch self {
        case .pureApple: return Color.accentColor
        case .skyBlue:   return Color(hex: 0x007AFF)
        case .babyPink:  return Color(hex: 0xFF375F)
        case .lilac:     return Color(hex: 0xAF52DE)
        case .mint:      return Color(hex: 0x34C759)
        }
    }

    func label(lang: AppLanguage) -> String {
        switch (self, lang) {
        case (.pureApple, .fa): return "خالص اپل"
        case (.skyBlue, .fa):   return "آبی"
        case (.babyPink, .fa):  return "صورتی"
        case (.lilac, .fa):     return "یاسی"
        case (.mint, .fa):      return "نعنایی"
        case (.pureApple, .en): return "Pure Apple"
        case (.skyBlue, .en):   return "Blue"
        case (.babyPink, .en):  return "Pink"
        case (.lilac, .en):     return "Lilac"
        case (.mint, .en):      return "Mint"
        }
    }
}

@MainActor
final class AppSettings: ObservableObject {
    @Published var language: AppLanguage {
        didSet { UserDefaults.standard.set(language.rawValue, forKey: "catcal_lang") }
    }
    @Published var appearanceMode: AppAppearanceMode {
        didSet { UserDefaults.standard.set(appearanceMode.rawValue, forKey: "catcal_appearance") }
    }
    @Published var ambientAccent: AmbientAccentStyle {
        didSet { UserDefaults.standard.set(ambientAccent.rawValue, forKey: "catcal_ambient_accent") }
    }
    @Published var seasonalEffect: SeasonalEffectMode {
        didSet { UserDefaults.standard.set(seasonalEffect.rawValue, forKey: "catcal_seasonal_effect") }
    }
    @Published var userName: String {
        didSet { UserDefaults.standard.set(userName, forKey: "catcal_user_name") }
    }
    @Published var mascotColor: CatBlobColor {
        didSet { UserDefaults.standard.set(mascotColor.rawValue, forKey: "catcal_mascot_color") }
    }
    @Published var mascotAccessory: CatBlobAccessory {
        didSet { UserDefaults.standard.set(mascotAccessory.rawValue, forKey: "catcal_mascot_acc") }
    }

    init() {
        let savedLang = UserDefaults.standard.string(forKey: "catcal_lang") ?? AppLanguage.fa.rawValue
        self.language = AppLanguage(rawValue: savedLang) ?? .fa

        let savedAppearance = UserDefaults.standard.string(forKey: "catcal_appearance") ?? AppAppearanceMode.system.rawValue
        self.appearanceMode = AppAppearanceMode(rawValue: savedAppearance) ?? .system

        let savedAccent = UserDefaults.standard.string(forKey: "catcal_ambient_accent") ?? AmbientAccentStyle.pureApple.rawValue
        self.ambientAccent = AmbientAccentStyle(rawValue: savedAccent) ?? .pureApple

        let savedSeason = UserDefaults.standard.string(forKey: "catcal_seasonal_effect") ?? SeasonalEffectMode.auto.rawValue
        self.seasonalEffect = SeasonalEffectMode(rawValue: savedSeason) ?? .auto

        self.userName = UserDefaults.standard.string(forKey: "catcal_user_name") ?? ""

        let savedColor = UserDefaults.standard.string(forKey: "catcal_mascot_color") ?? CatBlobColor.skyBlue.rawValue
        self.mascotColor = CatBlobColor(rawValue: savedColor) ?? .skyBlue

        let savedAcc = UserDefaults.standard.string(forKey: "catcal_mascot_acc") ?? CatBlobAccessory.none.rawValue
        self.mascotAccessory = CatBlobAccessory(rawValue: savedAcc) ?? .none
    }
}

@main
struct CatCalApp: App {
    @StateObject private var settings = AppSettings()
    @StateObject private var holidayStore = HolidayStore()
    @StateObject private var eventStore = EventStore()
    @StateObject private var metroStore = TabrizMetroStore()
    @StateObject private var weatherStore = WeatherStore()
    @StateObject private var taskHabitStore = TaskHabitStore()
    @StateObject private var moodJournalStore = MoodJournalStore()
    @StateObject private var hydrationStore = HydrationStore()
    @StateObject private var locationManager = LocationManager()

    init() {
        NotificationManager.shared.configure()
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(settings)
                .environmentObject(holidayStore)
                .environmentObject(eventStore)
                .environmentObject(metroStore)
                .environmentObject(weatherStore)
                .environmentObject(taskHabitStore)
                .environmentObject(moodJournalStore)
                .environmentObject(hydrationStore)
                .environmentObject(locationManager)
                .preferredColorScheme(settings.appearanceMode.colorScheme)
                .tint(settings.ambientAccent.accentColor)
                .environment(\.layoutDirection, settings.language.layoutDirection)
                .environment(\.locale, settings.language.locale)
        }
    }
}
