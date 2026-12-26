import SwiftUI
import simd

struct ControllerStage: View {
  let pose: ControllerPose
  let shake: Double

  var body: some View {
    Canvas { context, size in
      let camera = StageCamera(size: size)
      camera.drawGrid(&context)
      camera.drawGuides(&context, foreground: false)
      context.drawLayer { layer in
        layer.translateBy(x: shake, y: 0)
        NavigationMesh.draw(in: &layer, camera: camera, rotation: pose.rotation)
      }
      camera.drawGuides(&context, foreground: true)
    }.background(
      RadialGradient(
        colors: [
          Color(red: 0.14, green: 0.19, blue: 0.27), Color(red: 0.055, green: 0.067, blue: 0.096),
        ], center: .center, startRadius: 0, endRadius: 360)
    )
    .clipShape(RoundedRectangle(cornerRadius: 14))
    .accessibilityLabel(localized("Prueba de movimiento"))
  }
}

struct StageCamera {
  typealias Point = SIMD3<Double>
  let size: CGSize
  let eye = simd_normalize(Point(0.47, 0.65, 0.8))
  let right = simd_normalize(Point(0.8, 0, -0.47))

  func project(_ point: Point) -> CGPoint {
    let scale = min(size.height * 0.38, size.width * 0.24) / (1 - simd_dot(point, eye) / 7)
    let up = simd_cross(eye, right)
    return CGPoint(
      x: size.width / 2 + scale * simd_dot(point, right),
      y: size.height / 2 - scale * simd_dot(point, up))
  }

  func drawGrid(_ context: inout GraphicsContext) {
    var grid = Path()
    for index in -16...16 {
      let t = Double(index) * 0.32
      grid.move(to: project(Point(t, -0.83, -5)))
      grid.addLine(to: project(Point(t, -0.83, 5)))
      grid.move(to: project(Point(-5, -0.83, t)))
      grid.addLine(to: project(Point(5, -0.83, t)))
    }
    context.stroke(
      grid,
      with: .linearGradient(
        Gradient(colors: [.clear, .white.opacity(0.16)]), startPoint: .zero,
        endPoint: CGPoint(x: 0, y: size.height)), lineWidth: 0.7)
    let shadow = CGRect(
      x: size.width / 2 - size.height * 0.31, y: size.height * 0.735, width: size.height * 0.62,
      height: size.height * 0.1)
    context.drawLayer { layer in
      layer.addFilter(.blur(radius: 10))
      layer.fill(Path(ellipseIn: shadow), with: .color(.black.opacity(0.55)))
    }
  }

  func drawGuides(_ context: inout GraphicsContext, foreground: Bool) {
    let axes = [Point(1, 0, 0), Point(0, 1, 0), Point(0, 0, 1)]
    for i in axes.indices {
      let color = MotionPalette.axes[i]
      var arc = Path()
      for j in 0...96 {
        let theta = Double(j) * Double.pi / 48
        let point = (axes[(i + 1) % 3] * cos(theta) + axes[(i + 2) % 3] * sin(theta)) * 1.12
        if j == 0 || (simd_dot(point, eye) > 0) != foreground {
          arc.move(to: project(point))
        } else {
          arc.addLine(to: project(point))
        }
      }
      context.stroke(
        arc, with: .color(color.opacity(foreground ? 0.55 : 0.32)),
        style: StrokeStyle(lineWidth: 1.2, dash: foreground ? [] : [4, 4]))
      guard foreground else { continue }
      let start = project(axes[i] * 1.06)
      let end = project(axes[i] * 1.31)
      var shaft = Path()
      shaft.move(to: start)
      shaft.addLine(to: end)
      let a = atan2(end.y - start.y, end.x - start.x)
      for sign in [-1.0, 1.0] {
        shaft.move(to: end)
        shaft.addLine(
          to: CGPoint(x: end.x - 8 * cos(a + sign * 0.5), y: end.y - 8 * sin(a + sign * 0.5)))
      }
      context.stroke(shaft, with: .color(color), lineWidth: 2)
      var label = end
      label.x += [38, 38, -38][i]
      label.y = max(16, label.y)
      context.draw(
        Text(["X · Pitch", "Y · Yaw", "Z · Roll"][i]).font(.caption.bold()).foregroundColor(color),
        at: label)
    }
  }
}
