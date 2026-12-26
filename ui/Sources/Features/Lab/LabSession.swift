import SwiftUI

@MainActor final class LabSession: ObservableObject {
  @Published var sample: LabSample?
  var motionSample: LabSample? { pending ?? sample }
  @Published var coverage = LabCoverage()
  @Published private(set) var active = false
  @Published private(set) var starting = false
  @Published private(set) var failure: String?

  var actionTitle: String {
    if starting { return localized("Conectando…") }
    if active { return localized("Detener") }
    return failure == nil ? localized("Iniciar prueba") : localized("Reintentar")
  }

  private var interruptedAt = Date.distantPast

  var canResume: Bool { active || starting || Date().timeIntervalSince(interruptedAt) < 5 }

  private func fail(_ reason: String) {
    let interrupted = active || starting
    stop()
    if interrupted { interruptedAt = Date() }
    failure = reason
    message = reason
  }

  @Published var message = ""
  let shortcuts = LabShortcuts()

  func recenter() {
    attitude.recenter()
  }

  let debug = LocalDebug()
  var curve: () -> [Int] = { TriggerCurve.standard }
  var inventory: () -> [Pad] = { [] }
  var prepare: (Pad) async -> Void = { _ in }
  private var connection: Task<Void, Never>?
  private var reader: Process?
  @Published private(set) var captureID: UUID?
  private var capture: ((Int) -> Void)?

  func beginCapture(_ id: UUID, record: @escaping (Int) -> Void) {
    shortcuts.reset()
    captureID = id
    capture = record
  }

  func endCapture() {
    guard captureID != nil else { return }
    capture = nil
    captureID = nil
    shortcuts.reset()
  }

  weak var motionServer: MotionServer?
  var backgroundOnly = false
  var allowBackground = false
  var suspended = false
  var beforeStart: (Pad) -> Void = { _ in }
  var afterStop: () -> Void = {}

  func matches(_ device: Pad) -> Bool {
    (starting || active) && current?.id == device.id && current?.connection == device.connection
      && current?.vid == device.vid && current?.pid == device.pid
      && current?.medium == device.medium
  }

  private var current: Pad?
  private var last = Date()
  private var measuring: Date?
  private var check = CenterCheck()
  private var recorded = false
  private var scheduled: Task<Void, Never>?
  private var visible = true
  private var attitude = Attitude()
  private var gyroBias = SIMD3<Double>.zero
  @Published private(set) var gyroStatus = ""
  private var calibration: GyroCalibration?

  func calibrateGyro() {
    guard active, sample?.sensors != nil else { return }
    calibration = GyroCalibration()
    gyroStatus = localized("Deja el mando quieto durante dos segundos.")
  }

  func resetGyro() {
    guard let current else { return }
    calibration = nil
    gyroBias = .zero
    attitude = Attitude()
    UserDefaults.standard.removeObject(forKey: GyroCalibration.key(current.registrationKey))
    gyroStatus = localized("Compensación eliminada")
  }

  private func corrected(_ raw: LabSensors, micros: Int, pad: Pad) -> LabSensors {
    if let result = calibration?.record(raw, micros: micros) {
      switch result {
      case .collecting: break
      case .rejected:
        calibration = nil
        gyroStatus = localized("Medición inestable. Vuelve a intentarlo.")
      case .measured(let bias):
        calibration = nil
        gyroBias = bias
        attitude = Attitude()
        UserDefaults.standard.set(
          [bias.x, bias.y, bias.z], forKey: GyroCalibration.key(pad.registrationKey))
        gyroStatus = localized("Compensación guardada en este mando")
      }
    }
    var reading = raw
    reading.gyro -= gyroBias
    return reading
  }
  private var pending: LabSample?
  private var progress = LabCoverage()

  func setVisible(_ value: Bool) {
    if !value { shortcuts.reset() }
    visible = value
    if visible { flush() }
  }

  private func flush(force: Bool = false) {
    guard let pending else { return }
    if debug.enabled, let current { debug.publish(pending, pad: current, curve: curve()) }
    guard visible || force else { return }
    if sample?.sameInput(as: pending) != true { sample = pending }
    if !coverage.sameIndicators(as: progress) { coverage = progress }
    self.pending = nil
  }

  func result(_ text: String) {
    guard !backgroundOnly, let current else { return }
    recorded = true
    message = text
    UserDefaults.standard.set(text, forKey: current.labKey)
  }

  func stop() {
    let wasReading = active || starting
    if wasReading, let current { motionServer?.disconnect(current) }
    endCapture()
    shortcuts.reset()
    interruptedAt = .distantPast
    calibration = nil
    gyroStatus = ""
    connection?.cancel()
    connection = nil
    scheduled?.cancel()
    scheduled = nil
    flush(force: true)
    if active, !recorded, let current, sample != nil {
      result(
        localized(
          "Parcial · %ld/%ld botones · %ld/8 extremos · %ld/2 gatillos · %ld/4 direcciones",
          coverage.testedButtons(current.buttonCount), current.buttonCount, coverage.travel.count,
          coverage.triggers.count, coverage.directions.count)
      )
    }
    debug.clear()
    let task = reader
    reader = nil
    if let task, task.isRunning { task.terminate() }
    if measuring != nil { message = localized("Medición cancelada") }
    starting = false
    active = false
    measuring = nil
    if wasReading { afterStop() }
  }

