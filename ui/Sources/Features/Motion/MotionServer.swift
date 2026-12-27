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

  private var slots = MotionSlots()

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
    slots.select(device, index: index)
    resync()
  }

  func forget(_ device: String) {
    slots.forget(device)
    resync()
  }

  func sync(_ devices: [Pad], game: String, enabled: Bool) {
    let online = devices.filter { !$0.isOffline }.map { (key: $0.sharedKey, id: $0.id) }
    let groups = Dictionary(grouping: online, by: \.key)
    let identifiers = Dictionary(grouping: online, by: \.id)
    let unique = online.filter { groups[$0.key]?.count == 1 && identifiers[$0.id]?.count == 1 }
    if enabled { slots.reconcile(unique.map(\.key)) }
    let next = slots.active
    var ids = [String: String]()
    if enabled && running {
      for device in unique where next[device.key] != nil {
        ids[device.key] = device.id
      }
    }
    let changed = assignments != next
    guard changed || ids != assignedIDs || game != activeGame else { return }
    for (key, index) in assignments where next[key] != index || ids[key] != assignedIDs[key] {
      routes.removeValue(forKey: index)
      if running { pulso_reset(handle, UInt8(index)) }
    }
    if changed { assignments = next }
    indices.removeAll(keepingCapacity: true)
    for (key, id) in ids {
      if let slot = next[key] { indices[id] = UInt8(slot) }
    }
    assignedIDs = ids
    activeGame = game
    refresh()
  }

  func refresh() {
    guard running else { return }
    for (device, index) in assignments {
      let route = MotionRoute.load(device, game: activeGame)
      guard routes[index] != route else { continue }
      routes[index] = route
      pulso_configure(handle, UInt8(index), route.bridgeProfile)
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
    if let sensors = sample.sensors, sensors.hasMotion {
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
