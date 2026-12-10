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

/// iOS 26.3 / 26.4 Floating Liquid Glass Bottom Tab Bar + Detached Circular Search Button
struct MainTabView: View {
    @EnvironmentObject private var settings: AppSettings

    @State private var selectedTab: AppTab = .calendar
    @State private var showSearch = false
    @State private var metroSelectedStation: Int = 7
    @Namespace private var tabAnimation

    var body: some View {
        let lang = settings.language

        ZStack(alignment: .bottom) {
            // Active Screen Content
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
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Floating iOS 26 Liquid Glass Bottom Bar + Detached Circular Search Button
            HStack(spacing: 12) {
                // Main 4-Tab Floating Glass Pill
                HStack(spacing: 2) {
                    ForEach(AppTab.allCases) { tab in
                        let isSelected = selectedTab == tab
                        Button {
                            #if canImport(UIKit)
                            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                            #endif
                            withAnimation(.spring(response: 0.34, dampingFraction: 0.74)) {
                                selectedTab = tab
                            }
                        } label: {
                            VStack(spacing: 3) {
                                Image(systemName: tab.icon)
                                    .font(.system(size: 18, weight: isSelected ? .bold : .semibold))
                                    .symbolEffect(.bounce, value: isSelected)

                                Text(tab.title(lang: lang))
                                    .font(.system(size: 10.5, weight: isSelected ? .heavy : .semibold, design: .rounded))
                                    .lineLimit(1)
                            }
                            .foregroundStyle(isSelected ? CatCalPalette.accentBlue : Color.primary.opacity(0.82))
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
                .padding(.horizontal, 6)
                .padding(.vertical, 5)
                .background {
                    floatingGlassCapsule
                }

                // Detached Circular Liquid Glass Search Button (exact iOS 26.3 style!)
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
                        .background {
                            floatingGlassCircle
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(lang == .fa ? "جستجو" : "Search")
            }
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
    private var floatingGlassCapsule: some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            Capsule()
                .fill(.clear)
                .glassEffect(.regular.interactive(), in: Capsule())
        } else {
            fallbackCapsule
        }
        #else
        fallbackCapsule
        #endif
    }

    private var fallbackCapsule: some View {
        ZStack {
            Capsule().fill(.ultraThinMaterial)
            Capsule().fill(
                LinearGradient(
                    colors: [Color.white.opacity(0.38), Color.white.opacity(0.1)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            Capsule().strokeBorder(
                LinearGradient(
                    colors: [Color.white.opacity(0.88), Color.white.opacity(0.22), Color.white.opacity(0.55)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1.25
            )
        }
        .shadow(color: Color.black.opacity(0.12), radius: 18, x: 0, y: 8)
    }

    @ViewBuilder
    private var floatingGlassCircle: some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            Circle()
                .fill(.clear)
                .glassEffect(.regular.interactive(), in: Circle())
        } else {
            fallbackCircle
        }
        #else
        fallbackCircle
        #endif
    }

    private var fallbackCircle: some View {
        ZStack {
            Circle().fill(.ultraThinMaterial)
            Circle().fill(
                LinearGradient(
                    colors: [Color.white.opacity(0.42), Color.white.opacity(0.12)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            Circle().strokeBorder(
                LinearGradient(
                    colors: [Color.white.opacity(0.88), Color.white.opacity(0.22), Color.white.opacity(0.55)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1.25
            )
        }
        .shadow(color: Color.black.opacity(0.12), radius: 18, x: 0, y: 8)
    }
}
