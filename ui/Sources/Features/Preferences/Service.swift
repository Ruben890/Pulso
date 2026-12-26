import Foundation

extension Hub {
  func stop() {
    service?.terminate()
    service = nil
  }

  func start() {
    guard authorized && service == nil else { return }
    let p = Process()
    p.executableURL = Bridge.adapter
    p.terminationHandler = { process in
      Task { @MainActor in
        if self.service === process {
          self.service = nil
          self.error = localized("El servicio HID se detuvo.")
        }
      }
    }
    do {
      try p.run()
      service = p
    } catch { self.error = localized("No se pudo iniciar el servicio.") }
  }

}
