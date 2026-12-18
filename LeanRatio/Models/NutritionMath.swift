import Foundation

/// Macros for one serving. Negative, NaN, and infinite values are treated as zero
/// before any score is computed.
struct MacroInput: Equatable {
    var name: String = ""
    var calories: Double = 0
    var protein: Double = 0
    var carbs: Double = 0
    var fat: Double = 0
    var sugar: Double = 0

    var sanitized: MacroInput {
        MacroInput(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            calories: Self.clamp(calories),
            protein: Self.clamp(protein),
            carbs: Self.clamp(carbs),
            fat: Self.clamp(fat),
            sugar: Self.clamp(sugar)
        )
    }

    func scaled(by multiplier: Double) -> MacroInput {
        let factor = Self.clamp(multiplier)
        var copy = sanitized
        copy.calories *= factor
        copy.protein *= factor
        copy.carbs *= factor
        copy.fat *= factor
        copy.sugar *= factor
        return copy
    }

    private static func clamp(_ value: Double) -> Double {
        guard value.isFinite, value > 0 else { return 0 }
        return value
    }
}

enum CleanGrade: String, Equatable, CaseIterable {
    case aPlus = "A+"
    case a = "A"
    case b = "B"
    case c = "C"
    case d = "D"

    var accessibilityName: String {
        switch self {
        case .aPlus: "A plus"
        case .a: "A"
        case .b: "B"
        case .c: "C"
        case .d: "D"
        }
    }
}

struct NutritionScore: Equatable {
    var purityPercent: Double
    var proteinPer100kcal: Double
    var extrasGrams: Double
    var proteinCalories: Double
    var carbCalories: Double
    var fatCalories: Double
    var grade: CleanGrade
}

enum NutritionMath {
    /// Protein purity is the share of label calories that come from protein:
    /// `(protein * 4) / calories * 100`, clamped to 0...100.
    /// Zero calories yields 0 so the score never divides by zero.
    static func score(_ input: MacroInput) -> NutritionScore {
        let macros = input.sanitized
        let rawPurity = macros.calories > 0 ? (macros.protein * 4.0) / macros.calories * 100.0 : 0
        let purity = min(100, max(0, rawPurity.isFinite ? rawPurity : 0))
        let per100 = macros.calories > 0 ? (macros.protein / macros.calories) * 100.0 : 0
        return NutritionScore(
            purityPercent: purity,
            proteinPer100kcal: per100.isFinite ? max(0, per100) : 0,
            extrasGrams: macros.fat + macros.carbs + macros.sugar,
            proteinCalories: macros.protein * 4,
            carbCalories: macros.carbs * 4,
            fatCalories: macros.fat * 9,
            grade: grade(purity: purity, sugar: macros.sugar)
        )
    }

    /// A+ requires both 70% purity and at most 2 g of sugar.
    /// Otherwise the grade follows purity alone: A ≥ 55, B ≥ 40, C ≥ 25, else D.
    static func grade(purity: Double, sugar: Double) -> CleanGrade {
        let cleanPurity = purity.isFinite ? purity : 0
        let cleanSugar = sugar.isFinite ? max(0, sugar) : 0
        if cleanPurity >= 70, cleanSugar <= 2 { return .aPlus }
        if cleanPurity >= 55 { return .a }
        if cleanPurity >= 40 { return .b }
        if cleanPurity >= 25 { return .c }
        return .d
    }

    /// Empty, unreadable, and negative text become 0. A comma is accepted as a decimal separator.
    static func parse(_ text: String) -> Double {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return 0 }
        let normalized = trimmed.replacingOccurrences(of: ",", with: ".")
        guard let value = Double(normalized), value.isFinite, value > 0 else { return 0 }
        return value
    }
}

enum FoodComparison {
    enum Side: Equatable {
        case left
        case right
        case tie
    }

    enum DecidingMetric: Equatable {
        case purity
        case proteinPer100kcal
        case sugar
        case fat
        case none
    }

    struct Result: Equatable {
        var winner: Side
        var metric: DecidingMetric
    }

    /// Higher protein purity wins. When purity is tied (including after the 100% cap),
    /// more protein per 100 kcal wins, then lower sugar, then lower fat.
    static func compare(_ left: MacroInput, _ right: MacroInput) -> Result {
        let leftScore = NutritionMath.score(left)
        let rightScore = NutritionMath.score(right)
        let leftMacros = left.sanitized
        let rightMacros = right.sanitized

        if !nearlyEqual(leftScore.purityPercent, rightScore.purityPercent) {
            return Result(
                winner: leftScore.purityPercent > rightScore.purityPercent ? .left : .right,
                metric: .purity
            )
        }
        if !nearlyEqual(leftScore.proteinPer100kcal, rightScore.proteinPer100kcal) {
            return Result(
                winner: leftScore.proteinPer100kcal > rightScore.proteinPer100kcal ? .left : .right,
                metric: .proteinPer100kcal
            )
        }
        if !nearlyEqual(leftMacros.sugar, rightMacros.sugar) {
            return Result(
                winner: leftMacros.sugar < rightMacros.sugar ? .left : .right,
                metric: .sugar
            )
        }
        if !nearlyEqual(leftMacros.fat, rightMacros.fat) {
            return Result(
                winner: leftMacros.fat < rightMacros.fat ? .left : .right,
                metric: .fat
            )
        }
        return Result(winner: .tie, metric: .none)
    }

    private static func nearlyEqual(_ lhs: Double, _ rhs: Double) -> Bool {
        abs(lhs - rhs) < 0.001
    }
}
