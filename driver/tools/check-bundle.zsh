#!/bin/zsh
set -euo pipefail
contents=${1:?Expected Pulso.app}/Contents
manifest="$contents/Resources/sbom.cdx.json"
field() {
  plutil -extract "$1" raw -o - "$manifest"
}

verify_library() {
  local index=$1 name=$2 library=$3 digest
  [[ "$(field components.$index.name)" == "$name" ]] || return 1
  [[ "$(field components.$index.hashes.0.alg)" == SHA-256 ]] || return 1
  digest=$(shasum -a 256 "$library" | awk '{print $1}')
  [[ "$(field components.$index.hashes.0.content)" == "$digest" ]] || {
    print -u2 "SBOM mismatch for $name"
    return 1
  }
}

[[ "$(field bomFormat)" == CycloneDX ]]
[[ "$(field metadata.component.version)" == "$(plutil -extract CFBundleShortVersionString raw -o - "$contents/Info.plist")" ]]
verify_library 2 PulsoSDL3 "$contents/Frameworks/PulsoSDL3.dylib"
verify_library 3 PulsoUSB "$contents/Resources/usb-adapter/lib/libusb-1.0.dylib"
for license in LICENSE THIRD_PARTY_NOTICES.md SDL3-LICENSE.txt libusb-COPYING.txt json-c-COPYING.txt; do
  [[ -s "$contents/Resources/$license" ]] || exit 3
done
