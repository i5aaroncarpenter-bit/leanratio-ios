import SwiftData
import SwiftUI

enum CompareSide: String, Identifiable {
    case left
    case right
    var id: String { rawValue }

    var title: String {
        switch self {
        case .left: "Food A"
        case .right: "Food B"
        }
    }
}

struct CompareView: View {
    @Environment(SessionState.self) private var session

    var body: some View {
        CompareScreen(session: session)
    }
}

private struct CompareScreen: View {
    @Bindable var session: SessionState
    @Query(sort: \SavedFood.createdAt, order: .reverse) private var savedFoods: [SavedFood]
    @State private var picking: CompareSide?

    private var leftInput: MacroInput? { session.left.resolvedInput }
    private var rightInput: MacroInput? { session.right.resolvedInput }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ScreenHeader(title: "Compare", subtitle: "Purity wins. Sugar and fat break the ties.")
                if let leftInput, let rightInput {
                    winnerBanner(left: leftInput, right: rightInput)
                }
                HStack(alignment: .top, spacing: 10) {
                    foodCard(session.left, side: .left)
                    foodCard(session.right, side: .right)
                }
                if let leftInput, let rightInput {
                    comparisonBars(left: leftInput, right: rightInput)
                    Text("The winner is the higher protein purity. If that matches, more protein per 100 kcal wins, then lower sugar, then lower fat.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text("Choose two foods from the library, or enter your own macros.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 4)
            .padding(.bottom, 20)
        }
        .background(Theme.canvas.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $picking) { side in
            FoodPickerSheet(savedFoods: savedFoods) { choice in
                apply(choice, to: side)
            }
        }
    }

    private func winnerBanner(left: MacroInput, right: MacroInput) -> some View {
        let result = FoodComparison.compare(left, right)
        let leftScore = NutritionMath.score(left)
        let rightScore = NutritionMath.score(right)
        let title: String = switch result.winner {
        case .left: "\(left.name) wins"
        case .right: "\(right.name) wins"
        case .tie: "It’s a tie"
        }
        let detail = detailText(result: result, left: left, right: right, leftScore: leftScore, rightScore: rightScore)
        return HStack(alignment: .top, spacing: 10) {
            Image(systemName: result.winner == .tie ? "equal.circle.fill" : "crown.fill")
                .font(.title3)
                .foregroundStyle(Theme.emerald)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.emerald.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Theme.emerald.opacity(0.35), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }

    private func detailText(
        result: FoodComparison.Result,
        left: MacroInput,
        right: MacroInput,
        leftScore: NutritionScore,
        rightScore: NutritionScore
    ) -> String {
        switch result.metric {
        case .purity:
            "Higher protein purity · \(Format.percent(leftScore.purityPercent)) vs \(Format.percent(rightScore.purityPercent))"
        case .proteinPer100kcal:
            "More protein per 100 kcal · \(Format.grams(leftScore.proteinPer100kcal)) vs \(Format.grams(rightScore.proteinPer100kcal))"
        case .sugar:
            "Lower sugar · \(Format.grams(left.sanitized.sugar)) vs \(Format.grams(right.sanitized.sugar))"
        case .fat:
            "Lower fat · \(Format.grams(left.sanitized.fat)) vs \(Format.grams(right.sanitized.fat))"
        case .none:
            "Even on purity, protein per 100 kcal, sugar, and fat."
        }
    }

    private func foodCard(_ draft: CompareDraft, side: CompareSide) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(side.title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Change") { picking = side }
                    .font(.caption.weight(.semibold))
            }
            if draft.useCustom {
                customFields(side)
            } else if let input = draft.resolvedInput {
                let score = NutritionMath.score(input)
                Text(input.name)
                    .font(.headline)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(Format.percent(score.purityPercent))
                        .font(.title2.weight(.bold))
                        .monospacedDigit()
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                    GradeBadge(grade: score.grade)
                }
                Text("\(Format.grams(input.protein)) protein · \(Format.grams(input.sugar)) sugar")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text("No food yet")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Button("Choose") { picking = side }
                    .buttonStyle(.bordered)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 148, alignment: .topLeading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func customFields(_ side: CompareSide) -> some View {
        let draft = side == .left ? $session.left : $session.right
        return VStack(spacing: 6) {
            miniField("Name", text: draft.name)
            miniField("Calories", text: draft.calories)
            miniField("Protein", text: draft.protein)
            miniField("Carbs", text: draft.carbs)
            miniField("Fat", text: draft.fat)
            miniField("Sugar", text: draft.sugar)
        }
    }

    private func miniField(_ title: String, text: Binding<String>) -> some View {
        HStack {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            TextField("0", text: text)
                .font(.caption.weight(.semibold))
                .multilineTextAlignment(.trailing)
                .keyboardType(title == "Name" ? .default : .decimalPad)
        }
    }

    private func comparisonBars(left: MacroInput, right: MacroInput) -> some View {
        let leftScore = NutritionMath.score(left)
        let rightScore = NutritionMath.score(right)
        return VStack(alignment: .leading, spacing: 14) {
            metricBar(
                "Protein purity",
                left: leftScore.purityPercent,
                right: rightScore.purityPercent,
                higherIsBetter: true,
                format: Format.percent
            )
            metricBar(
                "Protein per 100 kcal",
                left: leftScore.proteinPer100kcal,
                right: rightScore.proteinPer100kcal,
                higherIsBetter: true,
                format: Format.grams
            )
            metricBar(
                "Sugar",
                left: left.sanitized.sugar,
                right: right.sanitized.sugar,
                higherIsBetter: false,
                format: Format.grams
            )
            metricBar(
                "Fat",
                left: left.sanitized.fat,
                right: right.sanitized.fat,
                higherIsBetter: false,
                format: Format.grams
            )
        }
        .cardStyle()
    }

    private func metricBar(
        _ title: String,
        left: Double,
        right: Double,
        higherIsBetter: Bool,
        format: @escaping (Double) -> String
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.semibold))
            barRow(session.left.displayName, value: left, other: right, higherIsBetter: higherIsBetter, format: format)
            barRow(session.right.displayName, value: right, other: left, higherIsBetter: higherIsBetter, format: format)
        }
    }

    private func barRow(
        _ name: String,
        value: Double,
        other: Double,
        higherIsBetter: Bool,
        format: (Double) -> String
    ) -> some View {
        let tied = abs(value - other) < 0.001
        let better = higherIsBetter ? value > other : value < other
        let tint = (tied || better) ? Theme.emeraldBright : Theme.fat
        let scale = max(value, other, 0.0001)
        let fraction = value <= 0 ? 0 : value / scale
        return VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(name)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer()
                Text(format(value))
                    .monospacedDigit()
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.primary.opacity(0.08))
                    Capsule()
                        .fill(tint)
                        .frame(width: geo.size.width * min(max(fraction, 0), 1))
                }
            }
            .frame(height: 8)
        }
    }

    private func apply(_ choice: FoodPick, to side: CompareSide) {
        let draft: CompareDraft
        switch choice {
        case .food(let snapshot):
            draft = CompareDraft(food: snapshot)
        case .custom:
            var custom = CompareDraft()
            custom.useCustom = true
            draft = custom
        }
        if side == .left {
            session.left = draft
        } else {
            session.right = draft
        }
    }
}

