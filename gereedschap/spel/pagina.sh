#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Zet alles om het spel heen op zijn plaats, na de export van Godot (bouw.sh roept hem):   gereedschap/spel/pagina.sh <uitvoer>
# Wat pas vanaf hoofdstukje 2 nodig is gaat naar een tweede pakket, en elk volgend verhaal naar zijn eigen (splits.py). Erbij komen de brug, de service worker, het manifest, icoon en wachtbeeld, de licenties,
# en het oor als dat er is. Daarna krijgt elk bestand een merk van zijn inhoud, in bestanden.js en sw.js: zo haalt een toestel alleen op wat het nog niet heeft. Aan het
# eind staat wat een kind de eerste keer ophaalt.
set -euo pipefail
WORTEL="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"; SPEL="$WORTEL/spel"; UIT="$(cd "${1:?geef de map met de export}" && pwd)"
grep -q baab-schil "$UIT/index.html" || { echo "PAGINA FOUT: index.html is niet onze schil (spel/web/shell.html)"; exit 1; }
python3 "$WORTEL/gereedschap/spel/splits.py" "$UIT" "$SPEL"
rm -f "$UIT/index.png"                                     # het plaatje van Godot; wij hebben een eigen wachtvel

cp "$SPEL"/web/{opslag,brug,oefenblad,toestel,waker,straks,wachtspel,wachtletters,wachtnamen}.js "$SPEL/web/manifest.json" "$UIT/"
for plaat in icoon-192.png icoon-512.png wacht.png; do cp "$SPEL/web/$plaat" "$UIT/" || echo "LET OP: het plaatje $plaat ontbreekt nog"; done
cp "$SPEL/letters/Nunito-Bold.ttf" "$UIT/Knopletter.ttf"
mkdir -p "$UIT/licenties"; cp "$WORTEL/LICENSE" "$UIT/licenties/Baab-GPL-3.0.txt"; cp "$WORTEL/gereedschap/godot/LICENTIE-Godot.txt" "$UIT/licenties/Godot-MIT.txt"
cp "$WORTEL/gereedschap/godot/LICENTIES-in-Godot.txt" "$UIT/licenties/in-Godot.txt"      # FreeType, HarfBuzz, ICU, libvorbis ...: hun licentie vraagt dat het erbij staat
find "$SPEL" \( -name 'OFL-*' -o -name 'HERKOMST*' -o -name 'LICENTIE*' \) -not -name '*.import' | while read -r f; do n="$(basename "$(dirname "$f")")-$(basename "$f")"; cp "$f" "$UIT/licenties/${n%.*}.txt"; done
if [ -x "$WORTEL/oor/zet-klaar.sh" ]; then "$WORTEL/oor/zet-klaar.sh" "$UIT/oor"; cp "$UIT/oor/BRON.txt" "$UIT/licenties/oor.txt"; fi

python3 - "$UIT" "$SPEL/web/sw.js" <<'PY'
import gzip, hashlib, json, os, re, sys
uit, sw = sys.argv[1:]
def lees(n): return open(os.path.join(uit, n), 'rb').read()
def merk(n): return hashlib.sha256(lees(n)).hexdigest()[:12]
def schrijf(n, tekst): open(os.path.join(uit, n), 'w').write(tekst)
def is_er(n): return os.path.exists(os.path.join(uit, n))
groot = {n: merk(n) for n in ('index.wasm', 'index.pck')}               # die haalt de pagina zelf, met de voortgang in beeld
twee = {n: merk(n) for n in ('straks.pck', 'verhaal2.pck', 'verhaal3.pck', 'verhaal4.pck', 'verhaal5.pck', 'verhaal6.pck', 'verhaal7.pck') if is_er(n)}      # en deze erna, op volgorde, als het beginscherm er staat (web/straks.js)
straks = [{'naam': n, 'merk': m, 'bytes': len(lees(n))} for n, m in twee.items()]
schrijf('bestanden.js', '// Gemaakt door gereedschap/spel/pagina.sh\nexport const GROOT = %s;\nexport const STRAKS = %s;\nexport const OOR = %s;\n' % (json.dumps(groot), json.dumps(straks), json.dumps(is_er('oor/oor.js'))))
pagina, n = re.subn(r'("fileSizes":\{"index\.pck":)\d+', r'\g<1>%d' % len(lees('index.pck')), lees('index.html').decode())      # Godot telt de voortgang naar de maat van voor het splitsen
assert n == 1 and pagina.count('/*GROOT*/{}') == 1
schrijf('index.html', pagina.replace('/*GROOT*/{}', json.dumps(groot)))      # die begint er bij het eerste bezoek meteen aan
groot = {**groot, **twee}
alles = sorted(os.path.relpath(os.path.join(m, n), uit).replace(os.sep, '/') for m, _, namen in os.walk(uit) for n in namen)
def klein(n):                                                          # wat zo groot is en van het oor (rekenkern, model) bewaart het oor zelf
    return n not in groot and n != 'sw.js' and not n.startswith('licenties/') and not (n.startswith('oor/') and len(lees(n)) > 400000)
lijst = {n: merk(n) for n in alles if klein(n)}
bron = open(sw).read()
for naam, l in (('KLEIN', lijst), ('GROOT', groot)):
    plek = '/*%s*/{}' % naam
    assert bron.count(plek) == 1, plek
    bron = bron.replace(plek, json.dumps(l, indent=1))
schrijf('sw.js', bron)
def weeg(namen): return sum(len(gzip.compress(lees(n), 6)) for n in namen) / 1e6
motor, spel, pagina = weeg(['index.wasm', 'index.js']), weeg(['index.pck']), weeg([n for n in lijst if n != 'index.js' and not n.startswith('oor/')])
oor = weeg([n for n in alles if n.startswith('oor/')])
erna = ['%s, %.2f MB' % (wat, weeg([n])) for n, wat in (('straks.pck', 'hoofdstukje 2 en verder'), ('verhaal2.pck', 'verhaal 2'), ('verhaal3.pck', 'verhaal 3'), ('verhaal4.pck', 'verhaal 4'), ('verhaal5.pck', 'verhaal 5'), ('verhaal6.pck', 'verhaal 6'), ('verhaal7.pck', 'verhaal 7')) if n in twee] + (['het oor, hoogstens %.1f MB' % oor] if oor else [])
print('eerste bezoek: %.2f MB door gzip (motor %.2f, spel %.2f, pagina %.2f)%s' % (motor + spel + pagina, motor, spel, pagina, '; daarna ' + ', en '.join(erna) if erna else ''))
if motor + spel + pagina > 12: print('LET OP: dat is meer dan de 12 MB uit docs/ONTWERP.md, hoofdstuk 12')
PY
