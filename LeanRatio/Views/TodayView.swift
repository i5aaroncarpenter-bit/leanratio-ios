import Charts
import SwiftData
import SwiftUI

struct TodayView: View {
    @Environment(SessionState.self) private var session
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FoodLogEntry.loggedAt, order: .forward) private var logs: [FoodLogEntry]
    @AppStorage(SettingsKey.proteinGoal) private var proteinGoal = 180.0
    @AppStorage(SettingsKey.sugarLimit) private var sugarLimit = 36.0
    @AppStorage(SettingsKey.fatLimit) private var fatLimit = 70.0
    @State private var showSettings = false

    private var todayLogs: [FoodLogEntry] {
        logs
            .filter { Calendar.current.isDateInToday($0.loggedAt) }
            .sorted { $0.loggedAt < $1.loggedAt }
    }

    private var totalProtein: Double { todayLogs.reduce(0) { $0 + $1.protein } }
    private var totalCalories: Double { todayLogs.reduce(0) { $0 + $1.calories } }
    private var totalSugar: Double { todayLogs.reduce(0) { $0 + $1.sugar } }
    private var totalFat: Double { todayLogs.reduce(0) { $0 + $1.fat } }

    private var averagePurity: Double {
        guard totalCalories > 0 else { return 0 }
        let weighted = todayLogs.reduce(0.0) { partial, log in
            partial + NutritionMath.score(log.scaledInput).purityPercent * log.calories
        }
        return weighted / totalCalories
    }

    private var week: [ProteinDay] {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: .now)
        return (0..<7).reversed().map { offset in
            let date = calendar.date(byAdding: .day, value: -offset, to: start) ?? start
            let protein = logs
                .filter { calendar.isDate($0.loggedAt, inSameDayAs: date) }
                .reduce(0.0) { $0 + $1.protein }
            return ProteinDay(date: date, protein: protein)
        }
    }

    private var yMax: Double {
        let peak = max(proteinGoal, week.map(\.protein).max() ?? 0)
        let padded = max(peak * 1.16, 80)
        return (padded / 10).rounded(.up) * 10
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    header
                    hero
                    guardrails
                    chartCard
                }
                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 8, trailing: 16))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            }

            Section {
                if todayLogs.isEmpty {
                    ContentUnavailableView(
                        "Nothing logged yet",
                        systemImage: "fork.knife",
                        description: Text("Score a food and tap Log to Today.")
                    )
                    .listRowBackground(Color.clear)
                    Button("Score a food") { session.tab = .score }
                        .frame(maxWidth: .infinity)
                } else {
                    ForEach(todayLogs) { log in
                        TodayFoodRow(log: log)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    modelContext.delete(log)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
            } header: {
                Text("Logged")
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .padding(.bottom, 58)
        .background(Theme.canvas.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showSettings) {
            SettingsSheet()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Today")
                    .font(.title2.weight(.bold))
                Text(Date.now, format: .dateTime.weekday(.wide).month(.wide).day())
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                showSettings = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.body.weight(.semibold))
                    .frame(width: 44, height: 36)
            }
            .accessibilityLabel("Settings")
        }
        .accessibilityAddTraits(.isHeader)
    }

    private var hero: some View {
        HStack(spacing: 14) {
            GoalRing(progress: proteinGoal > 0 ? totalProtein / proteinGoal : 0)
                .frame(width: 92, height: 92)
            VStack(alignment: .leading, spacing: 4) {
                Text(Format.grams(totalProtein))
                    .font(.system(.title, design: .rounded, weight: .bold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text("of \(Format.whole(proteinGoal)) g protein")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("\(Format.percent(averagePurity)) avg purity · \(Format.kcal(totalCalories))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .cardStyle()
        .accessibilityElement(children: .combine)
    }

    private var guardrails: some View {
        HStack(spacing: 8) {
            GuardrailMeter(title: "Sugar", value: totalSugar, limit: sugarLimit, tint: Theme.sugar)
            GuardrailMeter(title: "Fat", value: totalFat, limit: fatLimit, tint: Theme.fat)
        }
    }

    private var chartCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("7-day protein")
                .font(.headline)
            Chart {
                ForEach(week) { day in
                    BarMark(
                        x: .value("Day", day.date, unit: .day),
                        y: .value("Protein", day.protein)
                    )
                    .foregroundStyle(Theme.emerald)
                    .cornerRadius(5)
                }
                RuleMark(y: .value("Goal", proteinGoal))
                    .foregroundStyle(Color.primary.opacity(0.45))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 3]))
                    .annotation(position: .top, alignment: .trailing) {
                        Text("Goal \(Format.whole(proteinGoal)) g")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .padding(.trailing, 2)
                    }
            }
            .chartYScale(domain: 0...yMax)
            .chartPlotStyle { plot in
                plot.padding(.top, 8)
            }
            .chartXAxis(.hidden)
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(Color.primary.opacity(0.06))
                    AxisValueLabel()
                        .font(.caption2)
                }
            }
            .frame(height: 168)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(chartSummary)
            HStack(spacing: 0) {
                ForEach(week) { day in
                    Text(day.date, format: .dateTime.weekday(.narrow))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.leading, 32)
            .accessibilityHidden(true)
        }
        .cardStyle()
    }

    private var chartSummary: String {
        let today = Format.grams(totalProtein)
        return "Seven day protein chart. Goal \(Format.whole(proteinGoal)) grams. Today \(today)."
    }
}

