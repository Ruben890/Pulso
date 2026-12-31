// Raw values are persisted by existing installations.
enum ShortcutAction: String, CaseIterable {
  case vibration = "Alternar vibración"
  case nextProfile = "Siguiente perfil"
  case previousProfile = "Perfil anterior"
  case toggleMotion = "Pausar o reanudar movimiento por stick"
  case gesture = "Ejecutar gesto DSU"
  case recenter = "Centrar vista de movimiento"
}
