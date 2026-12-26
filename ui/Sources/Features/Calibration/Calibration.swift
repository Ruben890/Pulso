import SwiftUI

enum Method: String, CaseIterable {
  case auto = "Automática"
  case manual = "Manual"
}

struct Calibration: View {
  @EnvironmentObject var hub: Hub
  @Binding var draft: Settings
  @Binding var saved: Bool
  @State private var method = Method.auto
  @State private var left: Settings?
  @State private var started: Date?
  @State private var notice = ""
  var stick: Stick { left == nil ? .left : .right }

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 14) {
        Text(localized("Calibración")).font(.title2.bold())
        Picker(localized("Método"), selection: $method) {
          ForEach(Method.allCases, id: \.self) { Text(localized($0.rawValue)) }
        }.labelsHidden().pickerStyle(.segmented).disabled(hub.saving).onChange(of: method) {
          left = nil
          notice = ""
        }
        if method == .auto {
          Text(
            localized("Deja los sticks en reposo. Pulso medirá y guardará las dos zonas muertas."))
          Button(
            hub.calibrated ? localized("Volver a medir el centro") : localized("Medir el centro")
          ) {
            Task {
              notice = ""
              saved = false
              notice = await hub.calibrate()
              if notice.isEmpty {
                draft = hub.settings
                saved = true
              }
            }
          }.frame(maxWidth: .infinity, alignment: .leading).disabled(
            hub.saving || !hub.canEdit || (hub.service != nil && !hub.pad.isBluetooth)
              || draft != hub.settings)
          if hub.saving {
            ProgressView(localized("Midiendo el centro…"))
          } else if !notice.isEmpty {
            VStack(alignment: .leading, spacing: 5) {
              Label(notice, systemImage: "exclamationmark.triangle").foregroundStyle(.orange)
              Text(
                hub.calibrated
                  ? localized("Se conserva la calibración anterior.")
                  : localized("Se conservan los ajustes anteriores.")
              ).foregroundStyle(.secondary)
            }.fixedSize(horizontal: false, vertical: true)
          }
        } else {
          Label(
            left == nil ? localized("1 de 2 · Izquierdo") : localized("2 de 2 · Derecho"),
            systemImage: "arrow.triangle.2.circlepath"
          ).font(.headline)
          Text(
            localized("Mueve solo el stick ") + stick.name
              + localized(
                " en círculos amplios durante 8 segundos. Recorre todo el borde varias veces."))
          if let started {
            ProgressView(timerInterval: started...started.addingTimeInterval(8), countsDown: false)
          } else {
            Button(localized("Medir ") + stick.name) { Task { await measure() } }.disabled(
              !hub.canEdit || (hub.service != nil && !hub.pad.isBluetooth))
          }
          if !notice.isEmpty { Text(notice).foregroundStyle(.secondary) }
          if left != nil && !hub.saving {
            Button(localized("Reiniciar recorrido")) {
              left = nil
              notice = ""
            }
          }
        }
        Divider()
        HStack {
          Text(localized("Zonas muertas")).font(.headline)
          HelpIcon(.deadzone)
        }
        ForEach(Stick.allCases, id: \.self) { s in
          let i = s.rawValue
          Text(s.name.capitalized + " · \(draft.percent[i]) %")
          Slider(
            value: Binding(
              get: { Double(draft.percent[i]) },
              set: {
                draft.percent[i] = Int($0)
                saved = false
              }), in: 0...35, step: 1
          ).disabled(hub.saving || left != nil)
        }
      }
    }
  }

  func measure() async {
    guard hub.canEdit, hub.pad.isBluetooth || hub.service == nil else { return }
    hub.lab.stop()
    hub.saving = true
    saved = false
    started = Date()
    notice = ""
    defer {
      hub.saving = false
      started = nil
    }
    do {
      let copy = try await hub.measureCircle(stick, from: left ?? draft)
      if left == nil {
        left = copy
        notice = localized("Recorrido izquierdo completo. Continúa con el derecho.")
      } else {
        draft = copy
        left = nil
        notice = localized("Ambos recorridos completos. Pulsa Guardar cambios para aplicarlos.")
      }
    } catch is CalibrationError {
      notice =
        localized("Recorrido incompleto. Gira solo el stick ") + stick.name
        + localized(" hasta los extremos y repite.")
    } catch { notice = localized("No se pudo acceder al mando. Comprueba la conexión.") }
  }
}
