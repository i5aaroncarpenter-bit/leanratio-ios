import Foundation

enum Format {
    static func percent(_ value: Double) -> String {
        let safe = value.isFinite ? value : 0
        if abs(safe - safe.rounded()) < 0.05 {
            return "\(Int(safe.rounded()))%"
        }
        return String(format: "%.1f%%", safe)
    }

    static func grams(_ value: Double) -> String {
        let safe = value.isFinite ? value : 0
        if abs(safe - safe.rounded()) < 0.05 {
            return "\(Int(safe.rounded())) g"
        }
        return String(format: "%.1f g", safe)
    }

    static func kcal(_ value: Double) -> String {
        let safe = value.isFinite ? value : 0
        return "\(Int(safe.rounded())) kcal"
    }

    static func whole(_ value: Double) -> String {
        let safe = value.isFinite ? value : 0
        return "\(Int(safe.rounded()))"
    }

    static func multiplier(_ value: Double) -> String {
        let safe = value.isFinite ? value : 1
        let doubled = (safe * 2).rounded()
        if abs(safe * 2 - doubled) < 0.001 {
            let halves = Int(doubled)
            if halves % 2 == 0 {
                return "\(halves / 2)×"
            }
            return "\(halves / 2).5×"
        }
        return String(format: "%.1f×", safe)
    }

    static func fieldNumber(_ value: Double) -> String {
        let tenths = (value * 10).rounded() / 10
        if abs(tenths - tenths.rounded()) < 0.001 {
            return String(Int(tenths.rounded()))
        }
        return String(format: "%.1f", tenths)
    }
}
