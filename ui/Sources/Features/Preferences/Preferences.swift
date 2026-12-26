import SwiftUI

struct Preferences: View {
  @EnvironmentObject var hub: Hub
  @AppStorage("language") private var language = AppLanguage.system
  var body: some View {
    Form {
      Section {
        LoginSettings(item: hub.loginItem)
        Picker(localized("Idioma"), selection: $language) {
          Text(localized("Sistema")).tag(AppLanguage.system)
          Text("Español").tag(AppLanguage.spanish)
          Text("English").tag(AppLanguage.english)
        }
      }
      Section(localized("Adaptador")) {
        if hub.active {
          LabeledContent(hub.pad.title, value: hub.output)
        }
        Toggle(localized("Detección en segundo plano"), isOn: $hub.enabled)
        LabeledContent(
          localized("HID del sistema"),
          value: localized(hub.authorization.rawValue))
        HStack {
          HelpIcon(.hid)
          Toggle(
            localized("Servicio HID"),
            isOn: Binding(
              get: { hub.service != nil },
              set: {
                UserDefaults.standard.set($0, forKey: "hid")
                if $0 { hub.start() } else { hub.stop() }
              })
          ).disabled(!hub.authorized || !hub.enabled)
        }
        if hub.authorization == .missing {
          Text(
            localized(
              "La firma local permite abrir Pulso. Para que macOS presente el mando a otras apps, el servicio necesita una firma con el permiso HID virtual de Apple. El perfil y la calibración siguen guardados en este Mac."
            )
          ).foregroundStyle(.secondary)
          Link(
            localized("Permiso HID virtual de Apple"),
            destination: URL(
              string:
                "https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.developer.hid.virtual.device"
            )!)
        }
        HStack {
          Button(localized("Volver a comprobar")) {
            Task { await hub.verify() }
          }.disabled(hub.checkingSignature)
          Spacer()
          if hub.checkingSignature {
            ProgressView().controlSize(.small)
            Text(localized(AuthorizationState.checking.rawValue))
          } else if let date = hub.signatureCheckedAt {
            Text(localized("Última comprobación"))
            Text(date, format: .dateTime.hour().minute().second()).monospacedDigit()
          }
        }.foregroundStyle(.secondary)

      }
      Section(localized("Compatibilidad")) {
        HStack {
          HelpIcon(.launcher)
          Toggle(
            localized("Control por aplicación"),
            isOn: Binding(get: { hub.temporaryActive }, set: { hub.temporary = $0 })
          ).disabled(hub.virtualActive)
        }
        Text(
          localized(
            "Se activa por defecto cuando el control virtual está apagado. Si lo desactivas, Pulso recordará tu elección."
          )
        ).foregroundStyle(.secondary)
        if hub.temporaryActive { AppList(apps: hub.apps) }
      }
      DiagnosticExportSection()
      DebugSettings(debug: hub.lab.debug)
      Section("Pulso") {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "—"
        let build = info?["CFBundleVersion"] as? String ?? "—"
        LabeledContent(localized("Versión"), value: "\(version) (\(build))")
      }
      Section(localized("Mando seleccionado")) {
        LabeledContent(localized("Dispositivo"), value: hub.pad.title)
        LabeledContent(localized("Conexión"), value: hub.status)
        LabeledContent(localized("Perfil"), value: hub.profileStatus)
        LabeledContent(localized("Salida en macOS"), value: hub.output)
      }
    }.formStyle(.grouped)
  }
}
