import SwiftUI

@main
struct PulsrApp: App {
    @State private var store = MetricsStore()
    @State private var journal = JournalStore()
    @State private var coach = Coach()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .environment(journal)
                .environment(coach)
                .task { if store.hasOnboarded { await store.load() } }
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active, store.hasOnboarded { Task { await store.load() } }
                }
        }
    }
}

enum Route: Hashable {
    case recovery, sleep, strain, stress, bodyAge, healthMonitor, journalInsights
}

struct RootView: View {
    @Environment(MetricsStore.self) private var store

    var body: some View {
        if store.hasOnboarded {
            tabView
                .tint(.primary)
        } else {
            OnboardingView()
        }
    }

    @ViewBuilder
    private var tabView: some View {
        let content = TabView {
            NavigationStack { TodayView().routes() }
                .tabItem { Label("Today", systemImage: "circle.circle") }
            NavigationStack { TrendsView().routes() }
                .tabItem { Label("Trends", systemImage: "chart.xyaxis.line") }
            NavigationStack { JournalView().routes() }
                .tabItem { Label("Journal", systemImage: "book.closed") }
            NavigationStack { CoachView() }
                .tabItem { Label("Coach", systemImage: "sparkles") }
        }
        if #available(iOS 26.0, *) {
            content.tabBarMinimizeBehavior(.onScrollDown)
        } else {
            content
        }
    }
}

extension View {
    func routes() -> some View {
        navigationDestination(for: Route.self) { route in
            switch route {
            case .recovery: RecoveryDetailView()
            case .sleep: SleepDetailView()
            case .strain: StrainDetailView()
            case .stress: StressView()
            case .bodyAge: BodyAgeView()
            case .healthMonitor: HealthMonitorView()
            case .journalInsights: JournalInsightsView()
            }
        }
    }
}
