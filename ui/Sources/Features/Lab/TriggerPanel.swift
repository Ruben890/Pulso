import SwiftUI

struct TriggerPanel: View {
  @EnvironmentObject var hub: Hub
  @Environment(\.dismiss) private var dismiss
  @ObservedObject var lab: LabSession
  @State var values: [Int]

  var body: some View {
    VStack(alignment: .leading, spacing: 18) {
      HStack {
        Text(localized("Sensibilidad de gatillos")).font(.title.bold())
        HelpIcon(.triggers)
      }
      Text(
        localized("Aprieta cada gatillo para comparar la lectura física y la respuesta propuesta.")
      )
      .foregroundStyle(.secondary)
      HStack(spacing: 16) {
        ForEach(0..<2, id: \.self) { i in
          TriggerCard(
            index: i, raw: lab.sample?.triggers[i] ?? 0, left: lab.sample?.triggers[0] ?? 0,
            values: $values)
        }
      }
      Stepper(
        localized(
          "Compensación del izquierdo sobre el derecho · %ld %%", values.count == 7 ? values[6] : 0),
        value: Binding(
          get: { values.count == 7 ? values[6] : 0 },
          set: { values = Array(values.prefix(6)) + [$0] }), in: 0...40)
      Text(
        localized(
          "Usa 0 % si no hay cruce. Con el izquierdo a fondo, la compensación puede ignorar una presión suave del derecho."
        )
      ).font(.caption).foregroundStyle(.secondary)
      HStack {
        Button(lab.actionTitle) {
          if lab.active { lab.stop() } else { lab.start(hub.pad) }
        }.disabled(!hub.active || hub.saving || lab.starting)
        if let failure = lab.failure {
          Text(failure).foregroundStyle(.orange).fixedSize(horizontal: false, vertical: true)
        } else if lab.active {
          Label(localized("Prueba en curso"), systemImage: "waveform").foregroundStyle(.green)
        } else if !lab.message.isEmpty {
          Text(lab.message).foregroundStyle(.secondary)
        }
      }
      if !hub.canEdit {
        Text(localized("El perfil actual solo permite previsualizar los ajustes."))
      }
      Notice()
      HStack {
        Button(localized("Restaurar ambos")) { values = TriggerCurve.standard }
        Spacer()
        Button(localized("Cancelar")) { dismiss() }.keyboardShortcut(.cancelAction)
        Button(localized("Guardar en el perfil")) {
          var settings = hub.settings
          settings.triggerCurve = values
          hub.save(settings)
          if hub.settings == settings { dismiss() }
        }.buttonStyle(.borderedProminent).disabled(!hub.canEdit)
      }
    }.padding(24).frame(width: 760)
  }
}

private struct TriggerCard: View {
  let index: Int
  let raw: Int
  let left: Int
  @Binding var values: [Int]
  var base: Int { index * 3 }

  var body: some View {
    let output = TriggerCurve.output(raw, index: index, values: values, left: left)
    GroupBox {
      VStack(alignment: .leading, spacing: 14) {
        Text(index == 0 ? localized("Izquierdo") : localized("Derecho")).font(.headline)
        HStack(spacing: 4) {
          ForEach(TriggerPreset.allCases, id: \.self) { preset in
            Button {
              values.replaceSubrange(base...base + 2, with: preset.values)
            } label: {
              Text(localized(preset.rawValue)).lineLimit(1).frame(maxWidth: .infinity)
            }.controlSize(.small).foregroundStyle(
              Array(values[base...base + 2]) == preset.values ? Color.mint : .primary)
          }
        }
        Canvas { context, size in
          var path = Path()
          for step in 0...100 {
            let sample = TriggerCurve.output(
              step * 1023 / 100, index: index, values: values, left: left)
            let point = CGPoint(
              x: Double(step) * size.width / 100, y: size.height * (1 - Double(sample) / 1023))
            if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
          }
          context.stroke(path, with: .color(.mint), lineWidth: 2)
          let point = CGRect(
            x: Double(raw) * size.width / 1023 - 5,
            y: size.height * (1 - Double(output) / 1023) - 5, width: 10, height: 10)
          context.fill(Path(ellipseIn: point), with: .color(.orange))
        }.frame(height: 90).padding(10).background(
          .quaternary, in: RoundedRectangle(cornerRadius: 10))
        Text(
          localized(
            "Entrada  %ld %%     →     Salida  %ld %%", raw * 100 / 1023, output * 100 / 1023)
        )
        .monospacedDigit()
        adjustment(localized("Zona muerta"), 0, 0...25)
        adjustment(localized("Recorrido hasta el máximo"), 1, 35...100)
        adjustment(localized("Sensibilidad"), 2, 0...200)
      }.padding(10)
    }
  }

  private func adjustment(_ label: String, _ index: Int, _ range: ClosedRange<Double>) -> some View
  {
    VStack(alignment: .leading) {
      Text(label + " · " + String(values[base + index]) + " %")
      Slider(
        value: Binding(
          get: { Double(values[base + index]) }, set: { values[base + index] = Int($0.rounded()) }),
        in: range)
    }
  }
}
