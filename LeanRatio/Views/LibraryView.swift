import SwiftData
import SwiftUI

enum LibraryFilter: Hashable, Identifiable {
    case all
    case category(FoodCategory)

    var id: String {
        switch self {
        case .all: "all"
        case .category(let category): category.rawValue
        }
    }

    var title: String {
        switch self {
        case .all: "All"
        case .category(let category): category.rawValue
        }
    }

    var chipTitle: String {
        switch self {
        case .all: "All"
        case .category(.jerky): "Jerky"
        case .category(.poultry): "Poultry"
        case .category(.seafood): "Seafood"
        case .category(.dairy): "Dairy"
        case .category(.powders): "Bars"
        case .category(.plant): "Plant"
        case .category(.saved): "Saved"
        }
    }

    static var chips: [LibraryFilter] {
        [.all]
            + FoodCategory.allCases.filter { $0 != .saved }.map { LibraryFilter.category($0) }
            + [.category(.saved)]
    }
}

struct LibraryView: View {
    @Query(sort: \SavedFood.createdAt, order: .reverse) private var savedFoods: [SavedFood]
    @Environment(\.modelContext) private var modelContext
    @State private var query = ""
    @State private var filter: LibraryFilter = .all
    @State private var sort: FoodSort = .purity

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                ScreenHeader(title: "Library", subtitle: "USDA-based high-protein foods")
                searchField
                chips
                HStack {
                    Text("\(rows.count) foods")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Picker("Sort", selection: $sort) {
                        ForEach(FoodSort.allCases) { item in
                            Text(item.title).tag(item)
                        }
                    }
                    .pickerStyle(.menu)
                    .accessibilityLabel("Sort foods")
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 4)
            .padding(.bottom, 8)

            List {
                if rows.isEmpty {
                    ContentUnavailableView(
                        filter == .category(.saved) ? "No saved foods" : "No matches",
                        systemImage: "magnifyingglass",
                        description: Text(
                            filter == .category(.saved)
                                ? "Save a score and it will show up here."
                                : "Try another name or category."
                        )
                    )
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(rows) { row in
                        NavigationLink {
                            FoodDetailView(food: row.food, saved: row.saved)
                        } label: {
                            LibraryFoodRow(food: row.food)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            if let saved = row.saved {
                                Button(role: .destructive) {
                                    modelContext.delete(saved)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
                Text("Built-in foods use typical USDA FoodData Central values for the serving listed. Foods you save keep the macros you entered.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
        .padding(.bottom, 58)
        .background(Theme.canvas.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Search foods", text: $query)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var chips: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ForEach(LibraryFilter.chips) { item in
                    let selected = filter == item
                    Button {
                        filter = item
                    } label: {
                        Text(item.chipTitle)
                            .font(.subheadline.weight(.medium))
                            .lineLimit(1)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 8)
                            .background(selected ? Theme.emerald : Theme.card, in: Capsule())
                            .foregroundStyle(selected ? Color(uiColor: .systemBackground) : Color.primary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.title)
                }
            }
            .padding(.vertical, 1)
        }
        .scrollIndicators(.hidden)
    }

    private var rows: [LibraryRowModel] {
        let savedRows = savedFoods.map {
            LibraryRowModel(id: "saved-\($0.id.uuidString)", food: $0.snapshot, saved: $0)
        }
        let catalogRows = BuiltInFoods.all.map {
            LibraryRowModel(id: "catalog-\($0.name)", food: $0.snapshot, saved: nil)
        }
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let filtered = (savedRows + catalogRows).filter { row in
            let matchesFilter: Bool
            switch filter {
            case .all:
                matchesFilter = true
            case .category(let category):
                matchesFilter = row.food.category == category
            }
            let haystack = "\(row.food.name) \(row.food.category.rawValue) \(row.food.serving)"
            let matchesQuery = trimmed.isEmpty || haystack.localizedStandardContains(trimmed)
            return matchesFilter && matchesQuery
        }
        return filtered.sorted { lhs, rhs in
            switch sort {
            case .purity:
                if lhs.food.score.purityPercent != rhs.food.score.purityPercent {
                    return lhs.food.score.purityPercent > rhs.food.score.purityPercent
                }
                return lhs.food.name < rhs.food.name
            case .density:
                if lhs.food.score.proteinPer100kcal != rhs.food.score.proteinPer100kcal {
                    return lhs.food.score.proteinPer100kcal > rhs.food.score.proteinPer100kcal
                }
                return lhs.food.name < rhs.food.name
            case .sugar:
                if lhs.food.sugar != rhs.food.sugar {
                    return lhs.food.sugar < rhs.food.sugar
                }
                return lhs.food.score.purityPercent > rhs.food.score.purityPercent
            }
        }
    }
}

private struct LibraryRowModel: Identifiable {
    var id: String
    var food: FoodSnapshot
    var saved: SavedFood?
}

private struct LibraryFoodRow: View {
    var food: FoodSnapshot

    var body: some View {
        HStack(spacing: 10) {
            GradeBadge(grade: food.score.grade)
            VStack(alignment: .leading, spacing: 2) {
                Text(food.name)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                Text("\(food.serving) · \(Format.grams(food.protein)) protein")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            Text(Format.percent(food.score.purityPercent))
                .font(.subheadline.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(.primary)
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }
}

struct FoodDetailView: View {
    var food: FoodSnapshot
    var saved: SavedFood?

    @Environment(SessionState.self) private var session
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var multiplier = 1.0
    @State private var toast: String?
    @State private var logPulse = 0
    @State private var confirmDelete = false

    private var score: NutritionScore { food.score }

    private var purityWasCapped: Bool {
        guard food.calories > 0 else { return false }
        return (food.protein * 4 / food.calories * 100) > 100.05
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(spacing: 8) {
                    PurityRing(percent: score.purityPercent, grade: score.grade, size: 150)
                    Text(food.serving)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    detailStat("Calories", Format.kcal(food.calories))
                    detailStat("Protein", Format.grams(food.protein))
                    detailStat("Carbs", Format.grams(food.carbs))
                    detailStat("Fat", Format.grams(food.fat))
                    detailStat("Sugar", Format.grams(food.sugar))
                    detailStat("Per 100 kcal", Format.grams(score.proteinPer100kcal))
                }

                MacroCalorieBar(score: score).cardStyle()

                if purityWasCapped {
                    Text("Label calories round below the protein calories, so purity is capped at 100%.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                ServingMultiplierPicker(multiplier: $multiplier)

                Button(action: logFood) {
                    Text("Log to Today")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 48)
                }
                .buttonStyle(.borderedProminent)

                Button {
                    session.sendToCompare(food)
                } label: {
                    Text("Send to Compare")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 48)
                }
                .buttonStyle(.bordered)

                Text(food.category == .saved
                     ? "Saved on this device from a score you entered."
                     : "Typical USDA FoodData Central values for this serving. Packaged brands vary.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                if saved != nil {
                    Button("Delete saved food", role: .destructive) {
                        confirmDelete = true
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(16)
        }
        .background(Theme.canvas.ignoresSafeArea())
        .navigationTitle(food.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toast($toast)
        .sensoryFeedback(.success, trigger: logPulse)
        .confirmationDialog("Delete this saved food?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                if let saved {
                    modelContext.delete(saved)
                }
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private func detailStat(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func logFood() {
        FoodLogging.log(
            input: food.input,
            serving: food.serving,
            multiplier: multiplier,
            in: modelContext
        )
        logPulse += 1
        toast = "Logged to Today"
    }
}
