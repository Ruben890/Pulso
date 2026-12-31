enum AuthorizationState: String {
  case checking = "ui.preferences.checkingSignature"
  case allowed = "ui.preferences.authorizedSignature"
  case missing = "ui.preferences.localSignatureWithoutHidPermission"
  case failure = "ui.preferences.couldNotVerifyService"
}
