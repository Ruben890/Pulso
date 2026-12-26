import Combine
import Foundation

@MainActor final class MotionServer: ObservableObject {
  @Published private(set) var running = false
  @Published private(set) var failed = false
  @Published private(set) var assignments = [String: Int]()
  @Published var port = UserDefaults.standard.object(forKey: "dsu.port") as? Int ?? 26760
  @Published var rate = UserDefaults.standard.object(forKey: "dsu.rate") as? Int ?? 100
  private var handle: OpaquePointer?
  private var routes = [Int: MotionRoute]()
  private var indices = [String: UInt8]()
  private var activeGame = ""
  private var assignedIDs = [String: String]()
  var resync: () -> Void = {}

  init() {
    for index in 0..<4 {
      if let key = UserDefaults.standard.string(forKey: "dsu.slot.\(index)"), !key.isEmpty,
        assignments[key] == nil
      {
        assignments[key] = index
      }
    }
  }

  func start() {
    guard !running else { return }
    guard (1024...65535).contains(port), (30...200).contains(rate),
      let socket = pulso_start(UInt16(port), UInt16(rate))
    else {
      failed = true
      return
    }
    UserDefaults.standard.set(port, forKey: "dsu.port")
    UserDefaults.standard.set(rate, forKey: "dsu.rate")
    handle = socket
    failed = false
    running = true
    refresh()
    resync()
  }

  func stop() {
    pulso_end(handle)
    handle = nil
    running = false
    assignedIDs.removeAll()
    routes.removeAll()
    indices.removeAll()
    resync()
  }

  func assign(_ device: String, index: Int) {
    guard (-1...3).contains(index),
      !assignments.contains(where: { $0.value == index && $0.key != device })
    else { return }
    if let old = assignments.removeValue(forKey: device) {
      routes.removeValue(forKey: old)
      pulso_reset(handle, UInt8(old))
      UserDefaults.standard.removeObject(forKey: "dsu.slot.\(old)")
    }
    if index >= 0 {
      assignments[device] = index
      UserDefaults.standard.set(device, forKey: "dsu.slot.\(index)")
    }
    refresh()
    resync()
  }

  func sync(_ devices: [Pad], game: String, enabled: Bool) {
    guard running else { return }
    var ids = [String: String]()
    for (key, index) in assignments {
      let matching = devices.filter { $0.sharedKey == key && !$0.isOffline }
      if enabled, matching.count == 1 { ids[key] = matching[0].id }
      if ids[key] != assignedIDs[key] {
        routes.removeValue(forKey: index)
        pulso_reset(handle, UInt8(index))
      }
    }
    indices.removeAll(keepingCapacity: true)
    for (key, id) in ids {
      if let slot = assignments[key], ids.values.filter({ $0 == id }).count == 1 {
        indices[id] = UInt8(slot)
      }
    }
    if ids != assignedIDs || activeGame != game {
      assignedIDs = ids
      activeGame = game
      refresh()
    }
  }

  func refresh() {
    guard running else { return }
    for (device, index) in assignments {
      let route = MotionRoute.load(device, game: activeGame)
      guard routes[index] != route else { continue }
      routes[index] = route
      var profile = PulsoProfile()
      profile.gate = route.gate
      profile.modifier = route.modifier
      profile.trigger = route.trigger
      profile.cooldown = route.cooldown
      profile.triggerStick = route.triggerStick ? 1 : 0
      profile.triggerLeft = route.triggerLeft ? 1 : 0
      profile.triggerRight = route.triggerRight ? 1 : 0
      profile.source = route.source.rawValue
      profile.plane = route.plane.rawValue
      profile.right = route.right ? 1 : 0
      profile.quadratic = route.quadratic ? 1 : 0
      profile.gesture = route.gesture.rawValue
      profile.pitch = route.gain[0]
      profile.yaw = route.gain[1]
      profile.roll = route.gain[2]
      profile.deadzone = route.deadzone
      profile.smoothing = route.smoothing
      profile.duration = route.duration
      profile.intensity = route.intensity
      profile.cycles = route.cycles
      pulso_configure(handle, UInt8(index), profile)
    }
  }

  func slot(_ pad: Pad) -> UInt8? {
    running ? indices[pad.id] : nil
  }

  func feed(_ sample: LabSample, pad: Pad, bias: SIMD3<Double>) {
    guard let index = slot(pad) else { return }
    var input = PulsoInput()
    input.bluetooth = pad.isBluetooth ? 1 : 0
    input.buttons = UInt64(bitPattern: Int64(sample.buttons))
    input.lx = Int16(clamping: sample.axes[0])
    input.ly = Int16(clamping: sample.axes[1])
    input.rx = Int16(clamping: sample.axes[2])
    input.ry = Int16(clamping: sample.axes[3])
    input.hat = UInt8(clamping: sample.hat)
    input.lt = UInt8(clamping: sample.triggers[0] * 255 / 1023)
    input.rt = UInt8(clamping: sample.triggers[1] * 255 / 1023)
    if let sensors = sample.sensors, sensors.acceleration != .zero || sensors.gyro != .zero {
      let gyro = sensors.gyro - bias
      input.physical = 1
      input.gx = gyro.x
      input.gy = gyro.y
      input.gz = gyro.z
      input.ax = sensors.acceleration.x
      input.ay = sensors.acceleration.y
      input.az = sensors.acceleration.z
    }
    pulso_input(handle, index, input)
  }

  func disconnect(_ pad: Pad) {
    if let index = slot(pad) {
      routes.removeValue(forKey: Int(index))
      pulso_reset(handle, index)
      refresh()
    }
  }

  var clients: Int { Int(pulso_clients(handle)) }

  func monitor(_ pad: Pad) -> PulsoInput? {
    guard let index = slot(pad) else { return nil }
    let sample = pulso_monitor(handle, index)
    return sample.physical == 1 ? sample : nil
  }

  func gesture(_ pad: Pad) {
    if let index = slot(pad) { pulso_gesture(handle, index) }
  }

  func center(_ pad: Pad) {
    if let index = slot(pad) { pulso_center(handle, index) }
  }
}
