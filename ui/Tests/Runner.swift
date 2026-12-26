import Foundation

@main struct Runner {
  static func main() throws {
    try calibrationTests()
    try profileTests()
    try namedProfileTests()
    try themeTests()
    try catalogTests()
    try controllerTests()
    membershipTests()
    legendTests()
    labTests()
    positionTests()
    triggerTests()
    print("Pulso · calibración y contrato compartido correctos")
  }
}
