import Foundation

enum LogicalController: String, Codable, CaseIterable {
  case generic = "Genérico"
  case left = "Joy-Con L"
  case right = "Joy-Con R"
  case paired = "Joy-Con L + R"
  case pro = "Switch Pro"
}

enum MotionMode: UInt8, Codable, CaseIterable { case stick, physical, hybrid, automatic }
enum RotationPlane: UInt8, Codable, CaseIterable { case pitchYaw, pitchRoll, yawRoll }
enum MotionGesture: UInt8, Codable, CaseIterable {
  case none, shake, forward, back, left, right, turn, pitch, roll, up, down, circle, oscillate,
    throwing, alternate, center
}
enum MotionPreset: String, CaseIterable {
  case aim = "Apuntado"
  case joy = "Joy-Con"
  case shake = "Sacudidas"
  case party = "Fiesta"
  case sports = "Deportes"
  case tilt = "Inclinación"
  case spin = "Rotación"
  case stick = "Joystick"

  var settings: MotionRoute {
    var route = MotionRoute()
    switch self {
    case .aim:
      route.gain = [70, 70, 90]
      route.quadratic = true
    case .joy:
      route.representation = .right
      route.source = .hybrid
      route.gesture = .turn
    case .shake:
      route.gesture = .shake
      route.cycles = 4
    case .party: route.gesture = .alternate
    case .sports:
      route.gesture = .throwing
      route.intensity = 1.5
    case .tilt:
      route.plane = .pitchRoll
      route.gain = [90, 90, 90]
      route.gesture = .left
    case .spin:
      route.plane = .yawRoll
      route.gesture = .turn
    case .stick: route.source = .stick
    }
    return route
  }
}

struct MotionRoute: Codable, Equatable {
  var representation = LogicalController.generic
  var triggerStick = false
  var cooldown = 0.1
  var triggerLeft = false
  var triggerRight = false
  var source = MotionMode.automatic
  var plane = RotationPlane.pitchYaw
  var right = true
  var absoluteTilt: Bool?
  var horizontalAxis: TiltAxis?
  var verticalAxis: TiltAxis?
  var invertTiltX: Bool?
  var invertTiltY: Bool?
  var edgeBoost: Bool?
  var sideways: Bool?
  var verticalStart: Bool?
  var tiltLimit: Int?
  var quadratic = false
  var gain = [180.0, 180, 180]
  var deadzone = 0.12
  var smoothing = 0.03
  var gate: UInt64 = 0
  var modifier: UInt64 = 0
  var trigger: UInt64 = 0
  var gesture = MotionGesture.shake
  var intensity = 1.0
  var duration = 0.45
  var cycles = 3.0

  static func key(_ device: String, _ game: String) -> String {
    "motion.dsu.v1." + Data(device.utf8).base64EncodedString() + "."
      + Data(game.utf8).base64EncodedString()
  }

  static func remove(_ device: String, defaults: UserDefaults = .standard) {
    let prefix = key(device, "")
    for stored in defaults.dictionaryRepresentation().keys where stored.hasPrefix(prefix) {
      defaults.removeObject(forKey: stored)
    }
  }

  static func load(_ device: String, game: String, defaults: UserDefaults = .standard) -> Self {
    guard
      let data = defaults.data(forKey: key(device, game)) ?? defaults.data(forKey: key(device, "")),
      data.count <= 4096, let route = try? JSONDecoder().decode(Self.self, from: data),
      route.valid
    else { return Self() }
    return route
  }

  var valid: Bool {
    (5...90).contains(tiltLimit ?? 45) && (0...3).contains(cooldown) && gain.count == 3
      && gain.allSatisfy { (-720...720).contains($0) }
      && (0...0.8).contains(deadzone) && (0...0.5).contains(smoothing)
      && (0.1...4).contains(duration)
      && (0...3).contains(intensity) && (1...12).contains(cycles)
  }

  func save(_ device: String, game: String, defaults: UserDefaults = .standard) {
    if let data = try? JSONEncoder().encode(self) {
      defaults.set(data, forKey: Self.key(device, game))
    }
  }
}
