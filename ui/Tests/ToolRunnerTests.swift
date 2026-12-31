import Foundation

func toolRunnerTests() async throws {
  let echo = URL(fileURLWithPath: "/bin/echo")
  let sleep = URL(fileURLWithPath: "/bin/sleep")
  let output = try await ToolRunner().run(echo, arguments: ["ok"])
  precondition(output.status == 0 && output.data == Data("ok\n".utf8))
  do {
    _ = try await ToolRunner(maximumBytes: 2).run(echo, arguments: ["ok"])
    preconditionFailure()
  } catch ToolRunner.Failure.outputLimit {}
  do {
    _ = try await ToolRunner(timeout: 0.1).run(sleep, arguments: ["3"])
    preconditionFailure()
  } catch ToolRunner.Failure.timedOut {}
  let task = Task { try await ToolRunner().run(sleep, arguments: ["3"]) }
  try await Task.sleep(for: .milliseconds(100))
  task.cancel()
  do {
    _ = try await task.value
    preconditionFailure()
  } catch is CancellationError {}
}
