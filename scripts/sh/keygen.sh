#!/usr/bin/env bash
set -euo pipefail

# Order: create, back up the files, unpair, import, re-pair, cleanup

dir="$HOME/yubikey-backup"
key="$dir/9d-key.pem"
cert="$dir/9d-cert.pem"
name="Brian Kenkel"

# Ask before doing something that can't be undone
confirm() {
  local answer
  read -r -p "$1 [y/N] " answer
  [[ "$answer" == [yY] ]] || { echo "Cancelled." >&2; exit 1; }
}

# Make an encrypted private key and a self-signed certificate
create() {
  if [[ -e "$key" || -e "$cert" ]]; then
    echo "Files already exist in $dir; not overwriting." >&2
    exit 1
  fi
  umask 077
  mkdir -p "$dir"
  trap 'rm -f -- "$key" "$cert"' EXIT   # remove partial files if this fails
  openssl genpkey -algorithm EC -aes256 -out "$key" \
    -pkeyopt ec_paramgen_curve:P-256 -pkeyopt ec_param_enc:named_curve
  openssl req -new -x509 -key "$key" -sha256 -days 3650 \
    -subj "/CN=$name" -out "$cert"
  trap - EXIT
  echo "Created both files in $dir. Back them up before importing."
}

# Unpair every smart card from your Mac account, including this YubiKey
unpair() {
  sc_auth unpair -u "$(whoami)"
}

# Load both files into slot 9d, replacing what's there
import() {
  [[ -f "$key" && -f "$cert" ]] || { echo "Run create first." >&2; exit 1; }
  confirm "Permanently replace the key in slot 9d?"
  ykman piv keys import 9d "$key"
  ykman piv certificates import --verify 9d "$cert"
  echo "Done. Unplug the YubiKey, plug it back in, and pair it."
}

# Delete the local copies
cleanup() {
  confirm "Have you opened your backup and checked it works?"
  rm -f -- "$key" "$cert"
  rmdir -- "$dir" 2>/dev/null || echo "Left $dir in place; it isn't empty."
}

case "${1:-}" in
  create | unpair | import | cleanup) "$1" ;;
  *) echo "Usage: $0 {create|unpair|import|cleanup}" >&2; exit 2 ;;
esac
