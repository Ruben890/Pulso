#!/bin/zsh
set -euo pipefail
zip=${1:?Falta el ZIP de desarrollo}
[[ -f $zip && $zip == *-development.zip ]]
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir "$tmp/image"
ditto -x -k "$zip" "$tmp/image"
app="$tmp/image/Pulso.app"
codesign --verify --deep --strict "$app"
ln -s /Applications "$tmp/image/Applications"
dmg="$zip:r.dmg"
hdiutil create -quiet -srcfolder "$tmp/image" -volname Pulso -format UDZO "$dmg"
hdiutil verify -quiet "$dmg"
(cd "${dmg:h}" && shasum -a 256 "${dmg:t}" > "${dmg:t}.sha256")
