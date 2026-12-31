struct LaunchOptions {
  let background: Bool
  let sample: Bool

  init(_ arguments: [String]) {
    let options = Set(arguments.compactMap(LaunchOption.init(rawValue:)))
    background = options.contains(.background)
    sample = options.contains(.sample)
  }
}
