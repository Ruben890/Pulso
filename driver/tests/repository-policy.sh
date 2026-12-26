#!/bin/bash
set -euo pipefail
root=$(git rev-parse --show-toplevel)
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT

reject() {
  if "$@"; then
    echo "Se esperaba rechazo de $1" >&2
    exit 1
  fi
}

git init -q --bare "$temp/remote.git"
git init -q -b feature/check "$temp/work"
cd "$temp/work"
git config user.name Pulso
git config user.email tests@example.invalid
git config commit.gpgsign false
git config core.hooksPath "$root/.githooks"
git remote add origin "$temp/remote.git"
git commit -qm base --allow-empty
git push -q origin HEAD
for branch in main master; do
  git checkout -qb "$branch"
  reject git commit -qm forbidden --allow-empty
  git checkout -q feature/check
  reject git push -q origin "HEAD:refs/heads/$branch"
done
git update-ref refs/remotes/origin/main HEAD
mkdir -p Pulso.app/Contents
cp "$root/ui/Info.plist" Pulso.app/Contents/
version=$(plutil -extract CFBundleShortVersionString raw -o - Pulso.app/Contents/Info.plist)
validator="$root/driver/tools/release-tag.sh"
bash "$validator" "v$version" Pulso.app
reject bash "$validator" "v$version-rc" Pulso.app
reject bash "$validator" "v0.0.0" Pulso.app
git commit -qm unmerged --allow-empty
reject bash "$validator" "v$version" Pulso.app
echo 'Políticas locales y etiquetas verificadas'
