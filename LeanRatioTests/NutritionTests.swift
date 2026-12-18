import XCTest
@testable import LeanRatio

final class NutritionMathTests: XCTestCase {
    func testProteinPurityFormula() {
        let score = NutritionMath.score(
            MacroInput(name: "Whey", calories: 110, protein: 25, carbs: 1, fat: 0.5, sugar: 1)
        )
        XCTAssertEqual(score.purityPercent, 90.909, accuracy: 0.001)
        XCTAssertEqual(score.proteinPer100kcal, 22.727, accuracy: 0.001)
        XCTAssertEqual(score.extrasGrams, 2.5, accuracy: 0.001)
        XCTAssertEqual(score.proteinCalories, 100, accuracy: 0.001)
        XCTAssertEqual(score.carbCalories, 4, accuracy: 0.001)
        XCTAssertEqual(score.fatCalories, 4.5, accuracy: 0.001)
        XCTAssertEqual(score.grade, .aPlus)
    }

    func testZeroCaloriesDoesNotDivide() {
        let score = NutritionMath.score(MacroInput(calories: 0, protein: 20, carbs: 5, fat: 2, sugar: 1))
        XCTAssertEqual(score.purityPercent, 0)
        XCTAssertEqual(score.proteinPer100kcal, 0)
        XCTAssertEqual(score.extrasGrams, 8, accuracy: 0.001)
        XCTAssertEqual(score.grade, .d)
    }

    func testNegativeAndNonFiniteInputsClampToZero() {
        let score = NutritionMath.score(
            MacroInput(calories: -80, protein: -10, carbs: -.infinity, fat: .nan, sugar: -3)
        )
        XCTAssertEqual(score.purityPercent, 0)
        XCTAssertEqual(score.proteinPer100kcal, 0)
        XCTAssertEqual(score.extrasGrams, 0)
        XCTAssertEqual(score.proteinCalories, 0)
        XCTAssertEqual(score.grade, .d)
    }

    func testPurityClampsAtOneHundred() {
        let score = NutritionMath.score(MacroInput(calories: 70, protein: 18, sugar: 0))
        XCTAssertEqual(score.purityPercent, 100, accuracy: 0.001)
        XCTAssertGreaterThan(18.0 * 4 / 70 * 100, 100)
        XCTAssertEqual(score.grade, .aPlus)
    }

    func testCleanGradeThresholds() {
        XCTAssertEqual(NutritionMath.grade(purity: 70, sugar: 2), .aPlus)
        XCTAssertEqual(NutritionMath.grade(purity: 100, sugar: 0), .aPlus)
        XCTAssertEqual(NutritionMath.grade(purity: 70, sugar: 2.01), .a)
        XCTAssertEqual(NutritionMath.grade(purity: 69.999, sugar: 0), .a)
        XCTAssertEqual(NutritionMath.grade(purity: 55, sugar: 20), .a)
        XCTAssertEqual(NutritionMath.grade(purity: 54.999, sugar: 0), .b)
        XCTAssertEqual(NutritionMath.grade(purity: 40, sugar: 0), .b)
        XCTAssertEqual(NutritionMath.grade(purity: 39.999, sugar: 0), .c)
        XCTAssertEqual(NutritionMath.grade(purity: 25, sugar: 40), .c)
        XCTAssertEqual(NutritionMath.grade(purity: 24.999, sugar: 0), .d)
        XCTAssertEqual(NutritionMath.grade(purity: 0, sugar: 0), .d)
        XCTAssertEqual(NutritionMath.grade(purity: .nan, sugar: .nan), .d)
    }

    func testScoreHitsExactGradeBoundaries() {
        XCTAssertEqual(NutritionMath.score(MacroInput(calories: 40, protein: 7, sugar: 2)).grade, .aPlus)
        XCTAssertEqual(NutritionMath.score(MacroInput(calories: 40, protein: 7, sugar: 2)).purityPercent, 70, accuracy: 0.0001)
        XCTAssertEqual(NutritionMath.score(MacroInput(calories: 40, protein: 7, sugar: 3)).grade, .a)
        XCTAssertEqual(NutritionMath.score(MacroInput(calories: 80, protein: 11, sugar: 0)).grade, .a)
        XCTAssertEqual(NutritionMath.score(MacroInput(calories: 80, protein: 11)).purityPercent, 55, accuracy: 0.0001)
        XCTAssertEqual(NutritionMath.score(MacroInput(calories: 100, protein: 10)).grade, .b)
        XCTAssertEqual(NutritionMath.score(MacroInput(calories: 80, protein: 5)).grade, .c)
        XCTAssertEqual(NutritionMath.score(MacroInput(calories: 100, protein: 6)).grade, .d)
        XCTAssertEqual(NutritionMath.score(MacroInput(calories: 100, protein: 6)).purityPercent, 24, accuracy: 0.0001)
    }

