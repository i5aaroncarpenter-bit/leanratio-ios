import SwiftUI
import SwiftData

@main
struct LeanRatioApp: App {
    private let container: ModelContainer

    init() {
        let container = AppContainer.make()
        if LaunchConfig.isDemoScreenshots {
            DemoSeeder.seed(in: container)
        }
        self.container = container
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
        }
        .modelContainer(container)
    }
}
