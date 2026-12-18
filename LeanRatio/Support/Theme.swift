import SwiftUI
import UIKit

enum Theme {
    static let emerald = Color(hexLight: 0x0E8A5F, hexDark: 0x3DDC97)
    static let emeraldBright = Color(hexLight: 0x10B981, hexDark: 0x34D399)
    static let carbs = Color(hexLight: 0xC4841D, hexDark: 0xF0B429)
    static let fat = Color(hexLight: 0xD4536A, hexDark: 0xFF8A98)
    static let sugar = Color(hexLight: 0x7A5AC4, hexDark: 0xC4B0FF)
    static let warning = Color(hexLight: 0xC4475A, hexDark: 0xFF8A98)
    static let gradeA = Color(hexLight: 0x14804A, hexDark: 0x5DDC8A)
    static let gradeB = Color(hexLight: 0x0F7A78, hexDark: 0x4ED4CF)
    static let gradeC = Color(hexLight: 0xB86E00, hexDark: 0xF0B429)
    static let gradeD = Color(hexLight: 0xC4475A, hexDark: 0xFF8A98)

    static var canvas: Color { Color(uiColor: .systemGroupedBackground) }
    static var card: Color { Color(uiColor: .secondarySystemGroupedBackground) }
}

extension CleanGrade {
    var color: Color {
        switch self {
        case .aPlus: Theme.emerald
        case .a: Theme.gradeA
        case .b: Theme.gradeB
        case .c: Theme.gradeC
        case .d: Theme.gradeD
        }
    }
}

extension Color {
    init(hexLight: UInt32, hexDark: UInt32) {
        self.init(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? hexDark : hexLight
            return UIColor(rgb: hex)
        })
    }
}

extension UIColor {
    convenience init(rgb: UInt32) {
        let red = CGFloat((rgb >> 16) & 0xFF) / 255
        let green = CGFloat((rgb >> 8) & 0xFF) / 255
        let blue = CGFloat(rgb & 0xFF) / 255
        self.init(red: red, green: green, blue: blue, alpha: 1)
    }
}
