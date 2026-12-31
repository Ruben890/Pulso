#!/bin/bash
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
status=0
while IFS= read -r -d '' file; do
  [[ -f "$file" ]] || continue
  case "$file" in
    driver/tests/*|ui/Tests/*|shared/tests/*) continue ;;
    */fixtures/*|*/Fixtures/*|*_test.*|*_tests.*|*/test.cpp|*/test.mm|*/test.swift|*Test.swift|*Tests.swift|*Test.cpp|*Tests.cpp|*.test.*|*.spec.*)
      printf 'Test outside a test directory: %s\n' "$file" >&2
      status=1
      ;;
  esac
done < <(git ls-files --cached --others --exclude-standard -z)
exit "$status"
