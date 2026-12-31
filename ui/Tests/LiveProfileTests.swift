func liveProfileTests() {
  precondition(LiveProfile.directoryPrefix == FixturePath.livePrefix)
  precondition(LiveProfile.settings == "settings")
  var values = ["PULSO_BLE_V1": "map", "PULSO_HAPTICS_V1": "power", "PULSO_STICK_V1": ""]
  precondition(LiveProfilePayload(environment: values)?.encoded == "map\npower\n\nEND")
  values["PULSO_HAPTICS_V1"] = ""
  precondition(LiveProfilePayload(environment: values) == nil)
  precondition(LiveProfilePayload(environment: [:]) == nil)
}
