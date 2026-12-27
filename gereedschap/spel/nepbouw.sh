#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Maakt een webversie waar ook een nagemaakt hoofdstukje van de proeven in zit (spel/tests/nep):   gereedschap/spel/nepbouw.sh [uitvoer] [6|11|12|16|18|21|22|26|28|31|33|33kamer|34|35|feest|bakken]
# Zonder 6: hoofdstukje 2 en 3, met rondlopen, de tas en het slot. Met 6: hoofdstukje 6, dat alles van verhaal 2 een keer aanroept, na de echte 1 tot en met 5.
# Met 11: hoofdstukje 11, met het boek en je boekje van verhaal 3, na de echte 1 tot en met 10.
# Met 11 of 12: na de echte 1 tot en met 10 hoofdstukje 11 (het boek) en 12 (een rondje langs de plekken van verhaal 3). Speel dan --hoofdstuk 11 of 12.
# Met 16: na de echte 1 tot en met 15 hoofdstukje 16, de strandpoort van verhaal 4. Dan is er ook een vijfde pakket, verhaal4.pck.
# Met 18: hoofdstukje 18, dat elk nieuw spelstuk van verhaal 4 een keer aanroept (de knikkerbaan, een bord met meer uitkomsten, een gat en dan verder, Stips snuit).
# Met 21: na de echte hoofdstukjes die er zijn hoofdstukje 21, voor de bakker, van verhaal 5. Dan is er ook verhaal5.pck. Van verhaal 4 mag er dan nog iets missen: speel --hoofdstuk 21.
# Met 22: hoofdstukje 22 (luiden op de berg), 23 (het streepje, de halve borden, de belletjes), 24 (het deeg, strooien, een woord dat groeit) en 25 (de kade in de nacht): elk nieuw spelstuk van verhaal 5,
# op zijn eigen plek. Speel --hoofdstuk 22, 23, 24 of 25.
# Met 26: hetzelfde met hoofdstukje 26, de zeepoort, van verhaal 6. Van verhaal 5 moet er dan minstens een hoofdstukje zijn: is dat er nog niet, dan komt het nagemaakte 21 mee.
# Met 31: hetzelfde met hoofdstukje 31, de rots en het trapgat, van verhaal 7. Mist verhaal 5 of 6 nog, dan komt het nagemaakte 21 of 26 mee. Speel --hoofdstuk 31.
# Met 33: hoofdstukje 33, dat de spelletjes en de kleine spelstukken van verhaal 7 een keer aanroept (het lampje, het trapgat, de snuiten, de druppels, de grote lamp, je eigen naam). Speel --hoofdstuk 33.
# En hoofdstukje 34: het trapgat in de regen, en de deur van de lamp, met alles wat die plekken kunnen. Speel --hoofdstuk 34.
# Met 33kamer: hoofdstukje 33 in de echte kamer van de wachter, met alles wat die plek kan. Speel --hoofdstuk 33.
# Met 35: hoofdstukje 35, de lamp boven in de toren, met alles wat er daar gebeurt. Speel --hoofdstuk 35.
# Met feest: hoofdstukje 35, van het feest op de kade tot de plankjes boven de haven (verhaal 7, de laatste nacht). Speel --hoofdstuk 35.
# Met bakken: hoofdstukje 24, dat meteen in het bakspel begint (letterbroden, klanten en een oven). Speel --hoofdstuk 24.
# Met 28: hoofdstukje 28, dat de spelletjes van verhaal 6 een keer aanroept (de sleep, ook in de wolken, de schelpen, en de straal van de fontein).
# En hoofdstukje 27 (de steiger), 29 (op zee) en 30 (het plein, de kade en de zee in de laatste nacht), met alles wat die plekken kunnen.
# Speel --hoofdstuk 27, 28, 29 of 30.
# Met 30: het echte hoofdstukje 30 (de nacht), met het nagemaakte 21 en 26 ervoor als die er nog niet zijn. Speel --hoofdstuk 30.
# Met 34: het echte hoofdstukje 34, met het nagemaakte 31 ervoor als dat er nog niet is. Speel --hoofdstuk 34.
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
if [ "${2:-}" = 16 ]; then
  [ -e "$KOPIE/spel/verhaal/hoofdstuk16.gd" ] || cp "$WORTEL"/spel/tests/nep/{hoofdstuk16,strandplekken}.gd "$KOPIE/spel/verhaal/"
  "$KOPIE/gereedschap/spel/bouw.sh" "$UIT"; exit
fi
if [ "${2:-}" = 18 ]; then
  cp "$WORTEL"/spel/tests/nep/hoofdstuk18.gd "$KOPIE/spel/verhaal/"      # ook als het echte er is: hier gaat het om de spelstukken
  "$KOPIE/gereedschap/spel/bouw.sh" "$UIT"; exit
fi
if [ "${2:-}" = 22 ]; then
  cp "$WORTEL"/spel/tests/nep/hoofdstuk2[2-5].gd "$KOPIE/spel/verhaal/"      # ook als de echte er zijn: hier gaat het om de spelstukken
  "$KOPIE/gereedschap/spel/bouw.sh" "$UIT"; exit
fi
if [ "${2:-}" = bakken ]; then
  cp "$WORTEL"/spel/tests/nep/bakken.gd "$KOPIE/spel/verhaal/hoofdstuk24.gd"      # ook als het echte er is
  "$KOPIE/gereedschap/spel/bouw.sh" "$UIT"; exit
fi
if [ "${2:-}" = 21 ]; then
  [ -e "$KOPIE/spel/verhaal/hoofdstuk21.gd" ] || cp "$WORTEL"/spel/tests/nep/{hoofdstuk21,bakkerplekken}.gd "$KOPIE/spel/verhaal/"
  "$KOPIE/gereedschap/spel/bouw.sh" "$UIT"; exit
