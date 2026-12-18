import Foundation

/// Typical per-serving amounts based on USDA FoodData Central standard reference values,
/// rounded for a food label. Packaged brands vary.
enum BuiltInFoods {
    static let sampleNames = ["Bison Jerky", "Whey Isolate", "0% Greek Yogurt", "Protein Bar"]

    static let all: [CatalogFood] = [
        // Jerky & Meat Snacks
        food("Beef Jerky", .jerky, "1 oz (28 g)", 116, 9.4, 3.1, 7.3, 2.6),
        food("Bison Jerky", .jerky, "1 oz (28 g)", 70, 13, 2, 1, 1),
        food("Turkey Jerky", .jerky, "1 oz (28 g)", 80, 13, 4, 1, 2),
        food("Venison Jerky", .jerky, "1 oz (28 g)", 90, 15, 3, 2, 2),
        food("Salmon Jerky", .jerky, "1 oz (28 g)", 90, 12, 2, 3, 1),
        food("Beef Stick", .jerky, "1 stick (25 g)", 100, 6, 2, 8, 1),
        food("Pork Jerky", .jerky, "1 oz (28 g)", 82, 12, 5, 1.5, 3),

        // Poultry & Meat
        food("Chicken Breast", .poultry, "4 oz (113 g), roasted, skinless", 186, 35, 0, 4, 0),
        food("Turkey Breast", .poultry, "4 oz (113 g), roasted, skinless", 153, 34, 0, 0.8, 0),
        food("93% Lean Ground Beef", .poultry, "4 oz (113 g), broiled", 194, 29, 0, 8.5, 0),
        food("99% Lean Ground Turkey", .poultry, "4 oz (113 g), cooked", 160, 34, 0, 2, 0),
        food("Pork Tenderloin", .poultry, "4 oz (113 g), roasted", 162, 29, 0, 4, 0),
        food("Top Sirloin", .poultry, "4 oz (113 g), grilled, trimmed", 207, 34, 0, 7, 0),
        food("Bison Top Round", .poultry, "4 oz (113 g), roasted", 162, 32, 0, 2.7, 0),
        food("Lamb Loin", .poultry, "4 oz (113 g), roasted, trimmed", 216, 30, 0, 10, 0),
        food("Chicken Thigh", .poultry, "4 oz (113 g), roasted, skinless", 202, 28, 0, 9, 0),
        food("Rotisserie Chicken Breast", .poultry, "4 oz (113 g), skinless", 190, 36, 0, 4, 0),
        food("Deli Turkey Breast", .poultry, "2 oz (56 g)", 60, 12, 1, 0.5, 1),
        food("Canned Chicken Breast", .poultry, "3 oz (85 g), in water", 90, 19, 0, 1.5, 0),

        // Seafood
        food("Atlantic Cod", .seafood, "4 oz (113 g), baked", 119, 26, 0, 1, 0),
        food("Tuna in Water", .seafood, "3 oz (85 g), drained", 99, 22, 0, 1, 0),
        food("Atlantic Salmon", .seafood, "4 oz (113 g), baked", 233, 25, 0, 14, 0),
        food("Shrimp", .seafood, "4 oz (113 g), steamed", 112, 27, 0, 0.3, 0),
        food("Tilapia", .seafood, "4 oz (113 g), baked", 145, 30, 0, 3, 0),
        food("Sea Scallops", .seafood, "4 oz (113 g), steamed", 125, 23, 6, 1, 0),
        food("Blue Crab", .seafood, "4 oz (113 g), steamed", 112, 24, 0, 1, 0),
        food("Pacific Halibut", .seafood, "4 oz (113 g), baked", 148, 30, 0, 3, 0),
        food("Sardines in Olive Oil", .seafood, "1 can (92 g), drained", 191, 23, 0, 11, 0),
        food("Yellowfin Tuna", .seafood, "4 oz (113 g), cooked", 147, 33, 0, 1, 0),
        food("Smoked Salmon", .seafood, "2 oz (56 g)", 66, 10.2, 0, 2.4, 0),

        // Dairy & Eggs
        food("0% Greek Yogurt", .dairy, "170 g, plain", 90, 18, 5, 0, 5),
        food("Nonfat Cottage Cheese", .dairy, "1/2 cup (113 g)", 80, 14, 5, 0, 5),
        food("Egg Whites", .dairy, "3 large (99 g)", 51, 11, 1, 0, 1),
        food("Whole Egg", .dairy, "1 large (50 g)", 72, 6.3, 0.4, 4.8, 0.2),
        food("Plain Nonfat Skyr", .dairy, "150 g", 110, 19, 7, 0, 6),
        food("Part-Skim Mozzarella", .dairy, "1 oz (28 g)", 72, 7, 1, 4.5, 0.3),
        food("Fat-Free Milk", .dairy, "1 cup (240 ml), ultra-filtered", 80, 13, 6, 0, 6),
        food("Light String Cheese", .dairy, "1 stick (24 g)", 50, 6, 1, 2.5, 0.5),
        food("Part-Skim Ricotta", .dairy, "1/2 cup (124 g)", 171, 14, 6.3, 9.8, 0.4),
        food("Plain Kefir", .dairy, "1 cup (240 ml), low-fat", 110, 11, 12, 2, 12),

        // Powders & Bars
        food("Whey Isolate", .powders, "1 scoop (31 g)", 110, 25, 1, 0.5, 1),
        food("Micellar Casein", .powders, "1 scoop (33 g)", 120, 24, 3, 1, 1),
        food("Collagen Peptides", .powders, "2 scoops (20 g)", 70, 18, 0, 0, 0),
        food("Protein Bar", .powders, "1 bar (60 g)", 210, 20, 22, 8, 5),
        food("Beef Protein Isolate", .powders, "1 scoop (30 g)", 100, 23, 1, 0.5, 0),
        food("Whey Concentrate", .powders, "1 scoop (31 g)", 120, 24, 3, 1.5, 2),
        food("Clear Whey", .powders, "1 scoop (25 g)", 90, 20, 0, 0, 0),

        // Plant Protein
        food("Extra-Firm Tofu", .plant, "100 g", 94, 10, 2, 5, 0.5),
        food("Tempeh", .plant, "100 g", 193, 20, 8, 11, 0),
        food("Shelled Edamame", .plant, "1 cup (155 g), cooked", 188, 18.4, 13.8, 8.1, 3.4),
        food("Cooked Lentils", .plant, "1 cup (198 g)", 230, 18, 40, 0.8, 3.6),
        food("Seitan", .plant, "100 g", 140, 25, 8, 2, 1),
        food("Black Beans", .plant, "1 cup (172 g), cooked", 227, 15.2, 40.8, 0.9, 0.5),
        food("Pea Protein", .plant, "1 scoop (30 g)", 120, 24, 2, 1.5, 0),
        food("Hemp Hearts", .plant, "3 Tbsp (30 g)", 166, 9.5, 2.6, 14.6, 0.5),
        food("Roasted Pumpkin Seeds", .plant, "1 oz (28 g)", 158, 8.5, 4.2, 13.9, 0.4),
        food("Unsweetened Soy Milk", .plant, "1 cup (240 ml)", 80, 7, 4, 4, 1),
        food("Cooked Lupini Beans", .plant, "1/2 cup (80 g)", 95, 12.5, 7.9, 2.3, 1),
        food("Soy Protein Isolate", .plant, "1 scoop (30 g)", 110, 25, 1, 0.5, 0),
    ]

    static var samples: [CatalogFood] {
        sampleNames.compactMap(named)
    }

    static func named(_ name: String) -> CatalogFood? {
        all.first { $0.name == name }
    }

    private static func food(
        _ name: String,
        _ category: FoodCategory,
        _ serving: String,
        _ calories: Double,
        _ protein: Double,
        _ carbs: Double,
        _ fat: Double,
        _ sugar: Double
    ) -> CatalogFood {
        CatalogFood(
            name: name,
            category: category,
            serving: serving,
            calories: calories,
            protein: protein,
            carbs: carbs,
            fat: fat,
            sugar: sugar
        )
    }
}
