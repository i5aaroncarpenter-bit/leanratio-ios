import SwiftUI

struct CardModifier: ViewModifier {
    var padding: CGFloat = 14

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

extension View {
    func cardStyle(padding: CGFloat = 14) -> some View {
        modifier(CardModifier(padding: padding))
    }

    func toast(_ message: Binding<String?>) -> some View {
        modifier(ToastModifier(message: message))
    }
}

struct ToastModifier: ViewModifier {
    @Binding var message: String?

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if let message {
                    Text(message)
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(.top, 6)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(.spring(duration: 0.35), value: message)
            .task(id: message) {
                guard message != nil else { return }
                try? await Task.sleep(for: .seconds(1.6))
                message = nil
            }
    }
}

struct GradeBadge: View {
    var grade: CleanGrade

    var body: some View {
        Text(grade.rawValue)
            .font(.caption.weight(.bold))
            .foregroundStyle(grade.color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(grade.color.opacity(0.14), in: Capsule())
            .accessibilityLabel("Grade \(grade.accessibilityName)")
    }
}

struct PurityRing: View {
    var percent: Double
    var grade: CleanGrade?
    var size: CGFloat = 168

    @State private var animated: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .largeTitle) private var scaledSize: CGFloat = 168

    private var ringSize: CGFloat { size == 168 ? scaledSize : size }

    private var shown: Double {
        if LaunchConfig.isDemoScreenshots || reduceMotion { return percent }
        return animated
    }

    var body: some View {
        let line = ringSize * 0.085
        ZStack {
            Circle()
                .stroke(Color.primary.opacity(0.08), lineWidth: line)
            Circle()
                .trim(from: 0, to: max(0, min(shown, 100)) / 100)
                .stroke(
                    grade?.color ?? Color.secondary.opacity(0.35),
                    style: StrokeStyle(lineWidth: line, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                if let grade {
                    Text(grade.rawValue)
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                        .foregroundStyle(grade.color)
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                    Text(Format.percent(percent))
                        .font(.title3.weight(.semibold))
                        .monospacedDigit()
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                    Text("purity")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("—")
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                        .foregroundStyle(.secondary)
                    Text("purity")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(line + 8)
        }
        .frame(width: ringSize, height: ringSize)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
        .onAppear { animate(to: percent) }
        .onChange(of: percent) { _, newValue in animate(to: newValue) }
    }

    private var accessibilityText: String {
        if let grade {
            "Clean grade \(grade.accessibilityName), \(Format.percent(percent)) protein purity"
        } else {
            "Protein purity, no food entered"
        }
    }

    private func animate(to value: Double) {
        guard !LaunchConfig.isDemoScreenshots else { return }
        if reduceMotion {
            animated = value
        } else {
            withAnimation(.spring(duration: 0.7)) { animated = value }
        }
    }
}

struct GoalRing: View {
    var progress: Double

    @State private var animated: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var clamped: Double { min(max(progress, 0), 1) }

    private var shown: Double {
        if LaunchConfig.isDemoScreenshots || reduceMotion { return clamped }
        return animated
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.primary.opacity(0.08), lineWidth: 10)
            Circle()
                .trim(from: 0, to: shown)
                .stroke(Theme.emerald, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text(Format.percent(max(progress, 0) * 100))
                .font(.subheadline.weight(.bold))
                .monospacedDigit()
                .minimumScaleFactor(0.6)
                .lineLimit(1)
        }
        .accessibilityLabel("\(Format.percent(progress * 100)) of protein goal")
        .onAppear { animate(to: clamped) }
        .onChange(of: clamped) { _, newValue in animate(to: newValue) }
    }

    private func animate(to value: Double) {
        guard !LaunchConfig.isDemoScreenshots else { return }
        if reduceMotion {
            animated = value
        } else {
            withAnimation(.spring(duration: 0.7)) { animated = value }
        }
    }
}

struct MacroCalorieBar: View {
    var score: NutritionScore

    private var total: Double {
        score.proteinCalories + score.carbCalories + score.fatCalories
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Calorie split")
                .font(.subheadline.weight(.semibold))
            GeometryReader { geo in
                let width = geo.size.width
                HStack(spacing: 0) {
                    if total > 0 {
                        slice(score.proteinCalories, Theme.emeraldBright, width)
                        slice(score.carbCalories, Theme.carbs, width)
                        slice(score.fatCalories, Theme.fat, width)
                    } else {
                        Capsule().fill(Color.primary.opacity(0.08))
                    }
                }
                .clipShape(Capsule())
            }
            .frame(height: 14)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Protein \(Int(score.proteinCalories.rounded())) calories, carbs \(Int(score.carbCalories.rounded())), fat \(Int(score.fatCalories.rounded()))")
            HStack(spacing: 10) {
                legend("Protein", Theme.emeraldBright, score.proteinCalories)
                legend("Carbs", Theme.carbs, score.carbCalories)
                legend("Fat", Theme.fat, score.fatCalories)
            }
        }
    }

    private func slice(_ calories: Double, _ color: Color, _ width: CGFloat) -> some View {
        Rectangle()
            .fill(color)
            .frame(width: calories > 0 ? max(width * calories / total, 4) : 0)
    }

    private func legend(_ title: String, _ color: Color, _ calories: Double) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text("\(title) \(Int(calories.rounded()))")
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .font(.caption2)
    }
}

struct ServingMultiplierPicker: View {
    @Binding var multiplier: Double

    private let choices: [(String, Double)] = [("0.5×", 0.5), ("1×", 1), ("1.5×", 1.5), ("2×", 2)]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Serving")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Picker("Serving multiplier", selection: $multiplier) {
                ForEach(choices, id: \.1) { label, value in
                    Text(label).tag(value)
                }
            }
            .pickerStyle(.segmented)
        }
    }
}

struct ScreenHeader: View {
    var title: String
    var subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.title2.weight(.bold))
            Text(subtitle)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityAddTraits(.isHeader)
    }
}
