import Foundation

struct CompareDraft: Equatable {
    var food: FoodSnapshot?
    var useCustom: Bool = false
    var name: String = ""
    var calories: String = ""
    var protein: String = ""
    var carbs: String = ""
    var fat: String = ""
    var sugar: String = ""

    var resolvedInput: MacroInput? {
        if useCustom {
            let typed = [calories, protein, carbs, fat, sugar].contains {
                !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            }
            guard typed else { return nil }
            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
            return MacroInput(
                name: trimmed.isEmpty ? "Custom" : trimmed,
                calories: NutritionMath.parse(calories),
                protein: NutritionMath.parse(protein),
                carbs: NutritionMath.parse(carbs),
                fat: NutritionMath.parse(fat),
                sugar: NutritionMath.parse(sugar)
            ).sanitized
        }
        return food?.input.sanitized
    }

    var displayName: String {
        resolvedInput?.name ?? "Choose a food"
    }
}

@Observable
final class SessionState {
    var tab: AppTab
    var left: CompareDraft
    var right: CompareDraft

    init() {
        tab = LaunchConfig.initialTab
        if LaunchConfig.isDemoScreenshots {
            left = CompareDraft(food: BuiltInFoods.named("Whey Isolate")?.snapshot)
            right = CompareDraft(food: BuiltInFoods.named("Protein Bar")?.snapshot)
        } else {
            left = CompareDraft()
            right = CompareDraft()
        }
    }

    func sendToCompare(_ food: FoodSnapshot) {
        if left.resolvedInput == nil {
            left = CompareDraft(food: food)
        } else {
            right = CompareDraft(food: food)
        }
        tab = .compare
    }
}
