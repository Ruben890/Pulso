import Foundation
import Network

@MainActor final class LocalDebug: ObservableObject {
  @Published private(set) var enabled = false
  @Published private(set) var status = localized("Apagado")
  @Published var port = 48731
  private var listener: NWListener?
  private var client: NWConnection?
  private var latest: Data?
  private var sending = false

  func stop() {
    listener?.cancel()
    listener = nil
    client?.cancel()
    client = nil
    latest = nil
    enabled = false
    sending = false
    status = localized("Apagado")
  }

  func start() {
    guard !enabled, (1024...65535).contains(port),
      let endpoint = NWEndpoint.Port(rawValue: UInt16(port))
    else {
      status = localized("Elige un puerto de 1024 a 65535")
      return
    }
    do {
      let parameters = NWParameters.tcp
      parameters.requiredLocalEndpoint = .hostPort(host: "127.0.0.1", port: endpoint)
      let server = try NWListener(using: parameters)
      listener = server
      enabled = true
      status = localized("Iniciando…")
      server.stateUpdateHandler = { [weak self, weak server] state in
        Task { @MainActor in
          guard let self, let server, self.listener === server else { return }
          switch state {
          case .ready: self.status = "Escuchando en 127.0.0.1:\(self.port)"
          case .failed, .waiting:
            self.stop()
            self.status = localized("Puerto no disponible. Prueba otro.")
          default: break
          }
        }
      }
      server.newConnectionHandler = { [weak self, weak server] connection in
        Task { @MainActor in
          guard let self, let server, self.listener === server, self.client == nil else {
            connection.cancel()
            return
          }
          self.accept(connection)
        }
      }
      server.start(queue: .main)
    } catch {
      stop()
      status = error.localizedDescription
    }
  }

  private func accept(_ connection: NWConnection) {
    client = connection
    connection.stateUpdateHandler = { [weak self, weak connection] state in
      Task { @MainActor in
        guard let self, let connection, self.client === connection else { return }
        switch state {
        case .ready:
          self.status = localized("Cliente local conectado")
          self.send()
        case .failed, .cancelled:
          self.client = nil
          self.sending = false
          self.status = localized("Escuchando en 127.0.0.1:%ld", self.port)
        default: break
        }
      }
    }
    connection.start(queue: .main)
    connection.receive(minimumIncompleteLength: 1, maximumLength: 1) {
      [weak connection] _, _, _, _ in connection?.cancel()
    }
  }

  private func send() {
    guard !sending, let client, let latest else { return }
    sending = true
    self.latest = nil
    client.send(
      content: latest,
      completion: .contentProcessed { [weak self, weak client] error in
        Task { @MainActor in
          guard let self, let client, self.client === client else { return }
          self.sending = false
          if error != nil { client.cancel() } else { self.send() }
        }
      })
  }

  func publish(_ frame: LabSample, pad: Pad, curve: [Int]) {
    guard enabled else { return }
    let data: [String: Any] = [
      "vid": pad.vid, "pid": pad.pid, "time": Date().timeIntervalSince1970,
      "usb": frame.raw, "axes": frame.axes, "buttons": frame.buttons, "mapped": frame.mapped,
      "hat": frame.hat, "rawTriggers": frame.triggers,
      "triggers": (0..<2).map {
        TriggerCurve.output(frame.triggers[$0], index: $0, values: curve, left: frame.triggers[0])
      },
    ]
    guard var payload = try? JSONSerialization.data(withJSONObject: data) else { return }
    payload.append(10)
    latest = payload
    send()
  }

  func clear() { latest = nil }
}