  func reset() {
    stop()
    current = nil
    attitude = Attitude()
    sample = nil
    failure = nil
    message = ""
    coverage = LabCoverage()
  }

  func center() {
    guard active, let sample, let current else { return }
    check = CenterCheck()
    check.record(sample)
    let start = Date()
    measuring = start
    message = localized("Midiendo el centro durante 2 s…")
    Task {
      try? await Task.sleep(for: .seconds(2))
      guard measuring == start else { return }
      measuring = nil
      switch check.verdict {
      case .moving:
        message = localized("Medición descartada por movimiento. Suelta ambos sticks y repite.")
      case .drift(let percent):
        result(localized("Última medición · desviación de %ld %% en reposo", percent))
      case .stable:
        result(
          progress.complete(current.buttonCount)
            ? localized("Recorrido y centro comprobados")
            : localized("Centro estable · prueba parcial"))
      }
    }
  }

  private func update(_ value: LabSample, pad: Pad) {
    if starting {
      starting = false
      active = true
    }
    last = Date()
    if !suspended { motionServer?.feed(value, pad: pad, bias: gyroBias) }
    if let capture {
      capture(value.buttons)
      return
    }
    if !suspended && (allowBackground || backgroundOnly || (visible && NSApp.isActive)) {
      shortcuts.read(value.buttons)
    }
    if backgroundOnly { return }
    let previous = pending ?? sample
    var measured = value
    if let raw = value.sensors {
      let reading = corrected(raw, micros: value.micros, pad: pad)
      measured.sensors = reading
      attitude.update(reading, micros: value.micros)
      measured.pitch = attitude.pitch
      measured.roll = attitude.roll
    } else {
      attitude = Attitude()
    }
    pending = measured
    let complete = progress.complete(pad.buttonCount)
    progress.record(value)
    if visible || debug.enabled {
      if previous?.buttons != value.buttons || previous?.hat != value.hat {
        flush()
      } else if scheduled == nil {
        scheduled = Task {
          do { try await Task.sleep(for: .milliseconds(16)) } catch { return }
          scheduled = nil
          flush()
        }
      }
    }
    if measuring != nil {
      check.record(value)
    } else if !complete && progress.complete(pad.buttonCount) {
      result(localized("Recorrido completo · comprueba el centro"))
    }
  }

  func start(_ pad: Pad) {
    stop()
    beforeStart(pad)
    recorded = false
    progress = LabCoverage()
    current = pad
    gyroBias = GyroCalibration.load(pad.registrationKey)
    coverage = LabCoverage()
    attitude = Attitude()
    sample = nil
    failure = nil
    message = ""
    let native = pad.nativeHID == 1
    guard native || pad.approved == 1 || pad.published == 1 else {
      fail(localized("Sin acceso · perfil USB no habilitado"))
      return
    }
    starting = true
    connection = Task {
      await prepare(pad)
      guard !Task.isCancelled else { return }
      if pad.needsGameController {
        await readGameController(pad)
      } else {
        connect(pad, native: native)
      }
    }
  }

  private func readGameController(_ pad: Pad) async {
    NativeGamepadReader.monitor(true)
    defer { NativeGamepadReader.monitor(false) }
    var count = 0
    var previous = DispatchTime.now().uptimeNanoseconds
    var attempts = 0
    while !Task.isCancelled {
      guard let controller = NativeGamepadReader.match(pad, devices: inventory()) else {
        if attempts >= 20 {
          fail(localized("No se pudo identificar un mando único en macOS."))
          return
        }
        attempts += 1
        try? await Task.sleep(for: .milliseconds(100))
        continue
      }
      attempts = 0
      let now = DispatchTime.now().uptimeNanoseconds
      count += 1
      if let value = NativeGamepadReader.read(
        controller, count: count, micros: Int((now - previous) / 1000))
      {
        update(value, pad: pad)
      }
      previous = now
      try? await Task.sleep(for: .milliseconds(16))
    }
  }

  private func connect(_ pad: Pad, native: Bool) {
    let process = Process()
    let pipe = Pipe()
    process.executableURL = Bridge.bin.appendingPathComponent("controllerctl")
    process.arguments = pad.arguments(for: .lab)
    process.standardOutput = pipe
    process.standardError = pipe
    do { try process.run() } catch {
      fail(localized("No se pudo iniciar el lector"))
      return
    }
    reader = process
    starting = true
    last = Date()
    Task {
      while reader === process {
        try? await Task.sleep(for: .seconds(1))
        guard reader === process else { return }
        if Date().timeIntervalSince(last) > 1 && progress.rate != 0 {
          progress.resetTiming()
          if visible { coverage = progress }
        }
        if captureID == nil && !backgroundOnly && sample == nil && pending == nil
          && Date().timeIntervalSince(last) > 6
        {
          fail(localized("Sin reportes · mueve el mando y repite"))
        }
      }
    }
    Task {
      do {
        for try await line in pipe.fileHandleForReading.bytes.lines {
          guard reader === process else { return }
          if let error = LabReaderError(rawValue: line) {
            fail(error.explanation)
            return
          }
          if native && line.hasPrefix("report=") {
            result(localized("Señal HID recibida · sin desglose de ejes"))
            stop()
            return
          }
          guard let value = LabSample(line) else { throw CocoaError(.fileReadCorruptFile) }
          update(value, pad: pad)
        }
      } catch {}
      if reader === process {
        fail(
          localized("Lectura interrumpida · revisa la conexión o cierra la app que usa el mando"))
      }
    }
  }
}
