#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Waar zitten de lichtjes?  lichtjes.py <lettertype.ttf> > lichtjes.json        (letters.py doet dit vanzelf voor het lettertype van het spel)
In dit lettertype is elke letter met puntjes precies een andere letter, de romp, met puntjes erbij. Per letter en per vorm (los, begin, midden, eind):
van = het nummer van het teken in het lettertype, nr = het nummer van de romp, lichtjes = het midden van elk puntje, in delen van de lettermaat, vanaf het beginpunt van
het teken op de regel (y omhoog). De nummers horen bij precies dit bestand. Zit een romp niet in zijn letter, dan stopt het."""
import json, sys
from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.ttLib import TTFont
ROMP = dict(zip("بتثنيجخذزشضظغفقة", "ٮٮٮںىححدرسصطعڡٯە"))
SMAL = dict(zip("نيق", "ٮٮڡ"))                          # vooraan en in het midden: het tandje, en de lus
VORM = {"los": "", "begin": ".init", "midden": ".medi", "eind": ".fina"}

def lijnen(f, naam):
    """de gesloten lijnen van een teken, elk als lijst van punten"""
    pen = DecomposingRecordingPen(f.getGlyphSet()); f.getGlyphSet()[naam].draw(pen); uit = []
    for wat, punten in pen.value:
        if wat == "moveTo": uit.append([])
        uit[-1] += [p for p in punten if p]
    return uit
def zelfde(a, b, ruim):
    """dezelfde lijn, hoogstens een haar verschoven"""
    return len(a) == len(b) and all(abs(x - p) <= ruim and abs(y - q) <= ruim for (x, y), (p, q) in zip(a, b))
def tabel(f):
    cm, em, zijn = f.getBestCmap(), f["head"].unitsPerEm, set(f.getGlyphOrder()); uit = {}
    for c, romp in ROMP.items():
        for vorm, staart in VORM.items():
            heel, kaal = cm[ord(c)] + staart, cm[ord(SMAL.get(c, romp) if vorm in ("begin", "midden") else romp)] + staart
            if heel not in zijn: continue                    # ذ ز ة: die hebben geen begin en midden
            deel = lijnen(f, kaal); punt = [l for l in lijnen(f, heel) if not any(zelfde(l, r, em / 100) for r in deel)]; lichtjes = []
            if len(punt) != len(lijnen(f, heel)) - len(deel): sys.exit(f"{c} {vorm}: {kaal} zit niet precies in {heel}")
            for l in punt:
                x0, x1, y0, y1 = min(x for x, _ in l), max(x for x, _ in l), min(y for _, y in l), max(y for _, y in l)
                n = round((x1 - x0) / (y1 - y0))             # twee puntjes naast elkaar zijn hier een vlek: die delen we
                lichtjes += [[round((x0 + (x1 - x0) * (i + .5) / n) / em, 4), round((y0 + y1) / 2 / em, 4)] for i in range(n)]
            uit.setdefault(c, {})[vorm] = {"van": f.getGlyphID(heel), "nr": f.getGlyphID(kaal), "lichtjes": lichtjes}
    return uit
def tekst(t): return "{\n" + ",\n".join(f' "{c}": {json.dumps(v)}' for c, v in t.items()) + "\n}\n"
if __name__ == "__main__": print(tekst(tabel(TTFont(sys.argv[1]))), end="")
