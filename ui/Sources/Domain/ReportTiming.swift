struct ReportTiming {
  private var samples = 0
  private var mean = 0.0
  private var squaredDeviations = 0.0
  private var grouped = false

  mutating func record(micros: Int, count: Int) {
    guard count == 1 else {
      grouped = true
      return
    }
    samples += 1
    let delta = Double(micros) - mean
    mean += delta / Double(samples)
    squaredDeviations += delta * (Double(micros) - mean)
  }

  var jitter: Double? {
    guard !grouped, samples >= 2 else { return nil }
    return (max(0, squaredDeviations) / Double(samples)).squareRoot() / 1000
  }
}
