import Combine
import CoreBluetooth
import Foundation

// Only borrow connections already established by macOS. Release our own reference after reading.
@MainActor
final class BatteryService: NSObject, ObservableObject, @preconcurrency CBCentralManagerDelegate,
  @preconcurrency CBPeripheralDelegate
{
  @Published private(set) var percent: Int?
  private let service = CBUUID(string: "180F")
  private let level = CBUUID(string: "2A19")
  private let identity = CBUUID(string: "180A")
  private let serial = CBUUID(string: "2A25")
  private var central: CBCentralManager?
  private var candidates = [CBPeripheral]()
  private var current: CBPeripheral?
  private var target: Pad?
  private var unique = false
  private var timeout: Task<Void, Never>?

  func read(_ pad: Pad, unique: Bool) {
    guard CBManager.authorization == .allowedAlways, !pad.product.isEmpty else { return }
    stop()
    target = pad
    self.unique = unique
    central = CBCentralManager(
      delegate: self, queue: .main, options: [CBCentralManagerOptionShowPowerAlertKey: false])
  }

  func stop() {
    releasePeripheral()
    central?.delegate = nil
    central = nil
    candidates = []
    target = nil
    percent = nil
  }

  private func releasePeripheral() {
    timeout?.cancel()
    timeout = nil
    if let current {
      current.delegate = nil
      central?.cancelPeripheralConnection(current)
    }
    current = nil
  }

  func centralManagerDidUpdateState(_ central: CBCentralManager) {
    guard central === self.central else { return }
    guard central.state == .poweredOn, let target else {
      stop()
      return
    }
    candidates = central.retrieveConnectedPeripherals(withServices: [service]).filter {
      $0.name == target.product
    }
    unique = unique && candidates.count == 1
    if !unique && (target.serial ?? "").isEmpty { return }
    next()
  }

  private func next() {
    releasePeripheral()
    guard let peripheral = candidates.popLast() else { return }
    current = peripheral
    peripheral.delegate = self
    central?.connect(peripheral)
    timeout = Task { [weak self] in
      try? await Task.sleep(for: .seconds(5))
      if !Task.isCancelled { self?.next() }
    }
  }

  func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
    guard peripheral === current else { return }
    peripheral.discoverServices(unique ? [service] : [identity, service])
  }

  func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
    guard peripheral === current else { return }
    find(unique ? service : identity, on: peripheral)
  }

  private func find(_ uuid: CBUUID, on peripheral: CBPeripheral) {
    guard let item = peripheral.services?.first(where: { $0.uuid == uuid }) else {
      next()
      return
    }
    peripheral.discoverCharacteristics([uuid == identity ? serial : level], for: item)
  }

  func peripheral(
    _ peripheral: CBPeripheral, didDiscoverCharacteristicsFor item: CBService, error: Error?
  ) {
    guard peripheral === current else { return }
    let expected = item.uuid == identity ? serial : level
    guard
      let characteristic = item.characteristics?.first(where: {
        $0.uuid == expected && $0.properties.contains(.read)
      })
    else {
      next()
      return
    }
    peripheral.readValue(for: characteristic)
  }

  func peripheral(
    _ peripheral: CBPeripheral, didUpdateValueFor item: CBCharacteristic, error: Error?
  ) {
    guard peripheral === current else { return }
    guard error == nil, let data = item.value else {
      next()
      return
    }
    if item.uuid == serial {
      guard !data.isEmpty, String(data: data, encoding: .utf8) == target?.serial else {
        next()
        return
      }
      find(service, on: peripheral)
    } else if item.uuid == level {
      percent = BatteryReading.level(data)
      releasePeripheral()
    }
  }
}
