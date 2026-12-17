#!/usr/bin/env sh

# Script "Ubuntu SRV Pre" configures an Ubuntu server prior to running automated configuration on it

set -eu

if [ "$(id -u)" -ne 0 ]; then
  echo "Run as root: sudo $0" >&2
  exit 1
fi

TARGET_USER="${SUDO_USER:?Run this script via sudo from your user account, not as root directly}"

# --- passwordless sudo for the invoking user ---
echo "INFO || Passwordless SUDO | Starting..."

mkdir -p /etc/sudoers.d

SUDOERS_FILE="/etc/sudoers.d/$(printf '%s' "$TARGET_USER" | tr '.' '_')-nopasswd"
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

printf '%s ALL=(ALL:ALL) NOPASSWD: ALL\n' "$TARGET_USER" > "$tmp"
visudo -cf "$tmp" >/dev/null
install -m 0440 -o root -g root "$tmp" "$SUDOERS_FILE"

echo "SUCCESS || Passwordless SUDO | Complete"

# --- system updates ---
echo "INFO || APT | Repos | Update | Starting..."
export DEBIAN_FRONTEND=noninteractive
apt-get update
echo "SUCCESS || APT | Repos | Update | Complete"

echo "INFO || APT | Packages | Upgrade | Starting..."
apt-get upgrade -y
echo "SUCCESS || APT | Packages | Upgraded | Complete"