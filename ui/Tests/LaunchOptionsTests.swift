func launchOptionsTests() {
  let normal = LaunchOptions(["Pulso", "--unknown", "--background-extra"])
  precondition(!normal.background && !normal.sample)
  let background = LaunchOptions(["Pulso", "--background"])
  precondition(background.background && !background.sample)
  let sample = LaunchOptions(["Pulso", "--sample"])
  precondition(sample.sample && !sample.background)
  let both = LaunchOptions(["Pulso", "--sample", "--background", "--sample"])
  precondition(both.sample && both.background)
}
