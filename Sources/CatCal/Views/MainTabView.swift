import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        let lang = settings.language

        TabView {
            CalendarScreen()
                .tabItem {
                    Label(AppStrings.tabCalendar(lang), systemImage: "calendar")
                }

            EventsScreen()
                .tabItem {
                    Label(AppStrings.tabEvents(lang), systemImage: "birthday.cake")
                }

            SuperAppHubView()
                .tabItem {
                    Label(AppStrings.tabHub(lang), systemImage: "square.grid.2x2")
                }

            SettingsScreen()
                .tabItem {
                    Label(AppStrings.tabSettings(lang), systemImage: "gearshape")
                }
        }
        .tint(CatCalPalette.accentBlue)
    }
}
