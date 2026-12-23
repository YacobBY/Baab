#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Maakt foto's van het spel zonder scherm:  gereedschap/spel/foto.sh <script.gd> [breedte x hoogte, standaard 720x1280]
# Het script is een SceneTree (extends SceneTree, func _initialize) en bewaart zelf:  root.get_texture().get_image().save_png(pad); quit()
set -euo pipefail
WORTEL="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"; NAAM="foto_$$.gd"
cp "$1" "$WORTEL/spel/tests/$NAAM"; WERK="$(mktemp -d)"; trap 'rm -rf "$WERK" "$WORTEL/spel/tests/$NAAM" "$WORTEL/spel/tests/$NAAM.uid"' EXIT
XDG_DATA_HOME="$WERK" XDG_CONFIG_HOME="$WERK" timeout "${FOTO_TIJD:-120}" xvfb-run -a godot --path "$WORTEL/spel" --rendering-driver opengl3 --resolution "${2:-720x1280}" --script "res://tests/$NAAM" 2>&1 | grep -vE '^(Godot Engine|OpenGL|WARNING: Could not set V-Sync|     at: set_use_vsync|$)' || true
