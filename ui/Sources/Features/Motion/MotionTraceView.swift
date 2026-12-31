import SwiftUI

struct MotionTraceView: View {
  let server: MotionServer
  let pad: Pad
  @State private var trace = MotionTrace()
  @State private var clients = 0

  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      HStack {
        Text(localized(CommonMessage.activeClients) + DisplayFormat.detailValue(clients))
        Spacer()
        Button(localized(CommonMessage.copyCsv)) { MotionTransfer.copy(trace.csv) }.disabled(
          trace.points.isEmpty)
      }
      MotionGraph(trace: trace)
    }.task {
      while !Task.isCancelled {
        clients = server.clients
        if let s = server.monitor(pad) {
          trace.append(
            .init(
              milliseconds: DispatchTime.now().uptimeNanoseconds / 1_000_000,
              gyro: SIMD3(s.gx, s.gy, s.gz), acceleration: SIMD3(s.ax, s.ay, s.az)))
        } else if !trace.points.isEmpty {
          trace = MotionTrace()
        }
        do { try await Task.sleep(for: .milliseconds(50)) } catch { return }
      }
    }
  }
}
