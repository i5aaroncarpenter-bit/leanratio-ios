import SwiftUI

struct RootTabView: View {
    @State private var session = SessionState()

    var body: some View {
        TabShell(session: session)
            .environment(session)
            .tint(Theme.emerald)
    }
}

private struct TabShell: View {
    @Bindable var session: SessionState

    var body: some View {
        TabView(selection: $session.tab) {
            NavigationStack {
                ScoreView()
            }
            .tabItem { Label(AppTab.score.title, systemImage: AppTab.score.symbol) }
            .tag(AppTab.score)
            .accessibilityIdentifier("tab.score")

            NavigationStack {
                TodayView()
            }
            .tabItem { Label(AppTab.today.title, systemImage: AppTab.today.symbol) }
            .tag(AppTab.today)
            .accessibilityIdentifier("tab.today")

            NavigationStack {
                CompareView()
            }
            .tabItem { Label(AppTab.compare.title, systemImage: AppTab.compare.symbol) }
            .tag(AppTab.compare)
            .accessibilityIdentifier("tab.compare")

            NavigationStack {
                LibraryView()
            }
            .tabItem { Label(AppTab.library.title, systemImage: AppTab.library.symbol) }
            .tag(AppTab.library)
            .accessibilityIdentifier("tab.library")
        }
    }
}
