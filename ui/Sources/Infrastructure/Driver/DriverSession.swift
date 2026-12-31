import Foundation

@MainActor final class DriverSession {
  typealias Lines = AsyncLineSequence<FileHandle.AsyncBytes>
  private let process = Process()

  init(executable: URL, arguments: [String] = []) {
    process.executableURL = executable
    process.arguments = arguments
  }

  func launch(onExit: @escaping @MainActor (DriverSession) -> Void) throws {
    process.terminationHandler = { [weak self] _ in
      Task { @MainActor in
        guard let self else { return }
        onExit(self)
      }
    }
    try process.run()
  }

  func readLines() throws -> AsyncLineSequence<FileHandle.AsyncBytes> {
    let pipe = Pipe()
    process.standardOutput = pipe
    process.standardError = pipe
    try process.run()
    return pipe.fileHandleForReading.bytes.lines
  }

  func terminate() {
    if process.isRunning { process.terminate() }
  }
}
