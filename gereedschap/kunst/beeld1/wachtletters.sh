#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bakt twee bestanden voor het spelletje op het wachtvel:   gereedschap/kunst/beeld1/wachtletters.sh
#   spel/web/wachtletters.js    de letters, dof en goud, met de plek van hun lichtjes. Het plaatje zit erin: zo is alles er in een keer, nog voor het spel zelf binnenkomt
#   spel/web/wachtnamen.js      hoe die letters heten, uit spel/stem/ar/naam_*.ogg. Als mp3, want een oudere iPhone kan geen ogg uitpakken. Komt er een nieuwe opname,
#                               draai dit dan opnieuw (gereedschap/spel/namen.py merkt het als je het vergeet)
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; WORTEL="$(cd "$HIER/../../.." && pwd)"; WERK="$(mktemp -d)"; trap 'rm -rf "$WERK"' EXIT; mkdir "$WERK/uit"
[ -d "$WORTEL/spel/.godot/imported" ] || XDG_DATA_HOME="$WERK" XDG_CONFIG_HOME="$WERK" timeout -k 5 200 "${GODOT:-godot}" --headless --import --path "$WORTEL/spel" > /dev/null 2>&1 || true      # een verse kopie van het project
XDG_DATA_HOME="$WERK" XDG_CONFIG_HOME="$WERK" timeout -k 5 60 "${GODOT:-godot}" --headless --path "$WORTEL/spel" --script "$HIER/wachtletters.gd" -- "$WERK/uit" > "$WERK/log" 2>&1 || true
if grep -qE 'SCRIPT ERROR|Parse Error' "$WERK/log" || ! grep -q '^KLAAR' "$WERK/log"; then grep -v '^$' "$WERK/log" | head -30 >&2; echo "wachtletters: FOUT, niets overschreven" >&2; exit 1; fi
python3 - "$WERK/uit" "$WORTEL/spel" <<'PY'
import base64, glob, hashlib, io, json, subprocess, sys
from PIL import Image
van, spel = sys.argv[1:]
beelden = [Image.open(p).convert('RGBA') for p in sorted(glob.glob(van + '/*.png'))]; lijst = json.load(open(van + '/lijst.json'))
b, h = max(i.width for i in beelden), max(i.height for i in beelden); n = len(lijst)
vel = Image.new('RGBA', (b * (n + 1), h * 2), (0, 0, 0, 0))
for i, q in enumerate(lijst):                                     # elke letter midden in zijn vak: boven dof, onder goud
    dx, dy = (b - beelden[2 * i].width) // 2, (h - beelden[2 * i].height) // 2
    assert beelden[2 * i].size == beelden[2 * i + 1].size, q
    for k in (0, 1): vel.paste(beelden[2 * i + k], (b * i + dx, h * k + dy))
    q['lichtjes'] = [[x + dx, y + dy] for x, y in q['lichtjes']]; q['hoog'] = beelden[2 * i].height
for k in (0, 1): vel.paste(beelden[2 * n + k], (b * n, h * k))      # het laatste vak: een lichtje, en het gat waar het hoort
uit = io.BytesIO(); vel.save(uit, 'PNG', optimize=True)
KOP = '// Gemaakt door gereedschap/kunst/beeld1/wachtletters.sh, niet met de hand. SPDX-License-Identifier: GPL-3.0-or-later\n'
open(spel + '/web/wachtletters.js', 'w').write(KOP +
  f'export const VAK = {json.dumps([b, h])}, LICHT = {beelden[2 * n].width}, GAT = {beelden[2 * n + 1].width};\n'
  f'export const LETTERS = {json.dumps(lijst)};\n'
  f"export const PLAAT = 'data:image/png;base64,{base64.b64encode(uit.getvalue()).decode()}';\n")
print(f'wachtletters.js: {n} letters, vak {b} x {h}, plaatje {len(uit.getvalue())} bytes'); vel.resize((vel.width * 3, vel.height * 3), Image.NEAREST).save(van + '/vel.png')
namen, bron = {}, {}
for q in lijst:
    ogg = open(f"{spel}/stem/ar/naam_{q['naam']}.ogg", 'rb').read(); bron[q['naam']] = hashlib.sha256(ogg).hexdigest()[:12]
    mp3 = subprocess.run(['ffmpeg', '-v', 'error', '-i', '-', '-ac', '1', '-ar', '24000', '-map_metadata', '-1', '-fflags', '+bitexact', '-flags:a', '+bitexact', '-c:a', 'libmp3lame', '-b:a', '48k', '-f', 'mp3', '-'], input=ogg, capture_output=True, check=True).stdout
    namen[q['naam']] = base64.b64encode(mp3).decode()
open(spel + '/web/wachtnamen.js', 'w').write(KOP + f'export const BRON = {json.dumps(bron)};\nexport const NAMEN = {json.dumps(namen)};\n')
print(f'wachtnamen.js: {len(namen)} namen, {sum(map(len, namen.values()))} bytes')
PY
[ -z "${KIJK:-}" ] || cp "$WERK/uit/vel.png" "$KIJK"
