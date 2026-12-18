import Foundation

/// Screenshot and demo behavior is active only when the process is launched with
/// `--demo-screenshots`. A normal launch never reads these flags.
enum LaunchConfig {
    static var isDemoScreenshots: Bool {
        ProcessInfo.processInfo.arguments.contains("--demo-screenshots")
    }

    static var initialTab: AppTab {
        guard isDemoScreenshots else { return .score }
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "--screenshot-tab"),
              index + 1 < arguments.count else {
            return .score
        }
        switch arguments[index + 1].lowercased() {
        case "today": return .today
        case "compare": return .compare
        case "library": return .library
        default: return .score
        }
    }

    static var scorePrefill: CatalogFood? {
        guard isDemoScreenshots else { return nil }
        return BuiltInFoods.named("Whey Isolate")
    }
}
