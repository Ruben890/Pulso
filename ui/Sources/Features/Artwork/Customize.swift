import SwiftUI

struct Customize: View {
  let pad: Pad
  private let demo = LaunchOptions.current.sample
  @State private var angle = Angle.front

  private static let sample = Pad(
    id: AppIdentity.sampleID, vid: -1, pid: -1, approved: 0,
    product: localized(ArtworkMessage.testController),
    serial: nil, leftYToRightXPermille: nil, protocol: .gamepad)

  var body: some View {
    let device = demo ? Self.sample : pad
    HStack(spacing: 0) {
      VStack(spacing: 20) {
        HStack {
          Text(device.title).font(.title.bold()).lineLimit(1)
          Spacer()
          if !demo {
            Label(
              localized(ArtworkMessage.autoSave), systemImage: SystemSymbol.checkmarkCircle.rawValue
            )
            .foregroundStyle(.secondary)
          }
        }
        Picker(localized(CommonMessage.view), selection: $angle) {
          ForEach(Angle.allCases, id: \.self) { Text(localized($0.rawValue)) }
        }.labelsHidden().pickerStyle(.segmented).frame(maxWidth: 410)
        Art(device, angle: angle).id(angle).frame(maxWidth: .infinity, maxHeight: .infinity)
        Label(
          demo
            ? localized(ArtworkMessage.testProfileUsbDisconnected)
            : localized(ArtworkMessage.changesAreSavedOnlyForThisController),
          systemImage: demo
            ? SystemSymbol.testtube2.rawValue : SystemSymbol.checkmarkCircle.rawValue
        ).foregroundStyle(.secondary)
      }.padding(26)
      Divider()
      ScrollView {
        VStack(alignment: .leading, spacing: 14) {
          Text(localized(ArtworkMessage.customizeController)).font(.title2.bold())
          Text(localized(ArtworkMessage.imageText) + localized(angle.rawValue)).font(.headline)
          Art(device, editor: true, angle: angle)
        }.padding(20).frame(maxWidth: .infinity, alignment: .leading)
      }.frame(width: 350).background(.regularMaterial)
    }.id(device.id).frame(minWidth: 820, minHeight: 520)
  }
}