fi
if [ "${2:-}" = 28 ]; then
  cp "$WORTEL"/spel/tests/nep/{hoofdstuk27,hoofdstuk28,hoofdstuk29,hoofdstuk30}.gd "$KOPIE/spel/verhaal/"      # ook als het echte er is: hier gaat het om de spelletjes
  ls "$KOPIE"/spel/verhaal/hoofdstuk2[1-5].gd >/dev/null 2>&1 || cp "$WORTEL"/spel/tests/nep/{hoofdstuk21,bakkerplekken}.gd "$KOPIE/spel/verhaal/"
  "$KOPIE/gereedschap/spel/bouw.sh" "$UIT"; exit
fi
NEP7=""      # wat er van verhaal 7 nagemaakt meekomt, ook als het echte er is: hier gaat het om de spelletjes en de plekken
case "${2:-}" in
  33|33kamer) NEP7="hoofdstuk31 rotsplekken hoofdstuk33 hoofdstuk34";;
  35) NEP7="hoofdstuk31 rotsplekken hoofdstuk35";;
  feest) NEP7="hoofdstuk31 rotsplekken";;
esac
if [ -n "$NEP7" ]; then
  for h in $NEP7; do cp "$WORTEL/spel/tests/nep/$h.gd" "$KOPIE/spel/verhaal/"; done
  [ "$2" != 33kamer ] || cp "$WORTEL"/spel/tests/nep/kamer33.gd "$KOPIE/spel/verhaal/hoofdstuk33.gd"
  [ "$2" != feest ] || cp "$WORTEL"/spel/tests/nep/feest35.gd "$KOPIE/spel/verhaal/hoofdstuk35.gd"
  ls "$KOPIE"/spel/verhaal/hoofdstuk2[1-5].gd >/dev/null 2>&1 || cp "$WORTEL"/spel/tests/nep/{hoofdstuk21,bakkerplekken}.gd "$KOPIE/spel/verhaal/"
  ls "$KOPIE"/spel/verhaal/hoofdstuk2[6-9].gd "$KOPIE"/spel/verhaal/hoofdstuk30.gd >/dev/null 2>&1 || cp "$WORTEL"/spel/tests/nep/{hoofdstuk26,zeeplekken}.gd "$KOPIE/spel/verhaal/"
  "$KOPIE/gereedschap/spel/bouw.sh" "$UIT"; exit
fi
if [ "${2:-}" = 31 ]; then
  ls "$KOPIE"/spel/verhaal/hoofdstuk2[1-5].gd >/dev/null 2>&1 || cp "$WORTEL"/spel/tests/nep/{hoofdstuk21,bakkerplekken}.gd "$KOPIE/spel/verhaal/"      # een verhaal overslaan kan niet (splits.py)
  ls "$KOPIE"/spel/verhaal/hoofdstuk{26,27,28,29,30}.gd >/dev/null 2>&1 || cp "$WORTEL"/spel/tests/nep/{hoofdstuk26,zeeplekken}.gd "$KOPIE/spel/verhaal/"
  [ -e "$KOPIE/spel/verhaal/hoofdstuk31.gd" ] || cp "$WORTEL"/spel/tests/nep/{hoofdstuk31,rotsplekken}.gd "$KOPIE/spel/verhaal/"
  "$KOPIE/gereedschap/spel/bouw.sh" "$UIT"; exit
fi
if [ "${2:-}" = 34 ]; then
  [ -e "$KOPIE/spel/verhaal/hoofdstuk31.gd" ] || cp "$WORTEL"/spel/tests/nep/{hoofdstuk31,rotsplekken}.gd "$KOPIE/spel/verhaal/"      # zonder 31 leidt de deur niet terug naar 34
  "$KOPIE/gereedschap/spel/bouw.sh" "$UIT"; exit
fi
if [ "${2:-}" = 30 ]; then
  ls "$KOPIE"/spel/verhaal/hoofdstuk2[1-5].gd >/dev/null 2>&1 || cp "$WORTEL"/spel/tests/nep/{hoofdstuk21,bakkerplekken}.gd "$KOPIE/spel/verhaal/"
  [ -e "$KOPIE/spel/verhaal/hoofdstuk26.gd" ] || cp "$WORTEL"/spel/tests/nep/{hoofdstuk26,zeeplekken}.gd "$KOPIE/spel/verhaal/"      # zonder 26 leidt de deur niet terug naar 30
  "$KOPIE/gereedschap/spel/bouw.sh" "$UIT"; exit
fi
if [ "${2:-}" = 26 ]; then
  ls "$KOPIE"/spel/verhaal/hoofdstuk2[1-5].gd >/dev/null 2>&1 || cp "$WORTEL"/spel/tests/nep/{hoofdstuk21,bakkerplekken}.gd "$KOPIE/spel/verhaal/"      # een verhaal overslaan kan niet (splits.py)
  [ -e "$KOPIE/spel/verhaal/hoofdstuk26.gd" ] || cp "$WORTEL"/spel/tests/nep/{hoofdstuk26,zeeplekken}.gd "$KOPIE/spel/verhaal/"
  "$KOPIE/gereedschap/spel/bouw.sh" "$UIT"; exit
fi
cp "$WORTEL"/spel/tests/nep/{hoofdstuk2,hoofdstuk3,nepplekken}.gd "$KOPIE/spel/verhaal/"
for p in nepplein nephuis; do mkdir "$KOPIE/spel/plekken/$p"; cp "$WORTEL"/spel/plekken/kade/*.png "$KOPIE/spel/plekken/$p/"; done      # eigen bestanden: dan duurt het laden zo lang als bij een echte plek
"$KOPIE/gereedschap/spel/bouw.sh" "$UIT"
