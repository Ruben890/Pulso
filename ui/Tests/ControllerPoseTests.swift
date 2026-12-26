import Foundation
import simd

func controllerPoseTests() {
  var pose = ControllerPose()
  for _ in 0..<60 { pose.advance(rate: SIMD3(90, 0, 0), elapsed: 1.0 / 60) }
  precondition(abs(pose.gravity.z + 1) < 1e-8)
  precondition(abs(pose.rotation.act(SIMD3(0, 1, 0)).z - 1) < 1e-8)
  var turn = ControllerPose()
  for _ in 0..<60 { turn.advance(rate: SIMD3(0, 90, 0), elapsed: 1.0 / 60) }
  precondition(abs(turn.rotation.act(SIMD3(0, 0, 1)).x - 1) < 1e-8)
  for _ in 0..<60 { turn.advance(rate: SIMD3(0, 90, 0), elapsed: 1.0 / 60) }
  precondition(abs(turn.rotation.act(SIMD3(0, 0, 1)).z + 1) < 1e-8)
  pose.advance(rate: .zero, elapsed: 0.2)
  precondition(pose.gravity == SIMD3(0, 1, 0))
  pose.advance(rate: SIMD3(0, 90, 0), elapsed: 0.05, tilt: .zero)
  precondition(pose.rotation.angle > 0)
  precondition(!PreviewStick.automatic.rightHand([12000, 0, 0, 0]))
  precondition(PreviewStick.automatic.rightHand([0, 0, 0, -24000]))
  precondition(!PreviewStick.left.rightHand([0, 0, 0, 20000]))
  precondition(!PreviewStick.right.rightHand([]))
}
