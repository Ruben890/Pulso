#!/bin/zsh
set -euo pipefail
brew_root=${1:?Homebrew prefix}
sdl_revision=${2:?SDL revision}
contents=${4:?App Contents directory}
usb_archive=${3:t}
usb_version=${usb_archive#libusb-}
usb_version=${usb_version%.tar.bz2}
version=$(plutil -extract CFBundleShortVersionString raw -o - ui/Info.plist)
[[ "$sdl_revision" =~ '^[0-9a-f]{40}$' && "$version" =~ '^[0-9]+\.[0-9]+\.[0-9]+$' ]]

component() {
  local name=$1 revision=$2 source=$3 digest
  [[ "$revision" =~ '^[0-9a-f.]+$' ]] || exit 2
  digest=$(shasum -a 256 "$source" | awk '{print $1}')
  [[ "$digest" =~ '^[0-9a-f]{64}$' ]] || exit 3
  printf '{"type":"library","name":"%s","version":"%s","hashes":[{"alg":"SHA-256","content":"%s"}]}' "$name" "$revision" "$digest"
}

pc_version() {
  awk '/^Version:/{print $2;exit}' "$brew_root/lib/pkgconfig/$1.pc"
}

printf '{"bomFormat":"CycloneDX","specVersion":"1.5","version":1,"metadata":{"component":{"type":"application","name":"Pulso","version":"%s"}},"components":[' "$version"
component libusb "$(pc_version libusb-1.0)" "$brew_root/lib/libusb-1.0.a"
printf ','
component json-c "$(pc_version json-c)" "$brew_root/lib/libjson-c.a"
printf ','
component PulsoSDL3 "$sdl_revision" "$contents/Frameworks/PulsoSDL3.dylib"
printf ','
component PulsoUSB "$usb_version" "$contents/Resources/usb-adapter/lib/libusb-1.0.dylib"
printf ']}\n'
