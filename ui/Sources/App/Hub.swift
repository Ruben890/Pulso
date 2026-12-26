import SwiftUI

@MainActor final class Hub: ObservableObject {
  let loginItem = LoginItem()
  let apps = AppLauncher()
  private let sharedReader = SharedReader()
  @Published var temporary = UserDefaults.standard.object(forKey: "usbTemporary") as? Bool ?? true {
    didSet { UserDefaults.standard.set(temporary, forKey: "usbTemporary") }
  }
  var virtualActive: Bool { service != nil || pads.contains { $0.published == 1 } }
  var temporaryActive: Bool { temporary && !virtualActive }

  private let laboratory = LabWindow()
  var lab: LabSession { laboratory.session }

  func showLab() {
    guard active else { return }
    laboratory.show(self)
  }

  @Published var detected = [Pad]()
  @Published private(set) var batteryLevels = [String: Int]()
  private var power = AccessoryPower()

  func monitorPower() async {
    guard detected.contains(where: \.isBluetooth) else {
      power = AccessoryPower()
      batteryLevels = [:]
      return
    }
    while !Task.isCancelled {
      let output = await AccessoryPower.read()
      guard !Task.isCancelled else { return }
      if let output {
        let levels = power.levels(output, devices: detected)
        if levels != batteryLevels { batteryLevels = levels }
      } else {
        batteryLevels = [:]
      }
      try? await Task.sleep(for: .seconds(30))
    }
  }

  @Published var membership = ControllerMembership.load()
  @Published private(set) var remembered = [Pad]()
  @Published var addingController = false
  var pads: [Pad] { detected.filter(membership.contains) }
  var available: [Pad] { detected.filter { !membership.contains($0) } }

  func register(_ device: Pad, name: String) {
    guard let current = available.first(where: { $0 == device }) else { return }
    guard link(current, name: name, action: .registration) else { return }
    membership.set(current, included: true)
    select(current.id)
    addingController = false
  }

  func rename(_ current: Pad, name: String) {
    guard current == pad, active, !invalid, !saving, link(current, name: name, action: .rename)
    else { return }
    select(current.id)
  }

  private func link(_ current: Pad, name: String, action: ControllerLinkAction) -> Bool {
    let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
    let title = trimmed.isEmpty ? current.detectedTitle : trimmed
    do {
      let document = try ProfileDocument.read(current).linked(to: title, action: action)
      try document.settings.write(current, profiles: document.book)
    } catch ProfileBook.LinkError.duplicate {
      error = localized("Ese nombre ya está en uso.")
      return false
    } catch {
      self.error = localized("No se pudo guardar el perfil.")
      return false
    }
    objectWillChange.send()
    if title == current.detectedTitle {
      UserDefaults.standard.removeObject(forKey: current.aliasKey)
    } else {
      UserDefaults.standard.set(title, forKey: current.aliasKey)
    }
    return true
  }

  func activateProfile(_ name: String) {
    guard let value = profiles.entries[name], profiles.activeName != name else { return }
    var book = profiles
    book.activeName = name
    save(value, profiles: book)
  }

  func forget(_ device: Pad) {
    let wasSelected = pad.id == device.id
    membership.set(device, included: false)
    if wasSelected { select(pad.id) }
  }
  @Published var selected = ""
  @Published var settings = Settings()
  @Published var profiles = ProfileBook()
  @Published var error = ""
  @Published var saving = false {
    didSet {
      if !saving && rescan {
        rescan = false
        Task { await refresh() }
      }
    }
  }
  @Published var invalid = false
  @Published var authorization = AuthorizationState.checking
  @Published var checkingSignature = false
  @Published var signatureCheckedAt: Date?
  @Published var service: Process?
  @Published var enabled = UserDefaults.standard.object(forKey: "scan") as? Bool ?? true {
    didSet {
      UserDefaults.standard.set(enabled, forKey: "scan")
      listen()
      if enabled {
        if authorized && service == nil
          && UserDefaults.standard.bool(forKey: "hid")
        {
          start()
        }
        Task { await refresh() }
      } else {
        stop()
      }
    }
  }
  private var scanning = false

  private var rescan = false
  private var events: USBEvents?
  private let alerts = ConnectionAlerts()
  @Published var profileRequest: String?
  @Published var connectionNotice = ""
  private var noticeTask: Task<Void, Never>?

  private func listen() {
    events = nil
    if enabled {
      events = USBEvents { [weak self] in Task { @MainActor in await self?.refresh() } }
    }
  }

  private func arrived(_ device: Pad) {
    device.migrateArtwork()
    do {
      if device.isBluetooth {
        let doc = try ProfileDocument.read(device)
        if doc.book.primaryName == nil {
          let linked = try doc.linked(to: device.title, action: .migration)
          try linked.settings.write(device, profiles: linked.book)
        }
      } else {
        try device.prepareDraft()
      }
    } catch {
      self.error = localized("No se pudo crear el borrador del mando.")
    }
    let draft = device.hasDraft
    connectionNotice = device.title + localized(" conectado")
    noticeTask?.cancel()
    noticeTask = Task {
      try? await Task.sleep(for: .seconds(4))
      if !Task.isCancelled { connectionNotice = "" }
    }
    Task { await alerts.connected(device, draft: draft) }
  }

