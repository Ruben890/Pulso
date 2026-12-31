extension ToolRunner {
  enum Failure: Error { case timedOut, outputLimit, readFailed }
}
