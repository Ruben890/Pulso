import Darwin
import Foundation

/// Only for finite requests. Live capture and sharing own their processes separately.
struct ToolRunner: Sendable {
  var timeout: TimeInterval = 60
  var maximumBytes = 16 * 1024 * 1024

  struct Output: Sendable {
    let data: Data
    let status: Int32
  }

  func run(_ executable: URL, arguments: [String]) async throws -> Output {
    let progress = Progress(totalUnitCount: 1)
    return try await withTaskCancellationHandler {
      try await withCheckedThrowingContinuation { continuation in
        DispatchQueue.global(qos: .utility).async {
          continuation.resume(
            with: Result {
              try execute(executable, arguments: arguments, progress: progress)
            })
        }
      }
    } onCancel: {
      progress.cancel()
    }
  }

  private func execute(_ executable: URL, arguments: [String], progress: Progress) throws -> Output
  {
    let process = Process()
    let pipe = Pipe()
    process.executableURL = executable
    process.arguments = arguments
    process.standardOutput = pipe
    let deadline = ProcessInfo.processInfo.systemUptime + timeout
    if progress.isCancelled { throw CancellationError() }
    try process.run()
    defer {
      if process.isRunning { process.terminate() }
      try? pipe.fileHandleForReading.close()
    }
    var data = Data()
    var source = pollfd(
      fd: pipe.fileHandleForReading.fileDescriptor, events: Int16(POLLIN), revents: 0)
    var buffer = [UInt8](repeating: 0, count: 32 * 1024)
    var eof = false
    while !eof || process.isRunning {
      if progress.isCancelled { throw CancellationError() }
      if ProcessInfo.processInfo.systemUptime >= deadline { throw Failure.timedOut }
      if eof {
        Thread.sleep(forTimeInterval: 0.01)
        continue
      }
      let ready = poll(&source, 1, 50)
      if ready == 0 || (ready < 0 && errno == EINTR) { continue }
      guard ready > 0 else { throw Failure.readFailed }
      let count = read(source.fd, &buffer, buffer.count)
      if count < 0 && errno == EINTR { continue }
      guard count >= 0 else { throw Failure.readFailed }
      guard count <= maximumBytes - data.count else { throw Failure.outputLimit }
      eof = count == 0
      data.append(contentsOf: buffer.prefix(count))
    }
    return Output(data: data, status: process.terminationStatus)
  }
}
