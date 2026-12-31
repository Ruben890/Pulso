import Foundation
import Network

@MainActor final class LocalDebug: ObservableObject {
  @Published private(set) var enabled = false
  @Published private(set) var status = localized(CommonMessage.powerOff)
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
    status = localized(CommonMessage.powerOff)
  }

  func start() {
    guard !enabled, (1024...65535).contains(port),
      let endpoint = NWEndpoint.Port(rawValue: UInt16(port))
    else {
      status = localized(CommonMessage.chooseAPortBetween1024And65535)
      return
    }
    do {
      let parameters = NWParameters.tcp
      parameters.requiredLocalEndpoint = .hostPort(host: .ipv4(.loopback), port: endpoint)
      let server = try NWListener(using: parameters)
      listener = server
      enabled = true
      status = localized(CommonMessage.starting)
      server.stateUpdateHandler = { [weak self, weak server] state in
        Task { @MainActor in
          guard let self, let server, self.listener === server else { return }
          switch state {
          case .ready: self.status = localized(CommonMessage.listeningOn127001, self.port)
          case .failed, .waiting:
            self.stop()
            self.status = localized(CommonMessage.portUnavailableTryADifferentOne)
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
          self.status = localized(CommonMessage.localClientConnected)
          self.send()
        case .failed, .cancelled:
          self.client = nil
          self.sending = false
          self.status = localized(CommonMessage.listeningOn127001, self.port)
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
    let message = DebugFrameDTO(
      frame: frame, pad: pad, curve: curve, time: Date().timeIntervalSince1970)
    guard let payload = try? message.encodedLine() else { return }
    latest = payload
    send()
  }

  func clear() { latest = nil }
}
