import Foundation

func themeTests() throws {
  let sample = try Data(contentsOf: URL(fileURLWithPath: "docs/themes/aurora.json"))
  let imported = try ControllerTheme.decode(sample)
  precondition(imported.pattern == .stripes)
  for item in ControllerTheme.included {
    let copy = try ControllerTheme.decode(JSONEncoder().encode(item))
    precondition(copy == item)
  }
  for invalid in ["#EEE", "333333", "#Z44100"] { precondition(ControllerTheme.rgb(invalid) == nil) }
  precondition((try? ControllerTheme.decode(Data(count: 16385))) == nil)
}
