#!/bin/bash
# Legt beim Containerstart fehlende Start-Configs an (nie ueberschreiben) und startet opencode.
# Noetig, weil /home/opencode und /work Bind-Mounts sind und Image-Inhalt dort verdecken.
set -eu

SEED=/usr/share/opencode-docker
GLOBAL_DIR="$HOME/.config/opencode"
WORK_DIR="${OPENCODE_SEED_WORK:-/work}"

seed() { # Quelle, Zielordner
  local src=$1 dir=$2
  # Vorhandene Config (json oder jsonc) nie anfassen
  if [ -e "$dir/opencode.json" ] || [ -e "$dir/opencode.jsonc" ]; then return 0; fi
  mkdir -p "$dir" 2>/dev/null || true
  if [ ! -w "$dir" ]; then
    echo "FEHLER: $dir ist nicht beschreibbar. Host-Ordner auf UID/GID $(id -u):$(id -g) setzen (chown)." >&2
    exit 1
  fi
  cp "$src" "$dir/opencode.jsonc"
  echo "Config angelegt: $dir/opencode.jsonc" >&2
}

seed "$SEED/global.opencode.jsonc" "$GLOBAL_DIR"
seed "$SEED/work.opencode.jsonc" "$WORK_DIR"

exec opencode "$@"