private enum FoodPick {
    case food(FoodSnapshot)
    case custom
}

private struct FoodPickerSheet: View {
    var savedFoods: [SavedFood]
    var onPick: (FoodPick) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    private var catalog: [CatalogFood] {
        BuiltInFoods.all
            .filter { matches($0.name) || matches($0.category.rawValue) }
            .sorted { $0.score.purityPercent > $1.score.purityPercent }
    }

    private var saved: [SavedFood] {
        savedFoods.filter { matches($0.name) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        onPick(.custom)
                        dismiss()
                    } label: {
                        Label("Enter custom macros", systemImage: "square.and.pencil")
                    }
                }
                if !saved.isEmpty {
                    Section("Saved") {
                        ForEach(saved) { food in
                            Button {
                                onPick(.food(food.snapshot))
                                dismiss()
                            } label: {
                                pickerRow(food.snapshot)
                            }
                        }
                    }
                }
                Section("Library") {
                    ForEach(catalog) { food in
                        Button {
                            onPick(.food(food.snapshot))
                            dismiss()
                        } label: {
                            pickerRow(food.snapshot)
                        }
                    }
                }
            }
            .searchable(text: $query, prompt: "Search foods")
            .navigationTitle("Choose Food")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func pickerRow(_ food: FoodSnapshot) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(food.name)
                    .foregroundStyle(.primary)
                Text(Format.percent(food.score.purityPercent))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            GradeBadge(grade: food.score.grade)
        }
    }

    private func matches(_ text: String) -> Bool {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty || text.localizedStandardContains(trimmed)
    }
}
