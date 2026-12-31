import SwiftUI

struct Preferences: View {
  @EnvironmentObject var hub: Hub
  @AppStorage(PreferenceKey.language) private var language = AppLanguage.system
  var body: some View {
    Form {
      Section {
        LoginSettings(item: hub.loginItem)
        Picker(localized(PreferencesMessage.language), selection: $language) {
          Text(localized(PreferencesMessage.system)).tag(AppLanguage.system)
          Text(LanguageName.spanish).tag(AppLanguage.spanish)
          Text(LanguageName.english).tag(AppLanguage.english)
        }
      }
      Section(localized(PreferencesMessage.adapter)) {
        if hub.active {
          LabeledContent(hub.pad.title, value: hub.output)
        }
        Toggle(localized(PreferencesMessage.backgroundDetection), isOn: $hub.enabled)
        LabeledContent(
          localized(PreferencesMessage.systemHid),
          value: localized(hub.authorization.rawValue))
        HStack {
          HelpIcon(.hid)
          Toggle(
            localized(PreferencesMessage.hidService),
            isOn: Binding(
              get: { hub.service != nil },
              set: {
                AppPreferences.standard.hid = $0
                if $0 { hub.start() } else { hub.stop() }
              })
          ).disabled(!hub.authorized || !hub.enabled)
        }
        if hub.authorization == .missing {
          Text(
            localized(
              PreferencesMessage.aLocalSignatureLetsYouRunPulso
            )
          ).foregroundStyle(.secondary)
          Link(
            localized(PreferencesMessage.appleVirtualHidEntitlement),
            destination: AppIdentity.entitlementDocumentation)
        }
        HStack {
          Button(localized(PreferencesMessage.checkAgain)) {
            Task { await hub.verify() }
          }.disabled(hub.checkingSignature)
          Spacer()
          if hub.checkingSignature {
            ProgressView().controlSize(.small)
            Text(localized(AuthorizationState.checking.rawValue))
          } else if let date = hub.signatureCheckedAt {
            Text(localized(PreferencesMessage.lastChecked))
            Text(date, format: .dateTime.hour().minute().second()).monospacedDigit()
          }
        }.foregroundStyle(.secondary)

      }
      Section(localized(PreferencesMessage.compatibility)) {
        HStack {
          HelpIcon(.launcher)
          Toggle(
            localized(CommonMessage.perAppControl),
            isOn: Binding(get: { hub.temporaryActive }, set: { hub.temporary = $0 })
          ).disabled(hub.virtualActive)
        }
        Text(
          localized(
            PreferencesMessage.onByDefaultWhenTheVirtualController
          )
        ).foregroundStyle(.secondary)
        if hub.temporaryActive { AppList(apps: hub.apps) }
      }
      DiagnosticExportSection()
      DebugSettings(debug: hub.lab.debug)
      Section(AppIdentity.name) {
        LabeledContent(localized(PreferencesMessage.version), value: AppIdentity.versionDescription)
      }
      Section(localized(PreferencesMessage.selectedController)) {
        LabeledContent(localized(PreferencesMessage.device), value: hub.pad.title)
        LabeledContent(localized(PreferencesMessage.connection), value: hub.status)
        LabeledContent(localized(PreferencesMessage.profile), value: hub.profileStatus)
        LabeledContent(localized(PreferencesMessage.macosOutput), value: hub.output)
      }
    }.formStyle(.grouped)
  }
}
