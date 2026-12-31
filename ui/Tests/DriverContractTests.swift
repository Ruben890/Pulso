func driverContractTests() {
  precondition(DriverCommand.scan == ["devices", "--json", "--identified", "--bluetooth"])
  precondition(DriverCommand.remembered == ["paired", "--json", "--all"])
  precondition(DriverCommand.motion(.full, "42") == ["bluetooth", "switch-full", "42"])
  precondition(DriverCommand.motion(.enable, "42") == ["bluetooth", "motion-on", "42"])
  precondition(DriverCommand.motion(.disable, "42") == ["bluetooth", "motion-off", "42"])
  precondition(DriverCommand.usbPulse(["1"], "42") == ["usb-pulse", "1", "--device", "42"])
  precondition(DriverCommand.nativeLab("42") == ["native", "lab", "42"])
  precondition(DriverCommand.share("42") == ["share", "--device", "42"])
}
