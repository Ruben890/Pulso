import Foundation

extension VibrationPreset {
  var title: String {
    switch self {
    case .soft: return localized(CommonMessage.soft)
    case .balanced: return localized(CommonMessage.balanced)
    case .strong: return localized(CommonMessage.strong)
    case .double: return localized(CommonMessage.doublePulse)
    }
  }
}
