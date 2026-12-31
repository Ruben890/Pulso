enum LabReaderError: String {
  case layout = "Unsupported HID layout"
  case native = "Native driver active"
  case busy = "Busy (USB)"
  case denied = "Permission Required (USB)"
  case unavailable = "HID open failed: check access or busy device"
  case silent = "No native HID input observed"
  case disconnected = "LIBUSB_ERROR_NO_DEVICE"

  var explanation: String {
    switch self {
    case .layout: localized(LabMessage.pulsoDoesNotRecognizeThisHidLayout)
    case .native, .busy:
      localized(
        LabMessage.controllerBusy
      )
    case .denied, .unavailable:
      localized(LabMessage.cannotAccessControllerCheckPermissionsAndClose)
    case .silent:
      localized(LabMessage.noSignalStartTheTestAndPress)
    case .disconnected:
      localized(LabMessage.controllerDisconnectedReconnectItAndTryAgain)
    }
  }
}
