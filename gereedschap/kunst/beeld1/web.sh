#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bakt het icoon en het wachtbeeld van de webpagina:   gereedschap/kunst/beeld1/web.sh [uitmap, standaard spel/web]      LETTER=<ttf> kiest een ander lettertype
#   icoon-192.png, icoon-512.png    de blauwe deur met een gouden baa; loopt tot de rand, dus ook goed als het toestel er een rondje van maakt ("purpose": "any maskable")
#   wacht.png                       de dichte deur, 150 x 230, doorzichtig eromheen. Hij past precies op het beginscherm: zie `vlak.wacht` in spel/beeld/titel.json
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; WORTEL="$(cd "$HIER/../../.." && pwd)"; UIT="${1:-$WORTEL/spel/web}"
LETTER="${LETTER:-$(find "$WORTEL/spel/letters" -name 'Bordletter*.ttf' -o -name 'Scheherazade*.ttf' | sort | head -1)}"      # de letter van de borden
WERK="$(mktemp -d)"; trap 'rm -rf "$WERK"' EXIT; mkdir -p "$WERK/uit" "$UIT"
XDG_DATA_HOME="$WERK" XDG_CONFIG_HOME="$WERK" XDG_CACHE_HOME="$WERK" timeout -k 5 60 "${GODOT:-godot}" --headless --path "$HIER/.." --script res://beeld1/web.gd -- "$WERK/uit" "$LETTER" >"$WERK/log" 2>&1 || true
if grep -qE 'SCRIPT ERROR|^ERROR|Parse Error' "$WERK/log" || ! grep -q '^KLAAR' "$WERK/log"; then grep -v '^$' "$WERK/log" | head -30 >&2; echo "web: FOUT, niets overschreven" >&2; exit 1; fi
for f in "$WERK/uit"/*.png; do cmp -s "$f" "$UIT/$(basename "$f")" || cp "$f" "$UIT/"; done
(cd "$UIT" && ls -l icoon-*.png wacht.png | awk '{print $9, $5, "bytes"}')
