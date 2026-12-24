#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Maakt een webversie waar ook het nagemaakte hoofdstukje van de proeven in zit (spel/tests/nep), als hoofdstukje 2 en 3:   gereedschap/spel/nepbouw.sh [uitvoer]
# Zo speel je rondlopen, de tas en het slot in een echte browser, ook als het echte hoofdstukje er nog niet is:
#   gereedschap/spel/nepbouw.sh tmp/uit-nep  &&  node gereedschap/spel/speel.mjs tmp/uit-nep --hoofdstuk 2
# Het bouwt in een kopie; aan de map spel/ verandert niets. Zet dit nooit online.
set -euo pipefail
WORTEL="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"; UIT="${1:-$WORTEL/tmp/uit-nep}"; mkdir -p "$UIT" "$WORTEL/tmp"; UIT="$(cd "$UIT" && pwd)"
KOPIE="$(mktemp -d "$WORTEL/tmp/nepbouw-XXXXXX")"; trap 'rm -rf "$KOPIE"' EXIT
for m in spel gereedschap oor LICENSE; do cp -r "$WORTEL/$m" "$KOPIE/"; done
cp "$WORTEL"/spel/tests/nep/{hoofdstuk2,hoofdstuk3,nepplekken}.gd "$KOPIE/spel/verhaal/"
for p in nepplein nephuis; do mkdir "$KOPIE/spel/plekken/$p"; cp "$WORTEL"/spel/plekken/kade/*.png "$KOPIE/spel/plekken/$p/"; done      # eigen bestanden: dan duurt het laden zo lang als bij een echte plek
"$KOPIE/gereedschap/spel/bouw.sh" "$UIT"
