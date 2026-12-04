#!/usr/bin/env bash
# Linux twin of ssh-setup.ps1: get an SSH key pair onto a fresh box.
#
#   bash dev-environment-vdi/linux/ssh-setup.sh                 # generate a new ed25519 pair if none exists
#   bash dev-environment-vdi/linux/ssh-setup.sh --import FILE   # import a private key you already have
#   cat some/key | bash dev-environment-vdi/linux/ssh-setup.sh --import -
#
# Never overwrites an existing ~/.ssh/id_ed25519 (use --force to replace it).
# After it prints the public key, add that to GitHub/Bitbucket (or wherever it
# needs to go). The SSH config file is yours to keep: drop yours at ~/.ssh/config.
set -uo pipefail

SSH_DIR="$HOME/.ssh"
KEY="$SSH_DIR/id_ed25519"
PUB="$KEY.pub"
force=0
import_from=""
while [ $# -gt 0 ]; do
  case "$1" in
    --force) force=1 ;;
    --import) shift; import_from="${1:-}" ;;
    *) echo "unknown flag: $1 (see header comment)"; exit 1 ;;
  esac
  shift
done

mkdir -p "$SSH_DIR"
chmod 700 "$SSH_DIR"

if [ -n "$import_from" ]; then
  if [ "$import_from" = "-" ]; then
    content="$(cat)"
  else
    [ -f "$import_from" ] || { echo "no such file: $import_from"; exit 1; }
    content="$(cat "$import_from")"
  fi
  if ! grep -q "PRIVATE KEY" <<<"$content"; then
    echo "refusing: input did not look like a private key (no 'PRIVATE KEY' marker)."
    exit 1
  fi
  if [ -f "$KEY" ] && [ $force -ne 1 ]; then
    echo "refusing: $KEY already exists. Move it away or pass --force."
    exit 1
  fi
  printf '%s\n' "$(printf '%s' "$content" | tr -d '\r')" > "$KEY"
  chmod 600 "$KEY"
  ssh-keygen -y -f "$KEY" > "$PUB"
  echo "imported private key -> $KEY"
elif [ -f "$KEY" ]; then
  echo "existing key found, leaving it alone."
else
  ssh-keygen -t ed25519 -N "" -C "marius.dinita-ext@$(hostname)" -f "$KEY" >/dev/null
  echo "generated new key pair -> $KEY"
fi

echo
echo "public key (add this to GitHub/Bitbucket):"
cat "$PUB"
echo
echo "to use an existing SSH config, put it at $SSH_DIR/config (chmod 600)."
