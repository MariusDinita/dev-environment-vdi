#!/usr/bin/env bash
# Restore herdr config + plugins on a fresh Linux box.
#
#   bash dev-environment-vdi/linux/setup-herdr.sh
#
# What it does:
#   1. Copies linux/herdr/config.toml into ~/.config/herdr/config.toml
#      (backs up an existing config first).
#   2. Installs the two GitHub plugins the keybinds rely on:
#      herdr-file-viewer (smarzban/herdr-file-viewer) and annotate (plannotator/herdr-annotate).
#   3. Runs 'herdr config check' and reloads the server config if the server is up.
#
# Needs herdr on PATH (herdr.dev). The plugin step needs git + internet.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if ! command -v herdr >/dev/null 2>&1; then
  echo "herdr not found on PATH. Install it first (see herdr.dev), then re-run."
  exit 1
fi

CFG_DIR="$HOME/.config/herdr"
mkdir -p "$CFG_DIR"
if [ -f "$CFG_DIR/config.toml" ]; then
  bak="$CFG_DIR/config.toml.bak.$(date +%Y%m%d-%H%M%S)"
  cp "$CFG_DIR/config.toml" "$bak"
  echo "backed up existing config -> $bak"
fi
cp "$DIR/herdr/config.toml" "$CFG_DIR/config.toml"
echo "restored $CFG_DIR/config.toml"

for plugin in smarzban/herdr-file-viewer plannotator/herdr-annotate; do
  echo "installing plugin $plugin ..."
  herdr plugin install -y "$plugin" || echo "  (failed, retry later with: herdr plugin install -y $plugin)"
done

echo
herdr config check 2>&1 || true
herdr server reload-config 2>/dev/null && echo "server config reloaded" || echo "(no running herdr server to reload, or reload failed)"

echo
echo "done. If a herdr server is running, reconnect or restart it to pick up the plugins."
