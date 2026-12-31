#!/bin/bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

if find driver/src/domain ui/Sources/Domain -iname '*dto*' | grep -Ei '(/dtos?(/|$)|dto\.)'; then
  echo "DTOs belong outside the domain" >&2
  exit 1
fi

if grep -REn '(^|[^[:alnum:]_])[[:alnum:]_]+DTO([^[:alnum:]_]|$)' ui/Sources/Domain; then
  echo "Domain models cannot depend on DTOs" >&2
  exit 1
else
  test "$?" -eq 1
fi

if grep -REn '(^|[^[:alnum:]_])(JSONDecoder|JSONEncoder|JSONSerialization|Codable|Decodable|Encodable|CodingKey|UserDefaults|FileHandle|FileManager|Bundle)([^[:alnum:]_]|$)' ui/Sources/Domain ui/Sources/Application; then
  echo "Move storage and serialization to infrastructure" >&2
  exit 1
else
  test "$?" -eq 1
fi

swiftc -typecheck -whole-module-optimization -module-cache-path build/swift-cache \
  ui/Sources/Domain/*.swift ui/Sources/Domain/enum/*.swift ui/shared/enum/Shortcut{Action,Trigger}.swift \
  ui/shared/const/{ProfilePath,BundlePath}.swift

swiftc -typecheck -whole-module-optimization -module-cache-path build/swift-cache \
  ui/Sources/Domain/*.swift ui/Sources/Domain/enum/*.swift ui/Sources/Application/*.swift \
  ui/shared/enum/Shortcut{Action,Trigger}.swift ui/shared/enum/LaunchOption.swift \
  ui/shared/const/{ProfilePath,BundlePath,DriverProtocol}.swift

while IFS= read -r -d '' file; do
  [[ -f "$file" && "$file" != */enum/* ]] || continue
  if grep -nE '^[[:space:]]*((public|internal|private|fileprivate|indirect) +)*enum[[:space:]]' "$file"; then
    echo "Enum outside enum directory: $file" >&2
    exit 1
  fi
done < <(git ls-files --cached --others --exclude-standard -z -- '*.swift' '*.cpp' '*.hpp' '*.mm' '*.h')

if grep -REn '^[[:space:]]*#[[:space:]]*include.*(infrastructure/|presentation/|json-c/|libusb|IOKit/|Security/)' driver/src/features; then
  echo "Feature contracts cannot include platform or adapter implementations" >&2
  exit 1
else
  test "$?" -eq 1
fi

if grep -REn '(^|[^[:alnum:]_])(UserDefaults|JSONDecoder|JSONEncoder|JSONSerialization|FileManager|FileHandle|Process)([^[:alnum:]_]|$)|\.write\(to:' ui/Sources/App ui/Sources/Features; then
  echo "Access storage and child processes through infrastructure adapters" >&2
  exit 1
else
  test "$?" -eq 1
fi
