#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Maakt foto's van het spel zonder scherm:  gereedschap/spel/foto.sh <script.gd> [breedte x hoogte, standaard 720x1280]
# Het script is een SceneTree (extends SceneTree, func _initialize) en bewaart zelf:  root.get_texture().get_image().save_png(pad); quit()
# Een fout in een script stopt de run meteen.
set -uo pipefail
WORTEL="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"; NAAM="foto_$$.gd"; WERK="$(mktemp -d)"
trap 'rm -rf "$WERK" "$WORTEL/spel/tests/$NAAM" "$WORTEL/spel/tests/$NAAM.uid"' EXIT
cp "$1" "$WORTEL/spel/tests/$NAAM"
mkdir -p "$WORTEL/tmp/test"; exec 9>"$WORTEL/tmp/test/slot"; flock 9                                              # nieuw beeld moet eerst ingelezen zijn
XDG_DATA_HOME="$WERK" XDG_CONFIG_HOME="$WERK" timeout 120 godot --headless --import --path "$WORTEL/spel" > /dev/null 2>&1; flock -s 9
XDG_DATA_HOME="$WERK" XDG_CONFIG_HOME="$WERK" timeout "${FOTO_TIJD:-60}" xvfb-run -a godot --path "$WORTEL/spel" --rendering-driver opengl3 --resolution "${2:-720x1280}" --script "res://tests/$NAAM" > "$WERK/log" 2>&1 &
P=$!
while kill -0 $P 2>/dev/null; do if grep -q "SCRIPT ERROR" "$WERK/log"; then sleep 0.5; kill $P 2>/dev/null; break; fi; sleep 0.2; done
wait $P 2>/dev/null; code=$?
grep -vE '^(Godot Engine|OpenGL|WARNING: Could not set V-Sync|WARNING: Failed to create wd.xic|     at: (set_use_vsync|_create_xic)|$)' "$WERK/log"
[ $code -ne 124 ] || echo "FOTO: niet klaar in ${FOTO_TIJD:-60} s"
exit $code
