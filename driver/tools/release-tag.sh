#!/bin/bash
set -euo pipefail
tag=${1:?Falta la etiqueta}
app=${2:?Falta la aplicación}
version=$(plutil -extract CFBundleShortVersionString raw -o - "$app/Contents/Info.plist")
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && "$tag" == "v$version" ]] || {
  echo "La etiqueta debe ser v$version" >&2
  exit 1
}
git merge-base --is-ancestor HEAD refs/remotes/origin/main || {
  echo 'El commit debe estar integrado en main.' >&2
  exit 1
}
