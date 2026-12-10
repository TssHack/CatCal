import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

enum AppTab: String, CaseIterable, Identifiable {
    case calendar
    case metro
    case events
    case hub

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .calendar: return "calendar"
        case .metro:    return "tram.fill"
        case .events:   return "birthday.cake.fill"
        case .hub:      return "square.grid.2x2.fill"
        }
    }

    func title(lang: AppLanguage) -> String {
        switch (self, lang) {
        case (.calendar, .fa): return "تقویم"
        case (.metro, .fa):    return "مترو"
        case (.events, .fa):   return "رویدادها"
        case (.hub, .fa):      return "ابزارها"
        case (.calendar, .en): return "Calendar"
        case (.metro, .en):    return "Metro"
        case (.events, .en):   return "Events"
        case (.hub, .en):      return "Hub"
        }
    }
}

/// Real iOS 26 Liquid Glass Floating Bottom Tab Bar (GlassEffectContainer + .glassEffect)
/// with gliding active-tab lens and detached circular Liquid Glass search button!
struct MainTabView: View {
    @EnvironmentObject private var settings: AppSettings

    @State private var selectedTab: AppTab = .calendar
    @State private var showSearch = false
    @State private var metroSelectedStation: Int = 7
    @Namespace private var tabAnimation

    var body: some View {
        let lang = settings.language

        ZStack(alignment: .bottom) {
            // Active Screen Content with smooth cross-fade + subtle scale transition
            Group {
                switch selectedTab {
                case .calendar:
                    CalendarScreen()
                case .metro:
                    NavigationStack {
                        TabrizMetroView(externalStationIndex: $metroSelectedStation)
                    }
                case .events:
                    EventsScreen()
                case .hub:
                    SuperAppHubView()
                }
            }
            .id(selectedTab)
            .transition(.opacity.combined(with: .scale(scale: 0.99)))
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Real iOS 26 GlassEffectContainer Floating Tab Bar + Detached Search Circle
            floatingTabBar(lang: lang)
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .sheet(isPresented: $showSearch) {
            QuickSearchSheet { stationIndex in
                metroSelectedStation = stationIndex
                withAnimation(.spring(response: 0.34, dampingFraction: 0.74)) {
                    selectedTab = .metro
                }
            }
        }
    }

    @ViewBuilder
    private func floatingTabBar(lang: AppLanguage) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: 12) {
                HStack(spacing: 12) {
                    tabButtonsRow(lang: lang)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 5)
                        .glassEffect(.regular.interactive(), in: Capsule())
                        .glassEffectID("MAIN_TAB_CAPSULE", in: tabAnimation)

                    searchCircleButton(lang: lang)
                        .glassEffect(.regular.interactive(), in: Circle())
                        .glassEffectID("SEARCH_GLASS_CIRCLE", in: tabAnimation)
                }
            }
        } else {
            fallbackTabBar(lang: lang)
        }
        #else
        fallbackTabBar(lang: lang)
        #endif
    }

    private func fallbackTabBar(lang: AppLanguage) -> some View {
        HStack(spacing: 12) {
            tabButtonsRow(lang: lang)
                .padding(.horizontal, 6)
                .padding(.vertical, 5)
                .background {
                    ZStack {
                        Capsule().fill(.ultraThinMaterial)
                        Capsule().strokeBorder(Color.white.opacity(0.75), lineWidth: 1.2)
                    }
                    .shadow(color: Color.black.opacity(0.12), radius: 18, x: 0, y: 8)
                }

            searchCircleButton(lang: lang)
                .background {
                    ZStack {
                        Circle().fill(.ultraThinMaterial)
                        Circle().strokeBorder(Color.white.opacity(0.75), lineWidth: 1.2)
                    }
                    .shadow(color: Color.black.opacity(0.12), radius: 18, x: 0, y: 8)
                }
        }
    }

    private func tabButtonsRow(lang: AppLanguage) -> some View {
        HStack(spacing: 2) {
            ForEach(AppTab.allCases) { tab in
                let isSelected = selectedTab == tab
                Button {
                    #if canImport(UIKit)
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    #endif
                    withAnimation(.spring(response: 0.34, dampingFraction: 0.72)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 18, weight: isSelected ? .bold : .semibold))
                            .symbolEffect(.bounce.up, value: isSelected)

                        Text(tab.title(lang: lang))
                            .font(.system(size: 10.5, weight: isSelected ? .heavy : .semibold, design: .rounded))
                            .lineLimit(1)
                    }
                    .foregroundStyle(isSelected ? CatCalPalette.accentBlue : Color.primary.opacity(0.84))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background {
                        if isSelected {
                            Capsule()
                                .fill(Color.primary.opacity(0.08))
                                .overlay(
                                    Capsule()
                                        .strokeBorder(Color.white.opacity(0.6), lineWidth: 0.8)
                                )
                                .matchedGeometryEffect(id: "ACTIVE_TAB_PILL", in: tabAnimation)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func searchCircleButton(lang: AppLanguage) -> some View {
        Button {
            #if canImport(UIKit)
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            #endif
            showSearch = true
        } label: {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color.primary.opacity(0.88))
                .frame(width: 56, height: 56)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(lang == .fa ? "جستجو" : "Search")
    }
}
