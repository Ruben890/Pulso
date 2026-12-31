import CoreBluetooth
import Foundation

// Only borrow connections already established by macOS. Retain only the active battery subscription.
@MainActor
final class BatteryService: NSObject, @preconcurrency CBCentralManagerDelegate,
  @preconcurrency CBPeripheralDelegate
{
  var onLevel: ((Int) -> Void)?
  private let service = CBUUID(string: BluetoothIdentifier.battery)
  private let level = CBUUID(string: BluetoothIdentifier.level)
  private let identity = CBUUID(string: BluetoothIdentifier.device)
  private let serial = CBUUID(string: BluetoothIdentifier.serial)
  private var central: CBCentralManager?
  private var candidates = [CBPeripheral]()
  private var current: CBPeripheral?
  private var subscription: CBCharacteristic?
  private var target: Pad?
  private var unique = false
  private var timeout: Task<Void, Never>?

  func read(_ pad: Pad, unique: Bool) {
    guard CBManager.authorization == .allowedAlways, !pad.product.isEmpty else {
      stop()
      return
    }
    if let current, current.state == .connected, let subscription, subscription.isNotifying,
      target?.id == pad.id, target?.connection == pad.connection
    {
      current.readValue(for: subscription)
      armTimeout()
      return
    }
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
  }

  private func releasePeripheral() {
    timeout?.cancel()
    timeout = nil
    if let current {
      current.delegate = nil
      central?.cancelPeripheralConnection(current)
    }
    subscription = nil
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
    armTimeout()
  }

  private func armTimeout() {
    timeout?.cancel()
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
    if expected == level, !characteristic.properties.intersection([.notify, .indicate]).isEmpty {
      subscription = characteristic
      peripheral.setNotifyValue(true, for: characteristic)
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
      guard let value = BatteryReading.level(data) else {
        releasePeripheral()
        return
      }
      timeout?.cancel()
      timeout = nil
      onLevel?(value)
      if subscription == nil { releasePeripheral() }
    }
  }
}
