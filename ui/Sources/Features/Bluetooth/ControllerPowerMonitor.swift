import GameController

@MainActor
final class ControllerPowerMonitor {
  private var inventory = [Pad]()
  private var task: Task<Void, Never>?
  private var readers = [String: BatteryService]()
  private var power = AccessoryPower()
  private var readings = ControllerPowerReadings()

  func update(_ devices: [Pad], publish: @escaping ([String: Int]) -> Void) {
    let active = devices.filter { !$0.isOffline }.sorted { $0.id < $1.id }
    guard
      !inventory.elementsEqual(
        active,
        by: {
          $0.id == $1.id && $0.connection == $1.connection && $0.medium == $1.medium
            && $0.product == $1.product && $0.serial == $1.serial
        })
    else { return }
    inventory = active
    task?.cancel()
    for reader in readers.values { reader.stop() }
    readers.removeAll()
    readings = ControllerPowerReadings()
    publish([:])
    let pads = active.filter(\.isBluetooth)
    guard !pads.isEmpty else {
      power = AccessoryPower()
      return
    }
    for pad in pads {
      let reader = BatteryService()
      reader.onLevel = { [weak self] value in
        guard let self else { return }
        self.readings.record(value, for: pad.id)
        publish(self.readings.levels)
      }
      readers[pad.id] = reader
    }
    task = Task { [weak self] in
      while !Task.isCancelled {
        let output = await AccessoryPower.read()
        guard !Task.isCancelled, self != nil else { return }
        self?.refresh(output, pads: pads, publish: publish)
        try? await Task.sleep(for: .seconds(10))
      }
    }
  }

  private func refresh(_ output: String?, pads: [Pad], publish: ([String: Int]) -> Void) {
    var system = power.levels(output ?? "", devices: pads)
    let controllers = GCController.controllers()
    if inventory.count == 1, controllers.count == 1, let controller = controllers.first,
      controller.vendorName == pads.first?.product, let battery = controller.battery,
      battery.batteryState != .unknown, let value = BatteryReading.percent(battery.batteryLevel),
      let pad = pads.first, system[pad.id] == nil
    {
      system[pad.id] = value
    }
    readings.refresh(system)
    publish(readings.levels)
    for pad in pads {
      readers[pad.id]?.read(pad, unique: pads.filter { $0.product == pad.product }.count == 1)
    }
  }
}
