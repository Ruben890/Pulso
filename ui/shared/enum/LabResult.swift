import Foundation

enum LabResult: Codable, Equatable {
  case reportedFailure
  case partial(buttons: Int, total: Int, travel: Int, triggers: Int, directions: Int)
  case drift(Int)
  case complete
  case stable
  case travel
  case hid

  var text: String {
    switch self {
    case .reportedFailure:
      return localized(CommonMessage.userReportedIssue)
    case .partial(let buttons, let total, let travel, let triggers, let directions):
      return localized(
        CommonMessage.partialButtons8Extremes2Triggers4,
        buttons, total, travel, triggers, directions)
    case .drift(let percent):
      return localized(CommonMessage.lastMeasurementDriftAtRest, percent)
    case .complete:
      return localized(CommonMessage.travelAndCenterVerified)
    case .stable:
      return localized(CommonMessage.stableCenterPartialTest)
    case .travel:
      return localized(CommonMessage.fullTravelCheckCenter)
    case .hid:
      return localized(CommonMessage.hidInputReceivedNoAxisDetails)
    }
  }
}
