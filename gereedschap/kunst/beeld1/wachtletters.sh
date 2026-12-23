#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bakt spel/web/wachtletters.js: de letters van het spelletje op het wachtvel, dof en goud, met de plek van hun lichtjes:   gereedschap/kunst/beeld1/wachtletters.sh
# Alles zit in een bestand, met het plaatje erin: zo is het er in een keer, nog voor het spel zelf binnenkomt.
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; WORTEL="$(cd "$HIER/../../.." && pwd)"; WERK="$(mktemp -d)"; trap 'rm -rf "$WERK"' EXIT; mkdir "$WERK/uit"
XDG_DATA_HOME="$WERK" XDG_CONFIG_HOME="$WERK" timeout -k 5 60 "${GODOT:-godot}" --headless --path "$WORTEL/spel" --script "$HIER/wachtletters.gd" -- "$WERK/uit" > "$WERK/log" 2>&1 || true
if grep -qE 'SCRIPT ERROR|Parse Error' "$WERK/log" || ! grep -q '^KLAAR' "$WERK/log"; then grep -v '^$' "$WERK/log" | head -30 >&2; echo "wachtletters: FOUT, niets overschreven" >&2; exit 1; fi
python3 - "$WERK/uit" "$WORTEL/spel/web/wachtletters.js" <<'PY'
import base64, glob, io, json, sys
from PIL import Image
van, naar = sys.argv[1:]
beelden = [Image.open(p).convert('RGBA') for p in sorted(glob.glob(van + '/*.png'))]; lijst = json.load(open(van + '/lijst.json'))
b, h = max(i.width for i in beelden), max(i.height for i in beelden); n = len(lijst)
vel = Image.new('RGBA', (b * (n + 1), h * 2), (0, 0, 0, 0))
for i, q in enumerate(lijst):                                     # elke letter midden in zijn vak: boven dof, onder goud
    dx, dy = (b - beelden[2 * i].width) // 2, (h - beelden[2 * i].height) // 2
    assert beelden[2 * i].size == beelden[2 * i + 1].size, q
    for k in (0, 1): vel.paste(beelden[2 * i + k], (b * i + dx, h * k + dy))
    q['lichtjes'] = [[x + dx, y + dy] for x, y in q['lichtjes']]
for k in (0, 1): vel.paste(beelden[2 * n + k], (b * n, h * k))      # het laatste vak: een lichtje, en het gat waar het hoort
uit = io.BytesIO(); vel.save(uit, 'PNG', optimize=True)
open(naar, 'w').write('// Gemaakt door gereedschap/kunst/beeld1/wachtletters.sh, niet met de hand. SPDX-License-Identifier: GPL-3.0-or-later\n'
  f'export const VAK = {json.dumps([b, h])}, LICHT = {beelden[2 * n].width}, GAT = {beelden[2 * n + 1].width};\n'
  f'export const LETTERS = {json.dumps(lijst)};\n'
  f"export const PLAAT = 'data:image/png;base64,{base64.b64encode(uit.getvalue()).decode()}';\n")
print(f'wachtletters.js: {n} letters, vak {b} x {h}, plaatje {len(uit.getvalue())} bytes'); vel.resize((vel.width * 3, vel.height * 3), Image.NEAREST).save(van + '/vel.png')
PY
[ -z "${KIJK:-}" ] || cp "$WERK/uit/vel.png" "$KIJK"
