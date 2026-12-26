import Foundation

@main struct Runner {
  static func main() throws {
    accessoryPowerTests()
    transportTests()
    joyConGroupingTests()
    motionTests()
    try stickMotionTests()
    try diagnosticReportTests()
    try sdlIdentityTests()
    try bluetoothTests()
    faceButtonTests()
    try gameSessionTests()
    try profileVibrationTests()
    try bluetoothGameMapTests()
    try controllerArtworkTests()
    try calibrationTests()
    try profileTests()
    try namedProfileTests()
    try primaryProfileTests()
    try themeTests()
    try catalogTests()
    try controllerTests()
    membershipTests()
    try portProfileTests()
    try controllerRemovalTests()
    legendTests()
    labTests()
    positionTests()
    triggerTests()
    print("Pulso · calibración y contrato compartido correctos")
  }
}
