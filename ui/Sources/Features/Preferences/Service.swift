import Foundation

extension Hub {
  func stop() {
    service?.terminate()
    service = nil
  }

  func start() {
    guard authorized && service == nil else { return }
    let session = DriverSession(executable: Bridge.adapter)
    do {
      try session.launch { stopped in
        if self.service === stopped {
          self.service = nil
          self.error = localized(PreferencesMessage.theHidServiceStopped)
        }
      }
      service = session
    } catch { self.error = localized(PreferencesMessage.couldNotStartService) }
  }

}