    func testEmptyAndInvalidParsing() {
        XCTAssertEqual(NutritionMath.parse(""), 0)
        XCTAssertEqual(NutritionMath.parse("   "), 0)
        XCTAssertEqual(NutritionMath.parse("-4"), 0)
        XCTAssertEqual(NutritionMath.parse("abc"), 0)
        XCTAssertEqual(NutritionMath.parse("nan"), 0)
        XCTAssertEqual(NutritionMath.parse("inf"), 0)
        XCTAssertEqual(NutritionMath.parse("12.5"), 12.5)
        XCTAssertEqual(NutritionMath.parse("12,5"), 12.5)
        XCTAssertEqual(NutritionMath.parse("0"), 0)
    }

    func testScalingPreservesPurityAndRejectsNegativeMultiplier() {
        let base = MacroInput(calories: 110, protein: 25, carbs: 1, fat: 0.5, sugar: 1)
        let scaled = base.scaled(by: 1.5)
        XCTAssertEqual(scaled.protein, 37.5, accuracy: 0.001)
        XCTAssertEqual(scaled.calories, 165, accuracy: 0.001)
        XCTAssertEqual(
            NutritionMath.score(base).purityPercent,
            NutritionMath.score(scaled).purityPercent,
            accuracy: 0.0001
        )
        XCTAssertEqual(base.scaled(by: -2).calories, 0)
        XCTAssertEqual(base.scaled(by: .nan).protein, 0)
    }

    func testFormatting() {
        XCTAssertEqual(Format.percent(90.90909), "90.9%")
        XCTAssertEqual(Format.percent(100), "100%")
        XCTAssertEqual(Format.percent(0), "0%")
        XCTAssertEqual(Format.grams(2.5), "2.5 g")
        XCTAssertEqual(Format.grams(25), "25 g")
        XCTAssertEqual(Format.multiplier(0.5), "0.5×")
        XCTAssertEqual(Format.multiplier(1), "1×")
        XCTAssertEqual(Format.multiplier(1.5), "1.5×")
        XCTAssertEqual(Format.multiplier(2), "2×")
    }
}

final class FoodComparisonTests: XCTestCase {
    func testHigherPurityWins() {
        let lean = MacroInput(name: "Lean", calories: 110, protein: 25, carbs: 1, fat: 0.5, sugar: 1)
        let mixed = MacroInput(name: "Mixed", calories: 210, protein: 20, carbs: 22, fat: 8, sugar: 5)
        let result = FoodComparison.compare(lean, mixed)
        XCTAssertEqual(result.winner, .left)
        XCTAssertEqual(result.metric, .purity)
        XCTAssertEqual(FoodComparison.compare(mixed, lean).winner, .right)
    }

    func testClampedPurityUsesProteinPer100kcalAsTieBreak() {
        let denser = MacroInput(calories: 100, protein: 40, fat: 0, sugar: 0)
        let capped = MacroInput(calories: 100, protein: 26, fat: 0, sugar: 0)
        XCTAssertEqual(NutritionMath.score(denser).purityPercent, 100, accuracy: 0.001)
        XCTAssertEqual(NutritionMath.score(capped).purityPercent, 100, accuracy: 0.001)
        let result = FoodComparison.compare(denser, capped)
        XCTAssertEqual(result.winner, .left)
        XCTAssertEqual(result.metric, .proteinPer100kcal)
    }

    func testLowerSugarBreaksEqualPurity() {
        let cleaner = MacroInput(calories: 200, protein: 20, carbs: 10, fat: 5, sugar: 1)
        let sweeter = MacroInput(calories: 200, protein: 20, carbs: 10, fat: 5, sugar: 8)
        XCTAssertEqual(NutritionMath.score(cleaner).purityPercent, 40, accuracy: 0.001)
        let result = FoodComparison.compare(cleaner, sweeter)
        XCTAssertEqual(result.winner, .left)
        XCTAssertEqual(result.metric, .sugar)
    }

