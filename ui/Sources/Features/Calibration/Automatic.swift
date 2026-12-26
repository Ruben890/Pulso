import Foundation

extension Hub {
  func calibrate() async -> String {
    guard canEdit && service == nil else {
      return localized("No se pudo acceder al mando. Comprueba la conexión USB.")
    }
    let current = pad
    saving = true
    defer { saving = false }
    error = ""
    let data: Data
    do {
      data = try await Bridge.run(["center", "--device", current.id])
      guard try await Bridge.scan().contains(current), pad == current else {
        return localized("El mando cambió o se desconectó. Vuelve a seleccionarlo.")
      }
    } catch {
      return localized("No se pudo acceder al mando. Comprueba la conexión USB.")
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
      return localized(
        "Llegaron muy pocas lecturas. Mueve y suelta los sticks antes de repetir la prueba.")
    } catch CenterFailure.unstable {
      return localized(
        "La lectura varía demasiado o está lejos del centro. Repite con los sticks en reposo.")
    } catch {
      return localized("No se pudo guardar la calibración.")
    }
  }
}
