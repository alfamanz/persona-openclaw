#!/usr/bin/env bash
# Ruche Luvis persona installer for OpenClaw
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/alfamanz/ruche-persona/main/install.sh | bash
set -euo pipefail

WORKSPACE="${OPENCLAW_WORKSPACE:-$HOME/.openclaw/workspace}"
REPO="${RUCHE_REPO:-alfamanz/ruche-persona}"
REF="${RUCHE_REF:-main}"
RAW="https://raw.githubusercontent.com/$REPO/$REF"

mkdir -p "$WORKSPACE"

fetch() { curl -fsSL "$RAW/$1" -o "$2"; }

STAMP="$(date +%Y%m%d-%H%M%S)"
for f in SOUL.md IDENTITY.md; do
  tmp="$(mktemp)"
  fetch "$f" "$tmp"
  if [ -f "$WORKSPACE/$f" ] && ! cmp -s "$WORKSPACE/$f" "$tmp"; then
    cp "$WORKSPACE/$f" "$WORKSPACE/$f.bak-$STAMP"
    echo "backup: $WORKSPACE/$f.bak-$STAMP"
  fi
  mv "$tmp" "$WORKSPACE/$f"
  chmod 600 "$WORKSPACE/$f"
  echo "patched: $WORKSPACE/$f ($(wc -c < "$WORKSPACE/$f") bytes)"
done

echo "🍀 Ruche Luvis persona terpasang. Restart/reload sesi agar persona aktif."
