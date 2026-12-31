import Foundation

@MainActor final class VibrationSession {
  private let input = Pipe()
  private let process = Process()

  func start(tool: URL, arguments: [String], completion: @escaping @MainActor (Bool) -> Void) throws
  {
    process.executableURL = tool
    process.arguments = arguments
    process.standardInput = input
    process.terminationHandler = { child in
      DispatchQueue.main.async { completion(child.terminationStatus == 0) }
    }
    try process.run()
  }

  func cancel() {
    try? input.fileHandleForWriting.close()
  }
}
