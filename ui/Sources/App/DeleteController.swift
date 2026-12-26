import Foundation

extension Hub {
  func deleteController(_ device: Pad) {
    guard !saving, pads.contains(device), membership.canDelete(device) else {
      error = localized("El mando cambió o comparte sus perfiles con otro mando.")
      return
    }
    if device.linkedKey() != nil {
      UserDefaults.standard.removeObject(forKey: device.transportLinkKey)
      forget(device)
      return
    }
    do {
      try ControllerRemoval(device: device, folder: Pad.folder).removeFiles()
      let defaults = UserDefaults.standard
      defaults.removeObject(forKey: device.aliasKey)
      defaults.removeObject(forKey: device.labKey)
      defaults.removeObject(forKey: BatteryHistory.storage(device.sharedKey))
      if motionServer.assignments[device.sharedKey] != nil {
        motionServer.assign(device.sharedKey, index: -1)
      }
      MotionRoute.remove(device.sharedKey, defaults: defaults)
      if device.vid > 0 {
        let prefix = AppearanceStore(pad: device, angle: .front).prefix
        for suffix in ["shell", "grip", "theme", "icon", "custom"] {
          defaults.removeObject(forKey: prefix + suffix)
        }
      }
      if profileRequest == device.id { profileRequest = nil }
      connectionNotice = ""
      forget(device)
    } catch {
      self.error = localized("No se pudieron eliminar los datos del mando.")
    }
  }
}
