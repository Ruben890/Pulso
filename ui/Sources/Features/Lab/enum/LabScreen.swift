enum LabScreen {
  case controls, gyroscope, dsu

  var title: String {
    switch self {
    case .controls: localized(LabMessage.pulsoLab)
    case .gyroscope: "Pulso · " + localized(CommonMessage.gyroscope)
    case .dsu: "Pulso · DSU"
    }
  }
}
