enum Angle: String, CaseIterable, Codable {
  case front = "Frente"
  case top = "Superior"
  case back = "Atrás"
  case side = "Lateral"

  var suffix: String {
    switch self {
    case .front: ""
    case .top: "Top"
    case .back: "Back"
    case .side: "Side"
    }
  }
}
