#!/usr/bin/env python3
"""Maakt woorden.tsv uit kandidaten.tsv en de opgehaalde bladzijden: letters, aantal, ondertitel, bron en zekerheid komen vanzelf. Draai dit opnieuw na een verandering in kandidaten.tsv of in de spellingtabel van arabisch.py. Stopt als er iets niet klopt."""
import sys, unicodedata, urllib.parse
from collections import Counter
from arabisch import ALLE, basis, bijzonder, latijn, letters, mist
from kijkna import HIER, kaal, kandidaten, oordeel
KOP = "woord letters aantal ondertitel betekenis soort tekenbaar bron zekerheid opmerking lijst".split()
LIJST = {unicodedata.normalize("NFC", r.strip()) for r in (HIER / "lijst125.txt").read_text().splitlines() if r.strip() and r[0] != "#"}      # woorden die je overal tegenkomt (LEESMIJ.md)
SOORT = "ding dier eten natuur mens doen eigenschap".split() + ["klein woordje"]
NARE = "kut lul pik kak poep pies pis reet tiet neuk hoer kont teef fak fuk sjiet homo kanker tering dood naaj naai sul sukkel dom".split()     # zou een kind (of een grote broer) dit in de ondertitel lezen? De ' telt niet mee: ka'k leest als kak
rij = []; fout = []
for w, bet, eng, soort, tek, opm in kandidaten():
    n = len(letters(w)); k, b, uitleg, _ = oordeel(w, eng, soort); on = latijn(w)
    if mist(w): fout.append(f"{w}: klinkertekens {mist(w)}")
    if n > 5: fout.append(f"{w}: {n} letters")
    if soort not in SOORT or tek not in ("ja", "bijna", "nee"): fout.append(f"{w}: soort of tekenbaar onbekend ({soort}, {tek})")
    if on.replace("'", "").replace("-", "") in NARE: fout.append(f"{w}: ondertitel {on} is in het Nederlands een naar woord")
    zeker = bool(k and b); extra = "" if zeker else "niet na te kijken" if k is None else "andere klinkers in het woordenboek" if not k else "klinkers kloppen, betekenis staat er anders of niet bij"
    rij.append([w, " ".join(letters(w)), str(n), on, bet, soort, tek, f"https://en.wiktionary.org/wiki/{urllib.parse.quote(kaal(w))}#Arabic", "zeker" if zeker else "twijfel", "; ".join(x for x in (extra, opm.strip()) if x), "125" if unicodedata.normalize("NFC", w) in LIJST else ""])
dubbel = [w for w, n in Counter(r[0] for r in rij).items() if n > 1]
if dubbel: fout.append("dubbel: " + " ".join(dubbel))
voor = Counter(basis(r[0])[0] for r in rij); weinig = [c for c in ALLE if voor[c] < 4]
if weinig: fout.append("minder dan vier woorden vooraan: " + " ".join(weinig))
if fout: print("\n".join(fout)); sys.exit(1)
rij.sort(key=lambda r: (ALLE.index(basis(r[0])[0]), len(r[1]), r[0]))
(HIER / "woorden.tsv").write_text("\n".join("\t".join(r) for r in [KOP] + rij) + "\n")
tel = lambda i: ", ".join(f"{k} {v}" for k, v in Counter(r[i] for r in rij).most_common())
print(len(rij), "woorden\nletters:", tel(2), "\nsoort:", tel(5), "\ntekenbaar:", tel(6), "\nzekerheid:", tel(8))
print("letter: vooraan / midden / achteraan"); mid = Counter(); eind = Counter()
for r in rij: b = basis(r[0]); mid.update(set(b[1:-1])); eind[b[-1]] += 1
print("  ".join(f"{c} {voor[c]}/{mid[c]}/{eind[c]}" for c in ALLE))
print("uit de lijst van 125:", sum(r[10] != "" for r in rij), "van", len(LIJST))
print("met een bijzonder teken:", sum(bool(set(bijzonder(r[0])) - set("أإ")) for r in rij))
