#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# De proeven, zonder scherm:   gereedschap/spel/test.sh [deel van een bestandsnaam]      Faalt ook op elke ERROR-regel van de motor die niet is aangekondigd.
set -uo pipefail
WORTEL="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PROJ="$WORTEL/spel"; KLAD="$WORTEL/tmp/test"; mkdir -p "$KLAD"; WERK="$(mktemp -d "$KLAD/XXXXXX")"; trap 'rm -rf "$WERK"' EXIT
fout=0; FILTER="${1:-}"
if [ -z "$FILTER" ]; then
  (cd "$WORTEL/gereedschap/woorden" && python3 arabisch_proef.py >"$WERK/ar.log" 2>&1) && echo "ok    arabisch_proef.py" || { tail -5 "$WERK/ar.log"; echo "FOUT  arabisch_proef.py"; fout=1; }
  python3 "$WORTEL/gereedschap/verhaal/zinnen.py" || fout=1
  command -v ffmpeg >/dev/null && { python3 "$WORTEL/gereedschap/stem/proef.py" || fout=1; }
fi
[ $fout -eq 0 ] || touch "$WERK/mis"
exec 9>"$KLAD/slot"; flock 9
XDG_DATA_HOME="$WERK/data" XDG_CONFIG_HOME="$WERK/config" timeout --foreground 300 godot --headless --import --path "$PROJ" > "$WERK/import.log" 2>&1
flock -s 9
# -d: roept het spel iets aan wat er al niet meer is, dan zegt de motor waar. Zonder valt hij op die plek om, en in de browser staat het beeld dan voorgoed stil.
# PROEF_STOP=1: is er een rood, dan beginnen de andere niet meer (stukmaken.py wil alleen weten of iemand het merkt).
een() { local w="$WERK/$1" code=0; [ -z "${PROEF_STOP:-}" ] || [ ! -e "$WERK/mis" ] || return 0; mkdir -p "$w"
  PROEF_FILTER="$1" XDG_DATA_HOME="$w/data" XDG_CONFIG_HOME="$w/config" timeout --foreground "${PROEF_TIJD:-600}" godot --headless -d --ignore-error-breaks --path "$PROJ" --script res://tests/run_tests.gd < /dev/null > "$w.log" 2>&1 || code=$?
  [ $code -ne 124 ] || echo "FOUT  $1: niet klaar in ${PROEF_TIJD:-600} s" >> "$w.log"
  # Een op de zes keer valt de motor na test_heel_spel_echt.gd om terwijl hij afsluit: alles was al goed. In de browser sluit hij nooit af, dus dat telt niet.
  if [ $code -ge 128 ] && grep -qE '^[1-9][0-9]* goed, 0 fout' "$w.log"; then echo "LET OP: $1: de motor viel om bij het afsluiten; de proeven waren toen al goed" >> "$w.log"; code=0; fi
  local motor verwacht; motor=$(grep -E '^(USER )?(SCRIPT )?ERROR:' "$w.log" | grep -vc 'at exit'); verwacht=$(sed -n 's/^verwachte motorfouten: \([0-9]*\)$/\1/p' "$w.log" | tail -1)
  if [ "$motor" -gt "${verwacht:-0}" ]; then echo "FOUT: $1: $motor motorfouten, ${verwacht:-0} aangekondigd" >> "$w.log"; code=1; fi
  [ $code -eq 0 ] || touch "$WERK/mis"; }
export -f een; export WERK PROJ
(cd "$PROJ/tests" && ls test_*.gd 2>/dev/null | grep -F -- "$FILTER") | xargs -P "${PROEF_NAAST:-6}" -I{} bash -c 'een {}'
[ ! -e "$WERK/mis" ] || fout=1
for f in "$WERK"/test_*.log; do [ -f "$f" ] && grep -vE '^(Godot Engine|----|verwachte motorfouten|[0-9]+ goed,|$)' "$f"; done
cat "$WERK"/test_*.log 2>/dev/null | awk '/^[0-9]+ goed, [0-9]+ fout/ {g += $1; f += $3; n++} END {printf "----\n%d goed, %d fout, in %d bestanden\n", g, f, n; exit !n}' || fout=1
if [ $fout -ne 0 ]; then grep -E -A3 '(SCRIPT )?ERROR:|Parse Error' "$WERK/import.log" | head -30; echo "PROEVEN FOUT"; else echo "PROEVEN GOED"; fi
exit $fout