    func testLowerFatBreaksEqualPurityAndSugar() {
        let fattier = MacroInput(calories: 200, protein: 20, carbs: 4, fat: 10, sugar: 2)
        let leaner = MacroInput(calories: 200, protein: 20, carbs: 4, fat: 3, sugar: 2)
        let result = FoodComparison.compare(fattier, leaner)
        XCTAssertEqual(result.winner, .right)
        XCTAssertEqual(result.metric, .fat)
    }

    func testExactTie() {
        let food = MacroInput(name: "Same", calories: 180, protein: 30, carbs: 6, fat: 4, sugar: 2)
        let result = FoodComparison.compare(food, food)
        XCTAssertEqual(result.winner, .tie)
        XCTAssertEqual(result.metric, .none)
    }

    func testNegativeInputsAreSanitizedBeforeComparison() {
        let empty = MacroInput(calories: -20, protein: -5, carbs: -1, fat: -4, sugar: -2)
        let real = MacroInput(calories: 100, protein: 10, fat: 1, sugar: 0)
        let result = FoodComparison.compare(empty, real)
        XCTAssertEqual(result.winner, .right)
        XCTAssertEqual(result.metric, .purity)
    }

    func testSampleFoodsMatchExpectedWinner() throws {
        let whey = try XCTUnwrap(BuiltInFoods.named("Whey Isolate"))
        let bar = try XCTUnwrap(BuiltInFoods.named("Protein Bar"))
        let result = FoodComparison.compare(whey.input, bar.input)
        XCTAssertEqual(result.winner, .left)
        XCTAssertEqual(result.metric, .purity)
        XCTAssertEqual(whey.score.grade, .aPlus)
        XCTAssertEqual(bar.score.grade, .c)
    }
}

final class CatalogTests: XCTestCase {
    func testCatalogHasAtLeastFortyFoodsAcrossCategories() {
        XCTAssertGreaterThanOrEqual(BuiltInFoods.all.count, 40)
        let groups = Dictionary(grouping: BuiltInFoods.all, by: \.category)
        XCTAssertEqual(groups.count, 6)
        for category in [FoodCategory.jerky, .poultry, .seafood, .dairy, .powders, .plant] {
            XCTAssertGreaterThanOrEqual(groups[category]?.count ?? 0, 4, category.rawValue)
        }
    }

    func testNamesAreUniqueAndMacrosAreUsable() {
        let names = BuiltInFoods.all.map(\.name)
        XCTAssertEqual(names.count, Set(names).count)
        for food in BuiltInFoods.all {
            XCTAssertFalse(food.serving.isEmpty, food.name)
            XCTAssertGreaterThan(food.calories, 0, food.name)
            XCTAssertGreaterThan(food.protein, 0, food.name)
            XCTAssertGreaterThanOrEqual(food.carbs, 0, food.name)
            XCTAssertGreaterThanOrEqual(food.fat, 0, food.name)
            XCTAssertGreaterThanOrEqual(food.sugar, 0, food.name)
            XCTAssertLessThanOrEqual(food.sugar, food.carbs + 0.6, food.name)
            let score = food.score
            XCTAssertGreaterThanOrEqual(score.purityPercent, 0, food.name)
            XCTAssertLessThanOrEqual(score.purityPercent, 100, food.name)
        }
    }

    func testSampleChipsAndDemoFoodsExist() throws {
        XCTAssertEqual(BuiltInFoods.samples.map(\.name), BuiltInFoods.sampleNames)
        XCTAssertEqual(BuiltInFoods.named("Bison Jerky")?.score.grade, .aPlus)
        XCTAssertEqual(BuiltInFoods.named("0% Greek Yogurt")?.score.grade, .a)
        let collagen = try XCTUnwrap(BuiltInFoods.named("Collagen Peptides"))
        XCTAssertEqual(collagen.score.purityPercent, 100, accuracy: 0.001)
        XCTAssertEqual(collagen.score.grade, .aPlus)
        for name in DemoSeeder.referencedNames {
            XCTAssertNotNil(BuiltInFoods.named(name), name)
        }
    }
}
