#!/usr/bin/env bash
# De kleinste webexport, met de eigen kleine Godot van Leesspel.    bouw.sh <project> <map van Leesspel> <uitvoer> [debug|release]
set -euo pipefail
PROJ="$(cd "$1" && pwd)"; LEES="$(cd "$2" && pwd)"; mkdir -p "$3"; UIT="$(cd "$3" && pwd)"; SOORT="${4:-debug}"
WERK="$(mktemp -d)"; trap 'rm -rf "$WERK"' EXIT
V="$(godot --version | grep -oE '^[0-9.]+\.[a-z]+[0-9]*')"
[ "$(cat "$LEES/gereedschap/godot/sjabloon/versie.txt")" = "$V" ] || { echo "Godot is $V, het sjabloon niet"; exit 1; }
mkdir -p "$WERK/data/godot/export_templates/$V"; cp "$LEES"/gereedschap/godot/sjabloon/web_nothreads_*.zip "$WERK/data/godot/export_templates/$V/"
export XDG_CONFIG_HOME="$WERK/config" XDG_DATA_HOME="$WERK/data"
stap() { timeout 300 godot --headless --path "$PROJ" "$@" > "$WERK/log" 2>&1 || { tail -20 "$WERK/log"; return 1; }
  if grep -qE '^(USER )?(SCRIPT )?ERROR:' "$WERK/log"; then grep -E -A4 '^(USER )?(SCRIPT )?ERROR:' "$WERK/log" | head -40; echo "BOUW FOUT"; exit 1; fi; }
stap --import >/dev/null || stap --import >/dev/null || stap --import      # de allereerste import valt soms om (zie LENEN.md); nog eens is genoeg
if grep -rnwFf "$LEES/gereedschap/godot/weg.txt" "$PROJ" --include=*.gd --include=*.tscn --exclude-dir=.godot | grep -vE '^[^:]+:[0-9]+:[[:space:]]*#' | sed 's/#.*//' | grep -wFf "$LEES/gereedschap/godot/weg.txt"; then echo "BOUW FOUT: dit zit niet in de kleine Godot"; exit 1; fi
stap "--export-$SOORT" Web "$UIT/index.html"
echo "BOUW GOED"; ls -l "$UIT" | awk '{print $5, $9}'
