import Foundation

struct NativeCapabilities: Decodable, Equatable {
  let buttons: Int?
  let axes: Int?
  let hat: Int?
  let transport: String?
  let batteryPercent: Int?
}

extension Pad {
  var batteryLevel: Int? {
    guard let level = hid?.batteryPercent, (0...100).contains(level) else { return nil }
    return level
  }

  var bluetoothSummary: String {
    var details = [brand, hid?.transport ?? "Bluetooth", self.protocol.rawValue].compactMap { $0 }
    if let buttons = hid?.buttons { details.append(localized("%ld botones", buttons)) }
    if let axes = hid?.axes { details.append(localized("%ld ejes", axes)) }
    return details.joined(separator: " · ")
  }
}
