import Foundation
import SwiftData

/// Fills Today and the 7-day chart for App Store screenshots.
/// Runs only from `LaunchConfig.isDemoScreenshots`.
enum DemoSeeder {
    struct Item: Equatable {
        var daysAgo: Int
        var name: String
        var multiplier: Double
        var hour: Int
        var minute: Int
    }

    static let items: [Item] = [
        // Oldest day — a lighter Saturday.
        Item(daysAgo: 6, name: "Chicken Breast", multiplier: 1, hour: 8, minute: 15),
        Item(daysAgo: 6, name: "Tuna in Water", multiplier: 1, hour: 12, minute: 30),
        Item(daysAgo: 6, name: "0% Greek Yogurt", multiplier: 1, hour: 15, minute: 10),
        Item(daysAgo: 6, name: "Whey Isolate", multiplier: 1, hour: 16, minute: 45),
        Item(daysAgo: 6, name: "Beef Jerky", multiplier: 1, hour: 18, minute: 20),
        Item(daysAgo: 6, name: "Egg Whites", multiplier: 1, hour: 7, minute: 40),

        Item(daysAgo: 5, name: "Turkey Breast", multiplier: 1, hour: 12, minute: 10),
        Item(daysAgo: 5, name: "Shrimp", multiplier: 1, hour: 19, minute: 5),
        Item(daysAgo: 5, name: "Chicken Breast", multiplier: 1, hour: 13, minute: 0),
        Item(daysAgo: 5, name: "Nonfat Cottage Cheese", multiplier: 1, hour: 9, minute: 20),
        Item(daysAgo: 5, name: "Egg Whites", multiplier: 2, hour: 7, minute: 30),
        Item(daysAgo: 5, name: "Whey Isolate", multiplier: 1, hour: 15, minute: 40),

        Item(daysAgo: 4, name: "Atlantic Salmon", multiplier: 1, hour: 19, minute: 15),
        Item(daysAgo: 4, name: "Chicken Breast", multiplier: 1, hour: 12, minute: 40),
        Item(daysAgo: 4, name: "0% Greek Yogurt", multiplier: 1, hour: 8, minute: 5),
        Item(daysAgo: 4, name: "Protein Bar", multiplier: 1, hour: 16, minute: 10),
        Item(daysAgo: 4, name: "Tuna in Water", multiplier: 1, hour: 13, minute: 25),
        Item(daysAgo: 4, name: "Bison Jerky", multiplier: 1, hour: 17, minute: 50),

        // Over the 180 g goal.
        Item(daysAgo: 3, name: "Chicken Breast", multiplier: 1.5, hour: 12, minute: 30),
        Item(daysAgo: 3, name: "Turkey Breast", multiplier: 1, hour: 19, minute: 10),
        Item(daysAgo: 3, name: "Whey Isolate", multiplier: 2, hour: 7, minute: 15),
        Item(daysAgo: 3, name: "Shrimp", multiplier: 1, hour: 18, minute: 40),
        Item(daysAgo: 3, name: "0% Greek Yogurt", multiplier: 1, hour: 15, minute: 5),
        Item(daysAgo: 3, name: "Nonfat Cottage Cheese", multiplier: 1, hour: 9, minute: 45),

        Item(daysAgo: 2, name: "Top Sirloin", multiplier: 1, hour: 19, minute: 20),
        Item(daysAgo: 2, name: "Chicken Breast", multiplier: 1, hour: 12, minute: 15),
        Item(daysAgo: 2, name: "Whey Isolate", multiplier: 1, hour: 7, minute: 50),
        Item(daysAgo: 2, name: "Egg Whites", multiplier: 2, hour: 8, minute: 10),
        Item(daysAgo: 2, name: "0% Greek Yogurt", multiplier: 1, hour: 15, minute: 30),
        Item(daysAgo: 2, name: "Bison Jerky", multiplier: 1, hour: 16, minute: 40),
        Item(daysAgo: 2, name: "Tuna in Water", multiplier: 1, hour: 13, minute: 5),

        Item(daysAgo: 1, name: "Atlantic Cod", multiplier: 1, hour: 12, minute: 45),
        Item(daysAgo: 1, name: "Turkey Breast", multiplier: 1, hour: 19, minute: 0),
        Item(daysAgo: 1, name: "Whey Isolate", multiplier: 1, hour: 7, minute: 20),
        Item(daysAgo: 1, name: "0% Greek Yogurt", multiplier: 1.5, hour: 16, minute: 15),
        Item(daysAgo: 1, name: "Chicken Breast", multiplier: 1, hour: 13, minute: 20),
        Item(daysAgo: 1, name: "Shrimp", multiplier: 0.5, hour: 20, minute: 10),

        // Today, in progress, just under the goal.
        Item(daysAgo: 0, name: "Whey Isolate", multiplier: 1, hour: 7, minute: 10),
        Item(daysAgo: 0, name: "Chicken Breast", multiplier: 1.5, hour: 12, minute: 20),
        Item(daysAgo: 0, name: "Turkey Breast", multiplier: 1, hour: 13, minute: 5),
        Item(daysAgo: 0, name: "Shrimp", multiplier: 1, hour: 15, minute: 40),
        Item(daysAgo: 0, name: "0% Greek Yogurt", multiplier: 1, hour: 18, minute: 15),
    ]

    static var referencedNames: [String] {
        Array(Set(items.map(\.name))).sorted()
    }

    @MainActor
    static func seed(in container: ModelContainer) {
        UserDefaults.standard.set(180.0, forKey: SettingsKey.proteinGoal)
        UserDefaults.standard.set(36.0, forKey: SettingsKey.sugarLimit)
        UserDefaults.standard.set(70.0, forKey: SettingsKey.fatLimit)

        let context = ModelContext(container)
        let existing = (try? context.fetch(FetchDescriptor<FoodLogEntry>())) ?? []
        for entry in existing where entry.isDemo {
            context.delete(entry)
        }

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        for item in items {
            guard let food = BuiltInFoods.named(item.name) else { continue }
            guard let day = calendar.date(byAdding: .day, value: -item.daysAgo, to: today),
                  let timestamp = calendar.date(
                    bySettingHour: item.hour,
                    minute: item.minute,
                    second: 0,
                    of: day
                  ) else { continue }
            FoodLogging.log(
                input: food.input,
                serving: food.serving,
                multiplier: item.multiplier,
                at: timestamp,
                isDemo: true,
                in: context
            )
        }
        try? context.save()
    }
}
