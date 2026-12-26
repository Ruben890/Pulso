import Foundation

@MainActor final class SharedReader {
  private var pending = [String: Task<Bool, Never>]()

  func prepare(_ pad: Pad) async -> Bool {
    guard pad.approved == 1, pad.protocol == .gip else { return true }
    if let task = pending[pad.id] { return await task.value }
    let task = Task.detached(priority: .userInitiated) {
      let process = Process()
      let pipe = Pipe()
      process.executableURL = Bridge.bin.appendingPathComponent("controllerctl")
      process.arguments = ["share", "--device", pad.id]
      process.standardOutput = pipe
      process.qualityOfService = .userInitiated
      do {
        try process.run()
        return try pipe.fileHandleForReading.read(upToCount: 1) == Data([1])
      } catch { return false }
    }
    pending[pad.id] = task
    let ready = await task.value
    pending[pad.id] = nil
    return ready
  }
}
