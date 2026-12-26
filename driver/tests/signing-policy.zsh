#!/bin/zsh
set -euo pipefail
source "${0:A:h:h}/tools/signing-policy.zsh"

bundle=local.udc.controlleradapter
valid=(2099-01-01T00:00:00Z TEST TEST "$bundle" "TEST.$bundle" "TEST.$bundle" true true)
validate_signing_policy "${valid[@]}"

expect_failure() {
  local -a fields=("${valid[@]}")
  local result=0
  fields[$1]=$2
  validate_signing_policy "${fields[@]}" 2>/dev/null || result=$?
  [[ $result == "$3" ]] || exit 1
}

expect_failure 1 2020-01-01T00:00:00Z 4
expect_failure 1 2099-02-30T00:00:00Z 4
expect_failure 1 invalid 4
for index in 2 3 4 5 6; do
  expect_failure "$index" mismatch 3
done
expect_failure 7 false 3
expect_failure 8 false 3
