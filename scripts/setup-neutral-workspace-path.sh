#!/usr/bin/env bash
# Paths for Dawn that avoid your Mac account name in VS Code title bars and file tabs.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PREFERRED="/usr/local/studio/webhook-fixture"
FALLBACK="${HOME}/Studio/webhook-fixture"

link_repo() {
  local dir="$1" link="$2"
  mkdir -p "$dir"
  if [[ -e "$link" && ! -L "$link" ]]; then
    echo "Refusing to overwrite non-symlink $link"
    exit 1
  fi
  ln -sfn "$ROOT" "$link"
  echo "Symlink: $link -> $ROOT"
}

if [[ -d /usr/local/studio ]] || sudo -n true 2>/dev/null; then
  if [[ ! -d /usr/local/studio ]]; then
    echo "Creating /usr/local/studio (enter Mac password if prompted)..."
    sudo mkdir -p /usr/local/studio
    sudo chown "$(whoami)" /usr/local/studio
  fi
  link_repo /usr/local/studio "$PREFERRED"
  OPEN_PATH="$PREFERRED"
else
  echo "No sudo — using fallback under ~/Studio (Open dialog sidebar may still show account name)."
  link_repo "${HOME}/Studio" "$FALLBACK"
  OPEN_PATH="$FALLBACK"
fi

echo ""
echo "=== Use this path for Dawn (best PII) ==="
echo "  code $OPEN_PATH"
echo ""
echo "VS Code before recording:"
echo "  File → Open Recent → Clear Recently Opened"
echo "  Then File → Open Folder → press Cmd+Shift+G → paste:"
echo "  $OPEN_PATH"
echo "  (Do not browse the sidebar that shows your home folder name on camera.)"
echo ""
echo "While recording: never use File → Open; use Explorer + Cmd+P only."