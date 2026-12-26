#!/bin/zsh
set -eu
umask 077
app=${1:-"$HOME/Applications/Pulso.app/Contents/Helpers/ControllerAdapter.app"}
key=com.apple.developer.hid.virtual.device
profile="$app/Contents/embedded.provisionprofile"
tmp=$(mktemp -d)
trap 'rm -f "$tmp/profile" "$tmp/signed"; rmdir "$tmp"' EXIT

/usr/bin/codesign --verify --strict "$app"
/usr/bin/codesign -dv "$app" 2>&1 | grep -E '^(Identifier|Signature|TeamIdentifier|Authority|Runtime Version)='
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
echo "Expiration = $(read_profile ExpirationDate)"
[[ "$identifier" == "$team.local.udc.controlleradapter" && "$allowed" == true && "$signed" == true ]] || exit 3
echo "Profile and signature declare HID. Check runtime separately with controller-adapter --check."
