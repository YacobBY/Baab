#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Maakt de webversie:  gereedschap/spel/bouw.sh [uitvoer] [debug|release]      (standaard: tmp/uit en debug)
# Met de eigen kleine Godot (gereedschap/godot/sjabloon). Mag naast andere runs draaien: het bouwt in een kopie, dus de map spel/ blijft zoals hij is.
set -euo pipefail
WORTEL="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
UIT="${1:-$WORTEL/tmp/uit}"; SOORT="${2:-debug}"; mkdir -p "$UIT" "$WORTEL/tmp/bouw"; UIT="$(cd "$UIT" && pwd)"
WERK="$(mktemp -d "$WORTEL/tmp/bouw/XXXXXX")"; trap 'rm -rf "$WERK"' EXIT
G="$WORTEL/gereedschap/godot"
V="$(godot --version | grep -oE '^[0-9.]+\.[a-z]+[0-9]*')"
[ "$(cat "$G/sjabloon/versie.txt")" = "$V" ] || { echo "Godot is $V, het sjabloon is $(cat "$G/sjabloon/versie.txt")"; exit 1; }
mkdir -p "$WERK/data/godot/export_templates/$V"; cp "$G"/sjabloon/web_nothreads_*.zip "$WERK/data/godot/export_templates/$V/"
export XDG_CONFIG_HOME="$WERK/config" XDG_DATA_HOME="$WERK/data"
cp -r "$WORTEL/spel" "$WERK/spel"; PROJ="$WERK/spel"; rm -rf "$PROJ/tests"
stap() { timeout 300 godot --headless --path "$PROJ" "$@" > "$WERK/log" 2>&1 || { tail -20 "$WERK/log"; return 1; }
  if grep -qE '^(USER )?(SCRIPT )?ERROR:' "$WERK/log"; then grep -E -A4 '^(USER )?(SCRIPT )?ERROR:' "$WERK/log" | head -40; echo "BOUW FOUT"; exit 1; fi; }
stap --import >/dev/null || stap --import >/dev/null || stap --import      # de allereerste import valt soms om; nog eens is genoeg
if grep -rnwFf "$G/weg.txt" "$PROJ" --include=*.gd --include=*.tscn --exclude-dir=.godot | grep -vE '^[^:]+:[0-9]+:[[:space:]]*#' | sed 's/#.*//' | grep -wFf "$G/weg.txt"; then echo "BOUW FOUT: dit zit niet in de kleine Godot"; exit 1; fi
cat > "$PROJ/lees_alles.gd" <<'GD'
extends SceneTree
func _initialize() -> void:
	await process_frame
	lees("res://")
	quit()
func lees(map: String) -> void:
	for m in DirAccess.get_directories_at(map): if m != ".godot": lees(map.path_join(m))
	for f in DirAccess.get_files_at(map): if f.ends_with(".gd"): load(map.path_join(f))
GD
stap --script res://lees_alles.gd; rm "$PROJ/lees_alles.gd"      # over een script met een fout erin zwijgt de export; dan merkt alleen de browser het
mkdir "$WERK/uit"; stap "--export-$SOORT" Web "$WERK/uit/index.html"
"$WORTEL/gereedschap/spel/pagina.sh" "$WERK/uit"      # de pagina eromheen, en het oor
if [ -e "$UIT/index.wasm" ]; then find "$UIT" -mindepth 1 -delete; fi      # een vorige bouw maakt pas plaats als deze gelukt is
cp -r "$WERK/uit/." "$UIT/"
echo "BOUW GOED: $UIT ($(du -sh "$UIT" | cut -f1))"
