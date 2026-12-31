import SwiftUI
import simd

enum NavigationMesh {
  typealias Point = SIMD3<Double>

  private struct Face {
    let points: [Point]
    let color: Color
  }

  // A raised spine, swept wings and a contrasting underside mark the local forward axis.
  private static let faces: [Face] = {
    let nose = Point(0, 0, -1.06)
    let spine = Point(0, 0.26, 0.26)
    let tail = Point(0, 0.02, 0.32)
    let bottom = Point(0, -0.16, 0.28)
    var result = [Face]()
    for side in [-1.0, 1.0] {
      let wing = Point(0.78 * side, 0.015, 0.65)
      let rim = Point(0.78 * side, -0.075, 0.65)
      let stripe = Point(0.19 * side, 0.09, 0.35)
      let edge = Point(0.19 * side, -0.12, 0.35)
      result += [
        Face(points: [nose, wing, stripe], color: Color(red: 0.78, green: 0.89, blue: 1)),
        Face(points: [nose, stripe, spine], color: side < 0 ? .cyan : .blue),
        Face(points: [stripe, tail, spine], color: .blue),
        Face(points: [wing, rim, edge, stripe], color: .indigo),
        Face(points: [stripe, edge, bottom, tail], color: .orange),
        Face(points: [nose, rim, wing], color: .blue),
        Face(points: [nose, edge, rim], color: Color(red: 0.15, green: 0.33, blue: 0.68)),
        Face(points: [nose, bottom, edge], color: .orange),
      ]
    }
    return result
  }()

  static func draw(in context: inout GraphicsContext, camera: StageCamera, rotation: simd_quatd) {
    let eye = rotation.inverse.act(camera.eye)
    let light = rotation.inverse.act(simd_normalize(Point(-0.6, 1, 0.45)))
    let ordered = faces.map { face in
      (face, simd_dot(face.points.reduce(.zero, +), eye) / Double(face.points.count))
    }.sorted { $0.1 < $1.1 }
    for (face, _) in ordered {
      let vertices = face.points
      let normal = simd_normalize(simd_cross(vertices[1] - vertices[0], vertices[2] - vertices[0]))
      let middle = vertices.reduce(.zero, +) / Double(vertices.count)
      let inner = Point(middle.x < 0 ? -0.12 : 0.12, 0, 0.12)
      let outward = simd_dot(normal, middle - inner) < 0 ? -normal : normal
      guard simd_dot(outward, eye * 7 - middle) > 0 else { continue }
      let diffuse = max(0, simd_dot(light, outward))
      var path = Path()
      for (index, vertex) in vertices.enumerated() {
        let point = camera.project(rotation.act(vertex))
        if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
      }
      path.closeSubpath()
      context.fill(path, with: .color(face.color))
      context.fill(path, with: .color(.black.opacity(0.46 * (1 - diffuse))))
      context.stroke(path, with: .color(.white.opacity(0.25)), lineWidth: 0.8)
    }
  }
}
