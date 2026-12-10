import SwiftUI

@MainActor
final class AppSettings: ObservableObject {
    @Published var language: AppLanguage {
        didSet { UserDefaults.standard.set(language.rawValue, forKey: "catcal_lang") }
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
    @StateObject private var marketStore = MarketPriceStore()
    @StateObject private var weatherStore = WeatherStore()
    @StateObject private var taskHabitStore = TaskHabitStore()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(settings)
                .environmentObject(holidayStore)
                .environmentObject(eventStore)
                .environmentObject(metroStore)
                .environmentObject(marketStore)
                .environmentObject(weatherStore)
                .environmentObject(taskHabitStore)
                .environment(\.layoutDirection, settings.language.layoutDirection)
                .environment(\.locale, settings.language.locale)
        }
    }
}
