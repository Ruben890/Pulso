extension CenterCheck {
  enum Verdict: Equatable {
    case moving, stable
    case drift(Int)
  }
}
