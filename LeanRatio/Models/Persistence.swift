import Foundation
import SwiftData

@Model
final class SavedFood {
    var id: UUID
    var name: String
    var serving: String
    var calories: Double
    var protein: Double
    var carbs: Double
    var fat: Double
    var sugar: Double
    var createdAt: Date
    var isDemo: Bool

    init(
        name: String,
        serving: String,
        calories: Double,
        protein: Double,
        carbs: Double,
        fat: Double,
        sugar: Double,
        isDemo: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.serving = serving
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.sugar = sugar
        self.createdAt = Date()
        self.isDemo = isDemo
    }

    var snapshot: FoodSnapshot {
        FoodSnapshot(
            id: "saved-\(id.uuidString)",
            name: name,
            serving: serving,
            category: .saved,
            calories: calories,
            protein: protein,
            carbs: carbs,
            fat: fat,
            sugar: sugar
        )
    }
}

@Model
final class FoodLogEntry {
    var id: UUID
    var name: String
    var serving: String
    var baseCalories: Double
    var baseProtein: Double
    var baseCarbs: Double
    var baseFat: Double
    var baseSugar: Double
    var multiplier: Double
    var loggedAt: Date
    var isDemo: Bool

    init(
        name: String,
        serving: String,
        baseCalories: Double,
        baseProtein: Double,
        baseCarbs: Double,
        baseFat: Double,
        baseSugar: Double,
        multiplier: Double,
        loggedAt: Date = .now,
        isDemo: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.serving = serving
        self.baseCalories = baseCalories
        self.baseProtein = baseProtein
        self.baseCarbs = baseCarbs
        self.baseFat = baseFat
        self.baseSugar = baseSugar
        self.multiplier = multiplier
        self.loggedAt = loggedAt
        self.isDemo = isDemo
    }

    var calories: Double { baseCalories * multiplier }
    var protein: Double { baseProtein * multiplier }
    var carbs: Double { baseCarbs * multiplier }
    var fat: Double { baseFat * multiplier }
    var sugar: Double { baseSugar * multiplier }

    var scaledInput: MacroInput {
        MacroInput(
            name: name,
            calories: calories,
            protein: protein,
            carbs: carbs,
            fat: fat,
            sugar: sugar
        )
    }
}

enum FoodLogging {
    @MainActor
    static func log(
        input: MacroInput,
        serving: String,
        multiplier: Double,
        at date: Date = .now,
        isDemo: Bool = false,
        in context: ModelContext
    ) {
        let base = input.sanitized
        let entry = FoodLogEntry(
            name: base.name.isEmpty ? "Untitled food" : base.name,
            serving: serving,
            baseCalories: base.calories,
            baseProtein: base.protein,
            baseCarbs: base.carbs,
            baseFat: base.fat,
            baseSugar: base.sugar,
            multiplier: max(multiplier, 0),
            loggedAt: date,
            isDemo: isDemo
        )
        context.insert(entry)
    }
}

enum AppContainer {
    static func make() -> ModelContainer {
        let schema = Schema([SavedFood.self, FoodLogEntry.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("LeanRatio could not open its on-device store: \(error)")
        }
    }
}
