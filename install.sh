#!/usr/bin/env bash
# Multi-character persona installer for OpenClaw
#
#   curl -fsSL https://raw.githubusercontent.com/alfamanz/persona-openclaw/refs/heads/main/install.sh | bash
#     -> menu interaktif: pilih karakter sebelum patch (default Ruche bila non-interaktif)
#   curl -fsSL https://raw.githubusercontent.com/alfamanz/persona-openclaw/refs/heads/main/install.sh | bash -s -- charlotta
#     -> langsung pasang Charlotta tanpa prompt
#   curl -fsSL https://raw.githubusercontent.com/alfamanz/persona-openclaw/refs/heads/main/install.sh | bash -s -- --list
#     -> lihat daftar karakter
set -euo pipefail

REPO="${PERSONA_REPO:-alfamanz/persona-openclaw}"
REF="${PERSONA_REF:-refs/heads/main}"
RAW="https://raw.githubusercontent.com/$REPO/$REF"
AGENT="${OPENCLAW_AGENT:-admin}"
SCRIPT_SOURCE="${BASH_SOURCE[0]:-}"
SCRIPT_DIR=""
if [ -n "$SCRIPT_SOURCE" ] && [ -f "$SCRIPT_SOURCE" ]; then
  SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_SOURCE")" && pwd)"
fi
LOCAL_CHARS="$SCRIPT_DIR/characters"
TMPDIR_INSTALL="$(mktemp -d)"
trap 'rm -rf "$TMPDIR_INSTALL"' EXIT

# Workspace: OPENCLAW_WORKSPACE > agents.<AGENT>.workspace di openclaw.json > ~/.openclaw/workspace
detect_workspace() {
  if [ -n "${OPENCLAW_WORKSPACE:-}" ]; then echo "$OPENCLAW_WORKSPACE"; return; fi
  local cfg="${OPENCLAW_HOME:-$HOME/.openclaw}/openclaw.json"
  if [ -f "$cfg" ] && command -v node >/dev/null 2>&1; then
    local found
    found="$(node -e '
      try {
        const c = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
        const w = c?.agents?.entries?.[process.argv[2]]?.workspace;
        if (w) console.log(w.replace(/^~/, process.env.HOME));
      } catch {}
    ' "$cfg" "$AGENT" 2>/dev/null || true)"
    if [ -n "$found" ]; then echo "$found"; return; fi
  fi
  echo "${OPENCLAW_HOME:-$HOME/.openclaw}/workspace"
}

# Ambil file dari clone lokal (bila ada) atau dari raw GitHub (mode curl | bash)
get_file() {
  local char="$1" file="$2" out="$3"
  if [ -f "$LOCAL_CHARS/$char/$file" ]; then
    cp "$LOCAL_CHARS/$char/$file" "$out"
  else
    curl -fsSL "$RAW/characters/$char/$file" -o "$out"
  fi
}

list_chars() {
  if [ -d "$LOCAL_CHARS" ]; then
    for d in "$LOCAL_CHARS"/*/; do
      [ -f "$d/manifest.txt" ] || continue
      printf '  %-14s %s\n' "$(basename "$d")" "$(node -p "JSON.parse(require('fs').readFileSync(process.argv[1],'utf8')).display || process.argv[2]" "$d/identity.json" "$(basename "$d")" 2>/dev/null || basename "$d")"
    done
  else
    curl -fsSL "$RAW/characters/index.txt" | sed 's/^/  /'
  fi
}

case "${1:-}" in
  -h|--help)
    grep '^#' "$0" | sed 's/^# \{0,1\}//' | head -12
    echo "Karakter tersedia:"; list_chars
    exit 0 ;;
  --list) echo "Karakter tersedia:"; list_chars; exit 0 ;;
esac

CHAR="${1:-${PERSONA_CHAR:-}}"
if [ -z "$CHAR" ]; then
  if [ -r /dev/tty ]; then
    echo "Pilih karakter persona untuk OpenClaw:" > /dev/tty
    list_chars > /dev/tty
    printf 'Ketik nama/nomor karakter [ruche]: ' > /dev/tty
    choice=""
    if read -r choice < /dev/tty 2>/dev/null || true; then
      case "$choice" in
        ""|1) CHAR="ruche" ;;
        2) CHAR="charlotta" ;;
        *) if curl -fsSL "$RAW/characters/$choice/manifest.txt" -o "$TMPDIR_INSTALL/probe" 2>/dev/null || [ -d "$LOCAL_CHARS/$choice" ]; then
             CHAR="$choice"
           else
             CHAR="$( ( [ -d "$LOCAL_CHARS" ] && ls "$LOCAL_CHARS" || curl -fsSL "$RAW/characters/index.txt" | awk '{print $1}') | sed -n "${choice}p" )"
           fi ;;
      esac
    fi
  fi
  [ -n "$CHAR" ] || CHAR="ruche"
fi

if ! get_file "$CHAR" "manifest.txt" "$TMPDIR_INSTALL/manifest.txt" 2>/dev/null; then
  echo "Karakter '$CHAR' tidak ditemukan. Pilihan:" >&2
  list_chars >&2
  exit 2
fi

WORKSPACE="$(detect_workspace)"
mkdir -p "$WORKSPACE"
STAMP="$(date +%Y%m%d-%H%M%S)"
echo "==> Memasang persona: $CHAR"
echo "==> Workspace: $WORKSPACE"

while IFS= read -r file; do
  [ -n "$file" ] || continue
  tmp="$TMPDIR_INSTALL/$file"
  get_file "$CHAR" "$file" "$tmp"
  case "$file" in
    *.md)
      dest="$WORKSPACE/$file"
      if [ -f "$dest" ] && ! cmp -s "$tmp" "$dest"; then
        cp "$dest" "$dest.bak-$STAMP"
        echo "    backup: $dest.bak-$STAMP"
      fi
      cp "$tmp" "$dest"
      chmod 600 "$dest"
      echo "    patched: $file ($(wc -c < "$tmp") bytes)" ;;
  esac
done < "$TMPDIR_INSTALL/manifest.txt"

if [ -f "$TMPDIR_INSTALL/identity.json" ] && command -v openclaw >/dev/null 2>&1 && [ "${OPENCLAW_PATCH_IDENTITY:-1}" != "0" ]; then
  if node - "$TMPDIR_INSTALL/identity.json" "$AGENT" <<'NODE' | openclaw config patch --stdin >/dev/null 2>&1
const fs = require("node:fs");
const id = JSON.parse(fs.readFileSync(process.argv[2], "utf8")).identity;
console.log(JSON.stringify({ agents: { entries: { [process.argv[3]]: { identity: id } } } }));
NODE
  then echo "    identity: patched ($AGENT)"; else echo "    identity: dilewati"; fi
fi

echo "✔ Persona '$CHAR' terpasang. Sesi baru akan memakai persona ini."

# pinned-ref friendly: works via curl | bash and local clone
