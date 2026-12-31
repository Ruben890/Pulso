import Foundation

extension AppPreferences {
  func removePreferences(for device: Pad) {
    defaults.removeObject(forKey: device.aliasKey)
    LabHistory.remove(device.labKey, from: defaults)
    defaults.removeObject(forKey: BatteryHistory.storage(device.sharedKey))
    MotionRoute.remove(device.sharedKey, defaults: defaults)
    if device.vid > 0 {
      let prefix = device.artworkPrefix
      for suffix in [ArtworkField.shell, .grip, .theme, .icon, .custom].map(\.rawValue) {
        defaults.removeObject(forKey: prefix + suffix)
      }
    }
  }

  func alias(for key: String) -> String? {
    defaults.string(forKey: PreferenceKey.aliasPrefix + key)
  }

  func setAlias(_ title: String?, for device: Pad) {
    guard let title else {
      defaults.removeObject(forKey: device.aliasKey)
      return
    }
    defaults.set(title, forKey: device.aliasKey)
  }

  func setLink(_ key: String?, for device: Pad) {
    guard let key else {
      defaults.removeObject(forKey: device.transportLinkKey)
      return
    }
    defaults.set(key, forKey: device.transportLinkKey)
  }

  func reminder(for key: String) -> ChargeReminder {
    ChargeReminder(rawValue: defaults.integer(forKey: key)) ?? .disabled
  }

  func clearGyro(_ registration: String) {
    defaults.removeObject(forKey: GyroCalibration.key(registration))
  }

  func saveGyro(_ bias: SIMD3<Double>, for registration: String) {
    defaults.set([bias.x, bias.y, bias.z], forKey: GyroCalibration.key(registration))
  }
}

extension Pad {
  var labKey: String { PreferenceKey.labResult + key }
}
