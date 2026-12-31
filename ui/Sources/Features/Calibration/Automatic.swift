import Foundation

extension Hub {
  func calibrate() async -> String {
    guard canEdit && (pad.isBluetooth || service == nil) else {
      return localized(CalibrationMessage.cannotAccessTheControllerCheckTheConnection)
    }
    let current = pad
    saving = true
    defer { saving = false }
    error = ""
    let data: Data
    do {
      data = try await Bridge.run(current.arguments(for: .center))
      guard
        try await Bridge.scan().contains(where: {
          $0.id == current.id && $0.registrationKey == current.registrationKey
        }), pad.id == current.id, pad.registrationKey == current.registrationKey
      else {
        return localized(CalibrationMessage.controllerChangedOrDisconnectedSelectItAgain)
      }
    } catch {
      return localized(CalibrationMessage.cannotAccessTheControllerCheckTheConnection)
    }
    do {
      var copy = settings
      try copy.center(data)
      if (current.leftYToRightXPermille ?? 0) != 0, let minimum = current.profile?.zones.last {
        copy.percent[1] = max(minimum, copy.percent[1])
      }
      try copy.write(current)
      profiles = ProfileDocument(settings: copy, book: profiles).book
      settings = copy
      return ""
    } catch CenterFailure.insufficient {
      return localized(CalibrationMessage.insufficientReadings)
    } catch CenterFailure.unstable {
      return localized(CalibrationMessage.readingsVaryTooMuchOrAreFar)
    } catch {
      return localized(CalibrationMessage.couldNotSaveTheCalibration)
    }
  }
}
