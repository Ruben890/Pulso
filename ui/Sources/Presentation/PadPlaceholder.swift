import Foundation

extension Pad {
  static let empty = Pad(
    id: "", vid: 0, pid: 0, approved: 0, product: localized(CommonMessage.noControllers),
    serial: nil,
    leftYToRightXPermille: nil, protocol: .gamepad)
}
