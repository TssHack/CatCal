import SwiftUI

enum AppTab: Hashable {
    case calendar
    case metro
    case events
    case hub
    case search
}

/// Uses Apple's NATIVE iOS 26 Floating Liquid Glass TabView (`Tab` + `Tab(role: .search)` + `.tabBarMinimizeBehavior(.onScrollDown)`).
/// Gives 100% genuine Apple draggable morphing Liquid Glass tab bar with instant single-tap responsiveness!
struct MainTabView: View {
    @EnvironmentObject private var settings: AppSettings

    @State private var selectedTab: AppTab = .calendar
    @State private var metroSelectedStation: Int = 7
    @State private var searchQuery: String = ""

    var body: some View {
        let lang = settings.language

        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            TabView(selection: $selectedTab) {
                Tab(lang == .fa ? "تقویم" : "Calendar", systemImage: "calendar", value: AppTab.calendar) {
                    CalendarScreen()
                }

                Tab(lang == .fa ? "مترو" : "Metro", systemImage: "tram.fill", value: AppTab.metro) {
                    NavigationStack {
                        TabrizMetroView(externalStationIndex: $metroSelectedStation)
                    }
                }

                Tab(lang == .fa ? "رویدادها" : "Events", systemImage: "birthday.cake.fill", value: AppTab.events) {
                    EventsScreen()
                }

                Tab(lang == .fa ? "ابزارها" : "Hub", systemImage: "square.grid.2x2.fill", value: AppTab.hub) {
                    SuperAppHubView()
                }

                Tab(value: AppTab.search, role: .search) {
                    QuickSearchView(query: $searchQuery) { stationIndex in
                        metroSelectedStation = stationIndex
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                            selectedTab = .metro
                        }
                    }
                }
            }
            .tabBarMinimizeBehavior(.onScrollDown)
        } else {
            legacyTabView(lang: lang)
        }
        #else
        legacyTabView(lang: lang)
        #endif
    }

    @ViewBuilder
    private func legacyTabView(lang: AppLanguage) -> some View {
        TabView(selection: $selectedTab) {
            CalendarScreen()
                .tabItem { Label(lang == .fa ? "تقویم" : "Calendar", systemImage: "calendar") }
                .tag(AppTab.calendar)

            NavigationStack {
                TabrizMetroView(externalStationIndex: $metroSelectedStation)
            }
            .tabItem { Label(lang == .fa ? "مترو" : "Metro", systemImage: "tram.fill") }
            .tag(AppTab.metro)

            EventsScreen()
                .tabItem { Label(lang == .fa ? "رویدادها" : "Events", systemImage: "birthday.cake.fill") }
                .tag(AppTab.events)

            SuperAppHubView()
                .tabItem { Label(lang == .fa ? "ابزارها" : "Hub", systemImage: "square.grid.2x2.fill") }
                .tag(AppTab.hub)

            QuickSearchView(query: $searchQuery) { stationIndex in
                metroSelectedStation = stationIndex
                selectedTab = .metro
            }
            .tabItem { Label(lang == .fa ? "جستجو" : "Search", systemImage: "magnifyingglass") }
            .tag(AppTab.search)
        }
    }
}
