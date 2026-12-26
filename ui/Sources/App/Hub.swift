import SwiftUI

@MainActor final class Hub: ObservableObject {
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

  @Published var pads = [Pad]()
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
    do { try device.prepareDraft() } catch {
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

  var pad: Pad { pads.first { $0.id == selected } ?? pads.first ?? Pad.preset }
  var active: Bool { !pads.isEmpty }
  var canEdit: Bool { active && pad.editable && !invalid && !saving }
  var calibrated: Bool { settings.measured || (pad.leftYToRightXPermille ?? 0) != 0 }
  init() {
    listen()
    alerts.select = { [weak self] id in
      guard let self, !self.saving, self.pads.contains(where: { $0.id == id }) else { return }
      if self.pad.id != id { self.select(id) }
      self.profileRequest = id
    }
    apps.prepare = { [weak self] in
      guard let self else { return false }
      for device in self.pads {
        if !(await self.sharedReader.prepare(device)) { return false }
      }
      return true
    }
    lab.prepare = { [weak self] pad in
      guard let self, self.temporaryActive else { return }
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
    do {
      let doc = try ProfileDocument.read(pad)
      settings = doc.settings
      profiles = doc.book
    } catch {
      profiles = ProfileBook()
      invalid = true
      settings = Settings()
      self.error = localized("Perfil dañado. Se conservó el archivo original.")
    }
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
      let list = try await Bridge.scan()
      if list != pads {
        let old = pad
        let arrivals = list.filter { device in
          !pads.contains {
            $0.id == device.id && $0.connection == device.connection && $0.vid == device.vid
              && $0.pid == device.pid
          }
        }
        pads = list
        for device in arrivals { arrived(device) }
        if old != pad || !list.contains(where: { $0.id == selected }) {
          select(pad.id)
        }
      }
    } catch {
      lab.stop()
      pads = []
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
