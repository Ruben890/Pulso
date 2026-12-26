#!/bin/zsh
set -euo pipefail
umask 077
app=${1:-"$HOME/Applications/Pulso.app/Contents/Helpers/ControllerAdapter.app"}
key=com.apple.developer.hid.virtual.device
profile="$app/Contents/embedded.provisionprofile"
tmp=$(mktemp -d)
trap 'rm -f "$tmp/profile" "$tmp/signed"; rmdir "$tmp"' EXIT

/usr/bin/codesign --verify --strict "$app"
details=$(/usr/bin/codesign -dv --verbose=4 "$app" 2>&1)
bundle=$(print -r -- "$details" | sed -n 's/^Identifier=//p')
signer=$(print -r -- "$details" | sed -n 's/^TeamIdentifier=//p')
print -r -- "$details" | grep -E '^(Identifier|Signature|TeamIdentifier|Authority|Runtime Version)='
/usr/bin/codesign -d --entitlements "$tmp/signed" "$app" 2>/dev/null || true
signed=false
if [[ -s "$tmp/signed" ]]; then
  signed=$(/usr/libexec/PlistBuddy -c "Print :$key" "$tmp/signed" 2>/dev/null || echo false)
fi
echo "Signed HID permission = $signed"
if [[ ! -f "$profile" ]]; then
  echo "No embedded provisioning profile"
  exit 2
fi
/usr/bin/security cms -D -i "$profile" -o "$tmp/profile"
read_profile() {
  /usr/libexec/PlistBuddy -c "Print :$1" "$tmp/profile"
}

identifier=$(read_profile 'Entitlements:com.apple.application-identifier')
team=$(read_profile 'TeamIdentifier:0')
allowed=$(read_profile "Entitlements:$key" 2>/dev/null || echo false)
echo "Profile HID permission = $allowed"
expiration=$(/usr/bin/plutil -extract ExpirationDate raw -o - "$tmp/profile")
echo "Expiration = $expiration"
expires=$(/bin/date -ju -f '%Y-%m-%dT%H:%M:%SZ' "$expiration" +%s)
if (( expires <= $(/bin/date +%s) )); then
  echo "Expired profile" >&2
  exit 4
fi
[[ -n "$team" && "$signer" == "$team" && "$bundle" == local.udc.controlleradapter ]] || exit 3
signedID=$(/usr/libexec/PlistBuddy -c 'Print :com.apple.application-identifier' "$tmp/signed")
[[ "$signedID" == "$identifier" ]] || exit 3
[[ "$identifier" == "$team.local.udc.controlleradapter" && "$allowed" == true && "$signed" == true ]] || exit 3
echo "Profile and signature declare HID. Check runtime separately with controller-adapter --check."
