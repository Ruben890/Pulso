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
    case .layout: localized("Pulso no reconoce el formato HID de este mando.")
    case .native, .busy:
      localized(
        "Mando ocupado. Guarda tu partida, cierra la aplicación que usa el mando y vuelve a intentar la prueba."
      )
    case .denied, .unavailable:
      localized(
        "Sin acceso al mando. Comprueba los permisos y cierra las apps que lo estén usando.")
    case .silent:
      localized("Sin señal. Inicia la prueba y pulsa un botón del mando.")
    case .disconnected:
      localized("Mando desconectado. Vuelve a conectarlo para repetir la prueba.")
    }
  }
}
