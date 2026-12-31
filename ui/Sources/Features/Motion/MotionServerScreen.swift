import SwiftUI

struct MotionServerScreen: View {
  @ObservedObject var server: MotionServer
  let pad: Pad
  let games: [String]
  @State private var game = ""
  @AppStorage(PreferenceKey.automaticMotion) private var automatic = false

  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      HStack {
        Text(localized(CommonMessage.dsuCemuhook)).font(.title.bold())
        HelpIcon(.dsu)
        Text(pad.title).lineLimit(1).foregroundStyle(.secondary)
        Spacer()
      }
      Divider()
      HStack(alignment: .top, spacing: 20) {
        ScrollView {
          VStack(alignment: .leading, spacing: 12) {

            HStack {
              Text(MotionLabel.host)
              TextField(
                localized(CommonMessage.port), value: $server.port, format: .number.grouping(.never)
              )
              .frame(width: 64).disabled(server.running)
              Button {
                let clipboard = NSPasteboard.general
                clipboard.clearContents()
                clipboard.setString(MotionLabel.endpoint(server.port), forType: .string)
              } label: {
                Image(systemName: SystemSymbol.docOnDoc.rawValue)
              }.help(localized(MotionMessage.copyHostAndPort))
                .accessibilityLabel(localized(MotionMessage.copyHostAndPort))
              Picker(MotionLabel.hertz, selection: $server.rate) {
                ForEach([30, 60, 100, 120, 200], id: \.self) { Text(String($0)).tag($0) }
              }.disabled(server.running)
              Button(
                localized(
                  server.running ? CommonMessage.stop.rawValue : MotionMessage.start.rawValue)
              ) {
                if server.running { server.stop() } else { server.start() }
              }.buttonStyle(.borderedProminent)
            }
            if server.failed {
              Text(localized(MotionMessage.portUnavailable))
                .foregroundStyle(
                  .orange)
            }
            Toggle(localized(MotionMessage.startDsuWhenPulsoOpens), isOn: $automatic)
            HStack {
              Picker(
                localized(MotionMessage.controllerSlot),
                selection: Binding(
                  get: { server.assignments[pad.sharedKey] ?? -1 },
                  set: { server.assign(pad.sharedKey, index: $0) })
              ) {
                Text(localized(CommonMessage.unassigned)).tag(-1)
                ForEach(0..<4, id: \.self) { index in
                  Text(MotionLabel.slot(index)).tag(index).disabled(
                    server.assignments.contains { $0.value == index && $0.key != pad.sharedKey })
                }
              }
              HelpIcon(.dsuSlot)
            }
            ForEach(server.assignments.keys.sorted(), id: \.self) { key in
              if key != pad.sharedKey, let index = server.assignments[key] {
                Button(localized(MotionMessage.releaseSlot, index)) {
                  server.assign(key, index: -1)
                }
              }
            }
            Divider()
            Picker(localized(CommonMessage.application), selection: $game) {
              Text(localized(CommonMessage.defaultLabel)).tag("")
              ForEach(games, id: \.self) { path in
                Text(URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent).tag(
                  path)
              }
            }
            Text(localized(MotionMessage.theGameProfileActivatesWhenTheGame)).font(
              .caption)
            MotionOptions(server: server, pad: pad, game: game).id(
              MotionRoute.key(pad.sharedKey, game))
          }.padding().frame(width: 420)
        }.frame(width: 420, height: 510)

        Divider()
        VStack(alignment: .leading, spacing: 16) {
          Text(localized(MotionMessage.dsuOutput)).font(.headline)
          if let slot = server.assignments[pad.sharedKey] {
            if server.running {
              MotionTraceView(server: server, pad: pad).id(slot)
            } else {
              Text(localized(MotionMessage.clickStartToSendMotion))
            }
            Divider()
            Text(localized(MotionMessage.enableCemuhookInTheEmulatorAndUse)).foregroundStyle(
              .secondary)
            Text(MotionLabel.address(server.port, slot)).monospacedDigit()
              .textSelection(.enabled)
          } else if let free = (0..<4).first(where: { !server.assignments.values.contains($0) }) {
            Text(localized(MotionMessage.openUnassignedUnderControllerSlotOrUse))
            Button(localized(MotionMessage.assignSlot, free)) {
              server.assign(pad.sharedKey, index: free)
            }.buttonStyle(.borderedProminent)
          } else {
            Text(localized(MotionMessage.allFourSlotsAreTakenFreeOne))
          }
        }.frame(width: 350)
      }
    }.padding(20).frame(width: 860, height: 620)
  }
}
