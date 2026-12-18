import SwiftUI
import SwiftData

struct ScoreView: View {
    @Environment(\.modelContext) private var modelContext
    @FocusState private var focused: Field?

    @State private var name = LaunchConfig.scorePrefill?.name ?? ""
    @State private var calories = LaunchConfig.scorePrefill.map { Format.fieldNumber($0.calories) } ?? ""
    @State private var protein = LaunchConfig.scorePrefill.map { Format.fieldNumber($0.protein) } ?? ""
    @State private var carbs = LaunchConfig.scorePrefill.map { Format.fieldNumber($0.carbs) } ?? ""
    @State private var fat = LaunchConfig.scorePrefill.map { Format.fieldNumber($0.fat) } ?? ""
    @State private var sugar = LaunchConfig.scorePrefill.map { Format.fieldNumber($0.sugar) } ?? ""
    @State private var multiplier = 1.0
    @State private var toast: String?
    @State private var logPulse = 0
    @State private var savePulse = 0

    private enum Field: Hashable {
        case name, calories, protein, carbs, fat, sugar
    }

    private var currentInput: MacroInput {
        MacroInput(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            calories: NutritionMath.parse(calories),
            protein: NutritionMath.parse(protein),
            carbs: NutritionMath.parse(carbs),
            fat: NutritionMath.parse(fat),
            sugar: NutritionMath.parse(sugar)
        )
    }

    private var hasInput: Bool {
        [calories, protein, carbs, fat, sugar].contains {
            !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    private var score: NutritionScore { NutritionMath.score(currentInput) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                ScreenHeader(title: "Score", subtitle: "What share of the calories come from protein?")
                ringBlock
                metrics
                macroBlock
                inputCard
                samples
                ServingMultiplierPicker(multiplier: $multiplier)
                actions
            }
            .padding(.horizontal, 16)
            .padding(.top, 4)
            .padding(.bottom, 8)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.canvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Color.clear.frame(height: 18)
        }
        .toolbar(.hidden, for: .navigationBar)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { focused = nil }
            }
        }
        .toast($toast)
        .sensoryFeedback(.success, trigger: logPulse)
        .sensoryFeedback(.success, trigger: savePulse)
    }

    private var ringBlock: some View {
        VStack(spacing: 6) {
            PurityRing(
                percent: hasInput ? score.purityPercent : 0,
                grade: hasInput ? score.grade : nil,
                size: 142
            )
                .frame(maxWidth: .infinity)
            Text(hasInput ? gradeCaption : "Enter macros, or tap a sample.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        }
    }

    private var gradeCaption: String {
        "A+ needs 70% purity and at most 2 g sugar."
    }

    private var metrics: some View {
        HStack(spacing: 8) {
            metric("Purity", hasInput ? Format.percent(score.purityPercent) : "—")
            metric("Per 100 kcal", hasInput ? Format.grams(score.proteinPer100kcal) : "—")
            metric("Extras", hasInput ? Format.grams(score.extrasGrams) : "—")
        }
    }

    private func metric(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(value)
                .font(.headline.weight(.semibold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private var macroBlock: some View {
        MacroCalorieBar(score: hasInput ? score : NutritionMath.score(MacroInput()))
            .cardStyle()
    }

    private var inputCard: some View {
        VStack(spacing: 8) {
            nameField
            HStack(spacing: 8) {
                macroField("Calories", unit: "kcal", text: $calories, field: .calories)
                macroField("Protein", unit: "g", text: $protein, field: .protein)
            }
            HStack(spacing: 8) {
                macroField("Carbs", unit: "g", text: $carbs, field: .carbs)
                macroField("Fat", unit: "g", text: $fat, field: .fat)
            }
            macroField("Sugar", unit: "g", text: $sugar, field: .sugar)
        }
        .cardStyle(padding: 12)
    }

    private var nameField: some View {
        HStack(spacing: 8) {
            Text("Name")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            TextField("Optional", text: $name)
                .focused($focused, equals: .name)
                .textInputAutocapitalization(.words)
                .submitLabel(.done)
                .multilineTextAlignment(.trailing)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func macroField(_ title: String, unit: String, text: Binding<String>, field: Field) -> some View {
        HStack(spacing: 4) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 4)
            TextField("0", text: text)
                .focused($focused, equals: field)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .font(.body.weight(.semibold))
                .monospacedDigit()
                .frame(minWidth: 36)
            Text(unit)
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .frame(width: unit == "kcal" ? 32 : 14, alignment: .leading)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var samples: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Samples")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(BuiltInFoods.samples) { food in
                        Button {
                            apply(food)
                        } label: {
                            Text(food.name)
                                .font(.caption.weight(.semibold))
                                .lineLimit(1)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 7)
                                .background(isSelected(food) ? Theme.emerald : Theme.card, in: Capsule())
                                .foregroundStyle(isSelected(food) ? Color(uiColor: .systemBackground) : Color.primary)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Fill \(food.name)")
                    }
                }
                .padding(.vertical, 1)
            }
            .scrollIndicators(.hidden)
        }
    }

    private var actions: some View {
        HStack(spacing: 10) {
            Button(action: saveFood) {
                Text("Save to Library")
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 44)
            }
            .buttonStyle(.bordered)

            Button(action: logFood) {
                Text("Log to Today")
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
        }
        .disabled(!hasInput)
    }

    private func isSelected(_ food: CatalogFood) -> Bool {
        name == food.name
            && calories == Format.fieldNumber(food.calories)
            && protein == Format.fieldNumber(food.protein)
            && carbs == Format.fieldNumber(food.carbs)
            && fat == Format.fieldNumber(food.fat)
            && sugar == Format.fieldNumber(food.sugar)
    }

    private func apply(_ food: CatalogFood) {
        name = food.name
        calories = Format.fieldNumber(food.calories)
        protein = Format.fieldNumber(food.protein)
        carbs = Format.fieldNumber(food.carbs)
        fat = Format.fieldNumber(food.fat)
        sugar = Format.fieldNumber(food.sugar)
        focused = nil
    }

    private func logFood() {
        guard hasInput else { return }
        var input = currentInput
        if input.name.isEmpty { input.name = "Untitled food" }
        FoodLogging.log(input: input, serving: "As entered", multiplier: multiplier, in: modelContext)
        logPulse += 1
        toast = "Logged to Today"
    }

    private func saveFood() {
        guard hasInput else { return }
        let input = currentInput.sanitized
        let foodName = input.name.isEmpty ? "Custom food" : input.name
        let saved = SavedFood(
            name: foodName,
            serving: "As entered",
            calories: input.calories,
            protein: input.protein,
            carbs: input.carbs,
            fat: input.fat,
            sugar: input.sugar
        )
        modelContext.insert(saved)
        savePulse += 1
        toast = "Saved \(foodName)"
    }
}
