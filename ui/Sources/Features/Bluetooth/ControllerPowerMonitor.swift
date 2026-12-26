import GameController

@MainActor
final class ControllerPowerMonitor {
  private var inventory = [Pad]()
  private var task: Task<Void, Never>?
  private var readers = [String: BatteryService]()
  private var power = AccessoryPower()
  private var charging = Set<String>()
  private var readings = ControllerPowerReadings()

  func update(_ devices: [Pad], publish: @escaping ([String: Int], Set<String>) -> Void) {
    let active = devices.filter { !$0.isOffline }.sorted { $0.id < $1.id }
    guard
      !inventory.elementsEqual(
        active,
        by: {
          $0.id == $1.id && $0.connection == $1.connection && $0.medium == $1.medium
            && $0.product == $1.product && $0.serial == $1.serial
            && $0.transportSerial == $1.transportSerial && $0.vid == $1.vid && $0.pid == $1.pid
        })
    else { return }
    inventory = active
    task?.cancel()
    for reader in readers.values { reader.stop() }
    readers.removeAll()
    readings = ControllerPowerReadings()
    charging = []
    publish([:], [])
    let pads = active.filter(\.isBluetooth)
    guard !active.isEmpty else {
      power = AccessoryPower()
      return
    }
    for pad in pads {
      let reader = BatteryService()
      reader.onLevel = { [weak self] value in
        guard let self else { return }
        self.readings.record(value, for: pad.id)
        publish(self.readings.levels, self.charging)
      }
      readers[pad.id] = reader
    }
    task = Task { [weak self] in
      while !Task.isCancelled {
        let output = pads.isEmpty ? nil : await AccessoryPower.read()
        guard !Task.isCancelled, self != nil else { return }
        self?.refresh(output, pads: pads, publish: publish)
        try? await Task.sleep(for: .seconds(10))
      }
    }
  }

  private func refresh(
    _ output: String?, pads: [Pad], publish: ([String: Int], Set<String>) -> Void
  ) {
    var system = power.levels(output ?? "", devices: pads)
    charging = []
    for pad in inventory {
      guard let battery = NativeGamepadReader.match(pad, devices: inventory)?.battery,
        battery.batteryState != .unknown
      else { continue }
      if battery.batteryState == .charging { charging.insert(pad.id) }
      if battery.batteryState == .full {
        system[pad.id] = 100
      } else if system[pad.id] == nil {
        system[pad.id] = BatteryReading.percent(battery.batteryLevel)
      }
    }
    readings.refresh(system)
    publish(readings.levels, charging)
    for pad in pads {
      readers[pad.id]?.read(pad, unique: pads.filter { $0.product == pad.product }.count == 1)
    }
  }
}
