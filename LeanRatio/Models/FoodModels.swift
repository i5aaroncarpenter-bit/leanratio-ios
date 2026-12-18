import Foundation

enum FoodCategory: String, CaseIterable, Identifiable, Codable, Hashable {
    case jerky = "Jerky & Meat Snacks"
    case poultry = "Poultry & Meat"
    case seafood = "Seafood"
    case dairy = "Dairy & Eggs"
    case powders = "Powders & Bars"
    case plant = "Plant Protein"
    case saved = "Saved"

    var id: String { rawValue }
}

enum FoodSort: String, CaseIterable, Identifiable {
    case purity
    case density
    case sugar

    var id: String { rawValue }

    var title: String {
        switch self {
        case .purity: "Highest Purity"
        case .density: "Protein per 100 kcal"
        case .sugar: "Lowest Sugar"
        }
    }
}

struct FoodSnapshot: Identifiable, Hashable {
    var id: String
    var name: String
    var serving: String
    var category: FoodCategory
    var calories: Double
    var protein: Double
    var carbs: Double
    var fat: Double
    var sugar: Double

    var input: MacroInput {
        MacroInput(
            name: name,
            calories: calories,
            protein: protein,
            carbs: carbs,
            fat: fat,
            sugar: sugar
        )
    }

    var score: NutritionScore { NutritionMath.score(input) }
}

struct CatalogFood: Identifiable, Hashable {
    var name: String
    var category: FoodCategory
    var serving: String
    var calories: Double
    var protein: Double
    var carbs: Double
    var fat: Double
    var sugar: Double

    var id: String { name }

    var input: MacroInput {
        MacroInput(
            name: name,
            calories: calories,
            protein: protein,
            carbs: carbs,
            fat: fat,
            sugar: sugar
        )
    }

    var score: NutritionScore { NutritionMath.score(input) }

    var snapshot: FoodSnapshot {
        FoodSnapshot(
            id: "catalog-\(name)",
            name: name,
            serving: serving,
            category: category,
            calories: calories,
            protein: protein,
            carbs: carbs,
            fat: fat,
            sugar: sugar
        )
    }
}

enum SettingsKey {
    static let proteinGoal = "proteinGoal"
    static let sugarLimit = "sugarLimit"
    static let fatLimit = "fatLimit"
}

enum AppTab: String, Hashable, CaseIterable {
    case score
    case today
    case compare
    case library

    var title: String {
        switch self {
        case .score: "Score"
        case .today: "Today"
        case .compare: "Compare"
        case .library: "Library"
        }
    }

    var symbol: String {
        switch self {
        case .score: "gauge.with.needle.fill"
        case .today: "sun.max.fill"
        case .compare: "rectangle.split.2x1.fill"
        case .library: "books.vertical.fill"
        }
    }
}
