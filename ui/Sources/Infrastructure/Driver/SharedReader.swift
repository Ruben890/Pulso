import Foundation

@MainActor final class SharedReader {
  private enum Handshake: UInt8, Sendable {
    case started = 1
    case existing = 2
  }

  private struct Session {
    let process: Process
    let commands: FileHandle
    let ready: Task<Handshake?, Never>

    func authorize(_ executable: URL?) async -> Bool {
      guard let status = await ready.value else { return false }
      if status == .existing { return true }
      guard let executable else { return true }
      let path = executable.resolvingSymlinksInPath().path
      guard !path.contains("\n"), path.utf8.count < PATH_MAX else { return false }
      let bytes = Array((path + "\n").utf8)
      return bytes.withUnsafeBytes {
        Darwin.write(commands.fileDescriptor, $0.baseAddress, $0.count) == $0.count
      }
    }
  }

  private var sessions = [String: Session]()

  func prepare(_ pad: Pad, executable: URL? = nil) async -> Bool {
    guard pad.approved == 1, pad.protocol == .gip else { return true }
    let key = pad.connection ?? pad.id
    sessions = sessions.filter { $0.value.process.isRunning }
    if let session = sessions[key] {
      return await session.authorize(executable)
    }
    let process = Process()
    let status = Pipe()
    let commands = Pipe()
    let handle = commands.fileHandleForWriting
    guard fcntl(handle.fileDescriptor, F_SETNOSIGPIPE, 1) == 0,
      fcntl(handle.fileDescriptor, F_SETFL, O_NONBLOCK) == 0
    else { return false }
    process.executableURL = Bridge.bin.appendingPathComponent("controllerctl")
    process.arguments = ["share", "--device", pad.id]
    var environment = ProcessInfo.processInfo.environment
    environment["PULSO_LAUNCH_PIPE"] = "1"
    process.environment = environment
    process.standardInput = commands
    process.standardOutput = status
    process.qualityOfService = .userInitiated
    do {
      try process.run()
    } catch { return false }
    let ready = Task.detached(priority: .userInitiated) { () -> Handshake? in
      guard let code = try? status.fileHandleForReading.read(upToCount: 1)?.first else {
        return nil
      }
      return Handshake(rawValue: code)
    }
    let session = Session(process: process, commands: handle, ready: ready)
    sessions[key] = session
    return await session.authorize(executable)
  }
}
