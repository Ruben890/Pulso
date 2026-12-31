import CoreHaptics
import Darwin
import GameController

@MainActor final class NativeVibration {
  private let controller: GCController
  private let registry: UInt64
  private var engines = [CHHapticEngine]()
  private var players = [CHHapticPatternPlayer]()
  private var lock: Int32 = -1

  init?(pad: Pad, inventory: [Pad], token: String) {
    let controllers = GCController.controllers()
    guard let id = UInt64(token), id > 0, String(id) == token,
      inventory.count == 1, inventory.first?.id == pad.id,
      pad.nativeHID == 1, pad.published != 1, !pad.isOffline,
      controllers.count == 1, let device = controllers.first,
      device.vendorName == pad.product, !pad.product.isEmpty,
      let locations = device.haptics?.supportedLocalities,
      locations.contains(.leftHandle), locations.contains(.rightHandle)
    else { return nil }
    controller = device
    registry = id
  }

  func stop() {
    for player in players { try? player.stop(atTime: CHHapticTimeImmediate) }
    for engine in engines { engine.stop(completionHandler: nil) }
    players.removeAll()
    engines.removeAll()
    if lock >= 0 {
      close(lock)
      lock = -1
    }
  }

  func play(_ pattern: VibrationPattern, settings: Settings) async throws {
    guard lock < 0, pattern.valid, settings.motorPower > 0,
      GCController.controllers().count == 1, GCController.controllers().first === controller,
      let haptics = controller.haptics
    else { throw CancellationError() }
    defer { stop() }
    lock = open(
      SystemTool.hapticLock(user: getuid(), registry: registry),
      O_CREAT | O_NOFOLLOW | O_CLOEXEC | O_RDWR | O_NONBLOCK, 0o600)
    var info = stat()
    guard lock >= 0, fstat(lock, &info) == 0, info.st_uid == getuid(), info.st_nlink == 1,
      info.st_mode & S_IFMT == S_IFREG, flock(lock, LOCK_EX | LOCK_NB) == 0
    else { throw CocoaError(.fileWriteNoPermission) }
    let levels = pattern.levels(settings, capabilities: 1)
    for (i, locality) in [GCHapticsLocality.leftHandle, .rightHandle].enumerated()
    where levels[i] > 0 {
      guard let engine = haptics.createEngine(withLocality: locality) else {
        throw CocoaError(.featureUnsupported)
      }
      engines.append(engine)
      engine.playsHapticsOnly = true
      try await engine.start()
      try Task.checkCancellation()
      let events = (0..<pattern.repeats).map { n in
        CHHapticEvent(
          eventType: .hapticContinuous,
          parameters: [
            CHHapticEventParameter(
              parameterID: .hapticIntensity, value: Float(min(levels[i], 100)) / 100)
          ], relativeTime: Double(n * (pattern.duration + 100)) / 1000,
          duration: Double(pattern.duration) / 1000)
      }
      let sequence = try CHHapticPattern(events: events, parameters: [])
      players.append(try engine.makePlayer(with: sequence))
    }
    try Task.checkCancellation()
    for player in players { try player.start(atTime: CHHapticTimeImmediate) }
    try await Task.sleep(for: .milliseconds(pattern.elapsed))
  }
}
