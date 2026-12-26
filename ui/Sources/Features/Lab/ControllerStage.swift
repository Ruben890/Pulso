import SwiftUI
import simd

struct ControllerStage: View {
  let pad: Pad
  let pose: ControllerPose
  let shake: Double

  var body: some View {
    GeometryReader { area in
      let size = area.size
      let width = min(size.width * 0.61, size.height * 1.22)
      ZStack {
        RadialGradient(
          colors: [.blue.opacity(0.09), .clear], center: .center, startRadius: 0, endRadius: width)
        MotionGrid()
        Ellipse().fill(.black.opacity(0.28)).frame(width: width * 0.9, height: 22)
          .blur(radius: 10).offset(y: size.height * 0.32)
        Canvas { context, bounds in
          let plane = pose.plane
          guard let art = context.resolveSymbol(id: plane.view) else { return }
          let x = plane.orientation.act(SIMD3(1, 0, 0))
          let y = plane.orientation.act(SIMD3(0, 1, 0))
          let height = width * 0.64
          let extent = abs(x.y) * width + abs(y.y) * height
          let scale = min(1, bounds.height * 0.8 / max(1, extent))
          context.translateBy(x: bounds.width / 2 + shake, y: bounds.height / 2)
          context.scaleBy(x: scale, y: scale)
          context.concatenate(CGAffineTransform(a: x.x, b: -x.y, c: -y.x, d: y.y, tx: 0, ty: 0))
          context.draw(art, at: .zero, anchor: .center)
        } symbols: {
          ForEach(Angle.allCases, id: \.self) { side in
            Art(pad, angle: side).frame(width: width, height: width * 0.64).tag(side)
          }
        }
        RotationGuide()
      }.frame(width: size.width, height: size.height)

    }.clipped().accessibilityLabel(localized("Prueba de movimiento"))
  }

}

private struct MotionGrid: View {
  var body: some View {
    Canvas { context, size in
      var grid = Path()
      for index in -12...12 {
        let x = CGFloat(index) * size.width / 12
        grid.move(to: CGPoint(x: size.width / 2 + x * 0.32, y: 0))
        grid.addLine(to: CGPoint(x: size.width / 2 + x * 1.6, y: size.height))
      }
      for index in 1...12 {
        let y = size.height * pow(CGFloat(index) / 12, 1.6)
        grid.move(to: CGPoint(x: 0, y: y))
        grid.addLine(to: CGPoint(x: size.width, y: y))
      }
      context.stroke(grid, with: .color(.secondary.opacity(0.14)), lineWidth: 0.7)
    }.mask(LinearGradient(colors: [.clear, .white], startPoint: .top, endPoint: .bottom))
  }
}

private struct RotationGuide: View {
  var body: some View {
    Canvas { context, size in
      let w = size.width
      let h = size.height
      for i in 0..<3 {
        let color = MotionPalette.axes[i]
        let origin = [
          CGPoint(x: w * 0.72, y: h * 0.22), CGPoint(x: w * 0.17, y: h * 0.59),
          CGPoint(x: w * 0.39, y: h * 0.14),
        ][i]
        let end = [
          CGPoint(x: w * 0.79, y: h * 0.76), CGPoint(x: w * 0.76, y: h * 0.79),
          CGPoint(x: w * 0.60, y: h * 0.13),
        ][i]
        let control = [
          CGPoint(x: w * 0.93, y: h * 0.45), CGPoint(x: w * 0.18, y: h * 0.91),
          CGPoint(x: w * 0.50, y: -h * 0.02),
        ][i]
        var path = Path()
        path.move(to: origin)
        path.addQuadCurve(to: end, control: control)
        let a = atan2(end.y - control.y, end.x - control.x)
        for sign in [-1.0, 1.0] {
          path.move(to: end)
          path.addLine(
            to: CGPoint(x: end.x - 8 * cos(a + sign * 0.5), y: end.y - 8 * sin(a + sign * 0.5)))
        }
        context.stroke(path, with: .color(color), lineWidth: 2)
        let label = [
          CGPoint(x: w * 0.90, y: h * 0.42), CGPoint(x: w * 0.43, y: h * 0.92),
          CGPoint(x: w * 0.5, y: h * 0.13),
        ][i]
        context.draw(
          Text(["X · Pitch", "Y · Yaw", "Z · Roll"][i]).font(.caption.bold()).foregroundColor(
            color), at: label)
      }
    }.zIndex(2)
  }
}