private struct ProteinDay: Identifiable {
    var date: Date
    var protein: Double
    var id: Date { date }
}

private struct TodayFoodRow: View {
    var log: FoodLogEntry

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(log.name)
                    .font(.body.weight(.semibold))
                    .lineLimit(1)
                Text("\(Format.multiplier(log.multiplier)) · \(log.loggedAt, format: .dateTime.hour().minute())")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 2) {
                Text(Format.grams(log.protein))
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                Text(Format.kcal(log.calories))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

private struct GuardrailMeter: View {
    var title: String
    var value: Double
    var limit: Double
    var tint: Color

    private var over: Bool { limit > 0 && value > limit + 0.05 }
    private var fraction: Double {
        guard limit > 0 else { return 0 }
        return min(max(value / limit, 0), 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.caption.weight(.semibold))
                Spacer()
                Text("\(Format.grams(value))")
                    .font(.caption.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(over ? Theme.warning : .primary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.primary.opacity(0.08))
                    Capsule()
                        .fill(over ? Theme.warning : tint)
                        .frame(width: max(geo.size.width * fraction, value > 0 ? 6 : 0))
                }
            }
            .frame(height: 8)
            Text(over ? "Over \(Format.whole(limit)) g" : "of \(Format.whole(limit)) g")
                .font(.caption2)
                .foregroundStyle(over ? Theme.warning : .secondary)
                .lineLimit(1)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

struct SettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(SettingsKey.proteinGoal) private var proteinGoal = 180.0
    @AppStorage(SettingsKey.sugarLimit) private var sugarLimit = 36.0
    @AppStorage(SettingsKey.fatLimit) private var fatLimit = 70.0

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Stepper(value: $proteinGoal, in: 40...300, step: 5) {
                        valueRow("Protein goal", proteinGoal)
                    }
                } header: {
                    Text("Daily protein")
                } footer: {
                    Text("The ring and the 7-day chart both use this goal.")
                }

                Section {
                    Stepper(value: $sugarLimit, in: 5...120, step: 1) {
                        valueRow("Sugar max", sugarLimit)
                    }
                    Stepper(value: $fatLimit, in: 10...200, step: 1) {
                        valueRow("Fat max", fatLimit)
                    }
                } header: {
                    Text("Guardrails")
                } footer: {
                    Text("Today tints sugar and fat when a day goes past these reminders. LeanRatio is a food log, not medical advice.")
                }

                Section {
                    Button("Reset to defaults") {
                        proteinGoal = 180
                        sugarLimit = 36
                        fatLimit = 70
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func valueRow(_ title: String, _ value: Double) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text("\(Format.whole(value)) g")
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }
}
