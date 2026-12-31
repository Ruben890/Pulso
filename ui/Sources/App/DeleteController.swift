import Foundation

extension Hub {
  func deleteController(_ device: Pad) {
    guard !saving, pads.contains(device), membership.canDelete(device) else {
      error = localized(CommonMessage.sharedProfileConflict)
      return
    }
    if device.linkedKey() != nil {
      AppPreferences.standard.setLink(nil, for: device)
      forget(device)
      return
    }
    do {
      try ControllerRemoval(device: device, folder: Pad.folder).removeFiles()
      AppPreferences.standard.removePreferences(for: device)
      if profileRequest == device.id { profileRequest = nil }
      connectionNotice = ""
      forget(device)
      motionServer.forget(device.sharedKey)
    } catch {
      self.error = localized(CommonMessage.couldNotDeleteTheControllerData)
    }
  }
}
