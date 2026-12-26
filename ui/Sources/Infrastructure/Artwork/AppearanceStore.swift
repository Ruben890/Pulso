import Foundation

enum Angle: String, CaseIterable {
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

struct AppearanceStore {
  let pad: Pad
  let angle: Angle
  var prefix: String { "art.\(pad.vid).\(pad.pid)." }
  var factory: ControllerTheme? {
    switch pad.profile?.appearance?.theme {
    case .camoBlue: return .blueCamo
    case nil: return nil
    }
  }
  var data: Data {
    guard let factory else { return Data() }
    return (try? JSONEncoder().encode(factory)) ?? Data()
  }
  var shell: Int { factory.flatMap { ControllerTheme.rgb($0.shell) } ?? Finish.blue }
  var grip: Int { factory.flatMap { ControllerTheme.rgb($0.grip) } ?? Finish.orange }
}
