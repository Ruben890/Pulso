# La firma y el perfil CMS deben verificarse antes de invocar esta política.
validate_signing_policy() {
  local expiration=$1 signer=$2 team=$3 bundle=$4 signed_id=$5 identifier=$6 allowed=$7 signed=$8
  local expires
  expires=$(/bin/date -ju -f '%Y-%m-%dT%H:%M:%SZ' "$expiration" +%s) || return 4
  [[ $(/bin/date -ur "$expires" '+%Y-%m-%dT%H:%M:%SZ') == "$expiration" ]] || return 4
  if (( expires <= $(/bin/date +%s) )); then
    echo "Expired profile" >&2
    return 4
  fi
  [[ -n "$team" && "$signer" == "$team" && "$bundle" == local.udc.controlleradapter ]] || return 3
  [[ "$signed_id" == "$identifier" && "$identifier" == "$team.$bundle" ]] || return 3
  [[ "$allowed" == true && "$signed" == true ]] || return 3
  return 0
}
