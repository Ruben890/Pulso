// Raw values are persisted by existing installations.
enum ShortcutTrigger: String, CaseIterable {
  case press = "Pulsar"
  case release = "Soltar"
  case hold = "Mantener"
  case doublePress = "Doble pulsación"
  case chord = "Simultáneos"
  case sequence = "En orden"
}
