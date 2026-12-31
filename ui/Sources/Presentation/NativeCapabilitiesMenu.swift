import Foundation

extension Pad {
  var menuConnection: String {
    if isOffline { return localized(CommonMessage.disconnected) }
    if isBluetooth { return localized(CommonMessage.bluetoothConnected) }
    return localized(CommonMessage.usbConnected)
  }
}
