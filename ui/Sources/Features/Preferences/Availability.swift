import Foundation

extension Hub {
  var authorized: Bool { authorization == .allowed }
  var status: String {
    guard active, !pad.isOffline else { return localized(CommonMessage.disconnected) }
    return pad.isBluetooth
      ? localized(CommonMessage.bluetoothConnected) : localized(CommonMessage.usbConnected)
  }

  var profileStatus: String {
    if invalid { return localized(CommonMessage.cannotReadProfile) }
    if !active { return localized(PreferencesMessage.noDevice) }
    if pad.hasDraft { return localized(PreferencesMessage.draftSetupPending) }
    if let name = profiles.activeName { return localized(PreferencesMessage.profileText) + name }
    return localized(PreferencesMessage.noActiveProfile)
  }

  var output: String {
    guard active else { return localized(PreferencesMessage.noDevice) }
    if pad.isOffline { return localized(CommonMessage.pairedWithThisMacDisconnected) }
    if pad.nativeHID == 1 { return localized(PreferencesMessage.availableThroughNativeHid) }
    if pad.published == 1 { return localized(PreferencesMessage.availableThroughPulso) }
    if pad.approved != 1 { return localized(PreferencesMessage.unverifiedProtocol) }
    switch authorization {
    case .checking, .failure:
      return localized(authorization.rawValue)
    case .missing:
      return localized(PreferencesMessage.permissionRequiredToPublishTheController)
    case .allowed:
      break
    }
    if service == nil { return localized(PreferencesMessage.serviceStopped) }
    return localized(PreferencesMessage.waitingForHidDevice)
  }

  func verify() async {
    guard !checkingSignature else { return }
    checkingSignature = true
    defer {
      checkingSignature = false
      signatureCheckedAt = Date()
    }
    do {
      _ = try await Bridge.run(DriverCommand.check, tool: Bridge.adapter)
      authorization = .allowed
    } catch Bridge.Failure.missingPermission { authorization = .missing } catch {
      authorization = .failure
    }
  }
}
