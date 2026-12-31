protocol ControllerLinks {
  func remember(_ peer: String, for registration: String)
  func peer(for registration: String) -> String?
  func linkedKey(for pad: Pad) -> String?
}
