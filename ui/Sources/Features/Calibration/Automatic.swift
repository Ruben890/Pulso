import Foundation

extension Hub {
  func calibrate() async {
    guard canEdit && service == nil else { return }
    let current = pad
    saving = true
    defer { saving = false }
    error = ""
    do {
      let data = try await Bridge.run(["center", "--device", current.id])
      guard pad == current, try await Bridge.scan().contains(current) else {
        throw CocoaError(.fileNoSuchFile)
      }
      var copy = settings
      try copy.center(data)
      if (current.leftYToRightXPermille ?? 0) != 0, let minimum = current.profile?.zones.last {
        copy.percent[1] = max(minimum, copy.percent[1])
      }
      try copy.write(current)
      profiles = ProfileDocument(settings: copy, book: profiles).book
      settings = copy
    } catch {
      self.error =
        localized(
          "No se pudo medir el centro. Libera el USB y deja ambos sticks en reposo. Se conservó el ajuste anterior."
        )
    }
  }

}
