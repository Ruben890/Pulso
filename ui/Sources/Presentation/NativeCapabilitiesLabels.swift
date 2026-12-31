import Foundation

extension Pad {
  var bluetoothSummary: String {
    var details = [brand, DisplayFormat.bluetooth].compactMap { $0 }
    if let buttons = hid?.buttons { details.append(localized(CommonMessage.buttons, buttons)) }
    if let axes = hid?.axes { details.append(localized(CommonMessage.axes, axes)) }
    return details.joined(separator: " · ")
  }
}
