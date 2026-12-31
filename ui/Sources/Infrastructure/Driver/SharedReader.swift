import Foundation

@MainActor final class SharedReader {
  private final class Session {
    let process: Process
    let commands: FileHandle
    let ready: Task<Handshake?, Never>

    private(set) var grants = Set<URL>()

    init(process: Process, commands: FileHandle, ready: Task<Handshake?, Never>) {
      self.process = process
      self.commands = commands
      self.ready = ready
    }

    @MainActor func authorize(_ executable: URL?) async -> Bool {
      guard let status = await ready.value else { return false }
      if status == .existing { return true }
      guard let executable else { return true }
      let path = executable.resolvingSymlinksInPath().path
      guard !path.contains(DriverProtocol.recordEnd), path.utf8.count < PATH_MAX else {
        return false
      }
      let bytes = Array((path + DriverProtocol.recordEnd).utf8)
      let written = bytes.withUnsafeBytes {
        Darwin.write(commands.fileDescriptor, $0.baseAddress, $0.count) == $0.count
      }
      if written && grants.count < 64 { grants.insert(executable.resolvingSymlinksInPath()) }
      return written
    }
  }

  private var sessions = [String: Session]()

  func prepare(_ pad: Pad, executable: URL? = nil) async -> Bool {
    await launch(pad, executable: executable, retry: true)
  }

  private func recover(_ pad: Pad, process: Process) async {
    guard let key = pad.connection, let old = sessions[key], old.process === process,
      process.terminationReason == .exit, process.terminationStatus == EX_TEMPFAIL
    else { return }
    let grants = old.grants
    sessions[key] = nil
    try? await Task.sleep(for: .milliseconds(300))
    guard !Task.isCancelled, let inventory = try? await Bridge.scan(),
      inventory.contains(where: {
        $0.id == pad.id && $0.connection == key && $0.vid == pad.vid && $0.pid == pad.pid
          && $0.approved == 1
      }),
      sessions[key] == nil, await launch(pad, executable: nil, retry: false),
      let replacement = sessions[key]
    else { return }
    for url in grants { _ = await replacement.authorize(url) }
  }

  private func launch(_ pad: Pad, executable: URL?, retry: Bool) async -> Bool {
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
    process.executableURL = Bridge.bin.appendingPathComponent(DriverCommand.executable)
    process.arguments = DriverCommand.share(pad.id)
    var environment = ProcessInfo.processInfo.environment
    environment[DriverEnvironment.launchPipe] = DriverProtocol.enabled
    environment[DriverEnvironment.usbSession] = pad.connection
    if retry && pad.connection != nil {
      process.terminationHandler = { [weak self] ended in
        Task { @MainActor in await self?.recover(pad, process: ended) }
      }
    }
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
