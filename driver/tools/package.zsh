#!/bin/zsh
set -euo pipefail
umask 077
mode=${1:?choose development or distribution}
app=${2:?path to Pulso.app}
[[ "${app:t}" == Pulso.app ]]
plist="$app/Contents/Info.plist"
version=$(plutil -extract CFBundleShortVersionString raw -o - "$plist")
build=$(plutil -extract CFBundleVersion raw -o - "$plist")
[[ "$version" =~ '^[0-9]+\.[0-9]+\.[0-9]+$' && "$build" =~ '^[0-9]+$' ]]
codesign --verify --strict --deep "$app"
zsh driver/tools/check-bundle.zsh "$app"
architectures=$(lipo -archs "$app/Contents/MacOS/Pulso")
case "$architectures" in
  arm64|x86_64) target=$architectures ;;
  "arm64 x86_64"|"x86_64 arm64") target=universal ;;
  *) exit 3 ;;
esac
case "$mode" in
  development) ;;
  distribution)
    details=$(codesign -dv --verbose=4 "$app" 2>&1)
    [[ "$details" == *"Authority=Developer ID Application:"* && "$details" == *"(runtime)"* ]]
    zsh driver/tools/check-signing.zsh "$app/Contents/Helpers/ControllerAdapter.app"
    xcrun stapler validate "$app"
    spctl --assess --type execute --verbose "$app"
    ;;
  *) exit 2 ;;
esac
for binary in "$app"/Contents/**/*(.); do
  if [[ $(file -b "$binary") == *Mach-O* ]]; then
    for cpu in ${=architectures}; do
      lipo -verify_arch "$cpu" "$binary"
    done
    deps=$(otool -L "$binary")
    if print -r -- "$deps" | grep -E '^[[:space:]]+/(opt/|usr/local/|Users/|private/)'; then
      echo "External dependency in ${binary:t}" >&2
      exit 3
    fi
  fi
done
mkdir -p build/packages
out=$(mktemp -d build/packages/run.XXXXXX)
name="Pulso-$version-$build-$target-$mode"
ditto -c -k --keepParent "$app" "$out/$name.zip"
verify=$(mktemp -d)
trap 'rm -rf -- "$verify"' EXIT
ditto -x -k "$out/$name.zip" "$verify"
codesign --verify --strict --deep "$verify/Pulso.app"
zsh driver/tools/check-bundle.zsh "$verify/Pulso.app"
"$verify/Pulso.app/Contents/MacOS/controllerctl" profiles validate >/dev/null
(cd "$out" && shasum -a 256 "$name.zip" > "$name.zip.sha256" && shasum -a 256 -c "$name.zip.sha256")
print -r -- "$out/$name.zip"
