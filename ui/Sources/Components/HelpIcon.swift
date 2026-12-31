import SwiftUI

struct HelpIcon: View {
  let topic: HelpTopic
  @State private var open = false

  init(_ topic: HelpTopic) { self.topic = topic }

  var body: some View {
    Button {
      open.toggle()
    } label: {
      Image(systemName: SystemSymbol.infoCircle.rawValue).foregroundStyle(.secondary).frame(
        width: 20, height: 20)
    }.buttonStyle(.plain).accessibilityLabel(
      localized(CommonMessage.aboutText) + topic.title
    ).help(topic.explanation)
      .popover(isPresented: $open) {
        VStack(alignment: .leading, spacing: 8) {
          Text(topic.title).font(.headline)
          Text(topic.explanation).font(.body).fixedSize(horizontal: false, vertical: true)
        }.padding(16).frame(width: 310)
      }
  }
}