  var pad: Pad { pads.first { $0.id == selected } ?? pads.first ?? Pad.empty }
  var active: Bool { !pads.isEmpty }
  var canEdit: Bool { active && pad.editable && !invalid && !saving }
  var calibrated: Bool { settings.measured || (pad.leftYToRightXPermille ?? 0) != 0 }
  init() {
    loginItem.configureOnce()
    listen()
    alerts.select = { [weak self] id in
      guard let self, !self.saving, self.detected.contains(where: { $0.id == id }) else { return }
      if self.available.contains(where: { $0.id == id }) {
        self.addingController = true
        return
      }
      if self.pad.id != id { self.select(id) }
      self.profileRequest = id
    }
    apps.motorProfiles = { [weak self] in
      guard let self else { return [] }
      return try self.pads.compactMap { device in
        guard let registry = GameMotorPower.registry(device) else { return nil }
        let power = try ProfileDocument.read(device).settings.motorPower
        guard power != 100 else { return nil }
        return GameMotorPower(connection: registry, percent: power)
      }
    }
    apps.bluetoothProfiles = { [weak self] in
      guard let self else { return [] }
      return try self.pads.filter { $0.isBluetooth && $0.editable }.map {
        try BluetoothGameSession(device: $0, settings: ProfileDocument.read($0).settings)
      }
    }
    apps.prepare = { [weak self] executable in
      guard let self else { return false }
      for device in self.pads {
        if !(await self.sharedReader.prepare(device, executable: executable)) { return false }
      }
      return true
    }
    lab.prepare = { [weak self] pad in
      guard let self, !pad.isBluetooth, self.temporaryActive else { return }
      _ = await self.sharedReader.prepare(pad)
    }
    apps.allowed = { [weak self] in self?.temporaryActive == true }
    lab.curve = { [weak self] in self?.settings.triggerCurve ?? TriggerCurve.standard }
    Task {
      await verify()
      if enabled && authorized && UserDefaults.standard.bool(forKey: "hid") {
        start()
      }
      await refresh()
      while !Task.isCancelled {
        try? await Task.sleep(for: .seconds(30))
        if enabled { await refresh() }
      }
    }
  }

  func select(_ id: String) {
    lab.reset()
    selected = id
    invalid = false
    guard active else {
      settings = Settings()
      profiles = ProfileBook()
      return
    }
    do {
      let doc = try ProfileDocument.read(pad)
      settings = doc.settings
      profiles = doc.book
      if profiles.primaryName.flatMap({ profiles.entries[$0] }) == nil || profiles.activeName == nil
      {
        do {
          let linked = try doc.linked(to: pad.title, action: .migration)
          try linked.settings.write(pad, profiles: linked.book)
          profiles = linked.book
          settings = linked.settings
        } catch { self.error = localized("No se pudo guardar el perfil.") }
      }
    } catch {
      profiles = ProfileBook()
      invalid = true
      settings = Settings()
      self.error = localized("Perfil dañado. Se conservó el archivo original.")
    }
  }

  func listTitle(_ device: Pad) -> String {
    guard device.isOffline else { return device.title }
    let matches = remembered.filter { $0.title == device.title }.sorted { $0.id < $1.id }
    guard matches.count > 1, let index = matches.firstIndex(where: { $0.id == device.id }) else {
      return device.title
    }
    return device.title + " · " + String(index + 1)
  }

  func refresh() async {
    guard !scanning && !saving else {
      rescan = true
      return
    }
    scanning = true
    defer {
      scanning = false
      if rescan {
        rescan = false
        Task { await refresh() }
      }
    }
    do {
      async let offline = Bridge.remembered()
      let list = try await Bridge.scan()
      if let known = await offline, known != remembered { remembered = known }
      if list != detected {
        let old = pad
        let activeBeforeScan = active
        let arrivals = list.filter { device in
          !detected.contains {
            $0.id == device.id && $0.connection == device.connection && $0.vid == device.vid
              && $0.pid == device.pid
          }
        }
        for device in arrivals where device.isBluetooth {
          device.recoverArtworkIfUnique(membership: membership)
        }
        for device in arrivals where device.isBluetooth {
          if !membership.contains(device) { membership.set(device, included: true) }
        }
        detected = list
        for device in arrivals { arrived(device) }
        if let first = arrivals.first(where: { $0.isBluetooth }),
          !lab.active && !lab.starting && !activeBeforeScan
        {
          select(first.id)
        } else if old.id != pad.id || !list.contains(where: { $0.id == selected }) {
          select(pad.id)
        }
      }
    } catch {
      lab.stop()
      detected = []
      self.error = localized("No se pudo consultar el adaptador USB.")
    }
  }

  func save(_ value: Settings, profiles book: ProfileBook? = nil) {
    guard active && !saving && !invalid && (canEdit || book != nil) else { return }
    do {
      let document = ProfileDocument(settings: value, book: book ?? profiles)
      try value.write(pad, profiles: document.book)
      profiles = document.book
      settings = value
      if book == nil { UserDefaults.standard.removeObject(forKey: pad.labKey) }
    } catch { self.error = localized("No se pudo guardar el perfil.") }
  }

}
