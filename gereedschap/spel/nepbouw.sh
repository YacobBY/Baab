#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Maakt een webversie waar ook een nagemaakt hoofdstukje van de proeven in zit (spel/tests/nep):   gereedschap/spel/nepbouw.sh [uitvoer] [6|11|12]
# Zonder 6: hoofdstukje 2 en 3, met rondlopen, de tas en het slot. Met 6: hoofdstukje 6, dat alles van verhaal 2 een keer aanroept, na de echte 1 tot en met 5.
# Met 11: hoofdstukje 11, met het boek en je boekje van verhaal 3, na de echte 1 tot en met 10.
# Met 11 of 12: na de echte 1 tot en met 10 hoofdstukje 11 (het boek) en 12 (een rondje langs de plekken van verhaal 3). Speel dan --hoofdstuk 11 of 12.
# Zo speel je het in een echte browser, ook als het echte hoofdstukje er nog niet is:
#   gereedschap/spel/nepbouw.sh tmp/uit-nep  &&  node gereedschap/spel/speel.mjs tmp/uit-nep --hoofdstuk 2
#   gereedschap/spel/nepbouw.sh tmp/uit-nep6 6  &&  node gereedschap/spel/speel.mjs tmp/uit-nep6 --hoofdstuk 6
# Het bouwt in een kopie; aan de map spel/ verandert niets. Zet dit nooit online.
set -euo pipefail
WORTEL="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"; UIT="${1:-$WORTEL/tmp/uit-nep}"; mkdir -p "$UIT" "$WORTEL/tmp"; UIT="$(cd "$UIT" && pwd)"
KOPIE="$(mktemp -d "$WORTEL/tmp/nepbouw-XXXXXX")"; trap 'rm -rf "$KOPIE"' EXIT
for m in spel gereedschap oor LICENSE; do cp -r "$WORTEL/$m" "$KOPIE/"; done
if [ "${2:-}" = 6 ]; then
  cp "$WORTEL"/spel/tests/nep/{hoofdstuk6,hoofdstuk6_tuinhuis,tuinplekken}.gd "$KOPIE/spel/verhaal/"
  "$KOPIE/gereedschap/spel/bouw.sh" "$UIT"; exit
fi
if [ "${2:-}" = 11 ] || [ "${2:-}" = 12 ]; then
  cp "$WORTEL"/spel/tests/nep/{hoofdstuk11,hoofdstuk12}.gd "$KOPIE/spel/verhaal/"
  "$KOPIE/gereedschap/spel/bouw.sh" "$UIT"; exit
fi
if [ "${2:-}" = 11 ]; then
  cp "$WORTEL"/spel/tests/nep/hoofdstuk11.gd "$KOPIE/spel/verhaal/"
  "$KOPIE/gereedschap/spel/bouw.sh" "$UIT"; exit
fi
cp "$WORTEL"/spel/tests/nep/{hoofdstuk2,hoofdstuk3,nepplekken}.gd "$KOPIE/spel/verhaal/"
for p in nepplein nephuis; do mkdir "$KOPIE/spel/plekken/$p"; cp "$WORTEL"/spel/plekken/kade/*.png "$KOPIE/spel/plekken/$p/"; done      # eigen bestanden: dan duurt het laden zo lang als bij een echte plek
"$KOPIE/gereedschap/spel/bouw.sh" "$UIT"
