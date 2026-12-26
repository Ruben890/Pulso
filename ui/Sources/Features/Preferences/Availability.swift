import Foundation

enum AuthorizationState: String {
  case checking = "Comprobando firma…"
  case allowed = "Firma autorizada"
  case missing = "Firma local sin permiso HID"
  case failure = "No se pudo verificar el servicio"
}

extension Hub {
  var authorized: Bool { authorization == .allowed }
  var status: String {
    guard active, !pad.isOffline else { return localized("Sin conexión") }
    return pad.isBluetooth ? localized("Bluetooth conectado") : localized("USB conectado")
  }

  var profileStatus: String {
    if invalid { return localized("Error al leer el perfil") }
    if !active { return localized("Sin dispositivo") }
    if pad.hasDraft { return localized("Borrador · Pendiente de configurar") }
    if let name = profiles.activeName { return localized("Perfil · ") + name }
    return localized("Sin perfil activo")
  }

  var output: String {
    guard active else { return localized("Sin dispositivo") }
    if pad.isOffline { return localized("Enlazado con este Mac · Sin conexión") }
    if pad.nativeHID == 1 { return localized("Disponible mediante HID nativo") }
    if pad.published == 1 { return localized("Disponible mediante Pulso") }
    if pad.approved != 1 { return localized("Protocolo sin validar") }
    switch authorization {
    case .checking, .failure:
      return localized(authorization.rawValue)
    case .missing:
      return localized("Se requiere permiso para publicar el mando")
    case .allowed:
      break
    }
    if service == nil { return localized("Servicio detenido") }
    return localized("Esperando al dispositivo HID")
  }

  func verify() async {
    guard !checkingSignature else { return }
    checkingSignature = true
    defer {
      checkingSignature = false
      signatureCheckedAt = Date()
    }
    do {
      _ = try await Bridge.run(["--check"], tool: Bridge.adapter)
      authorization = .allowed
    } catch Bridge.Failure.missingPermission { authorization = .missing } catch {
      authorization = .failure
    }
  }
}
