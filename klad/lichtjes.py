#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Waar zitten de lichtjes?  lichtjes.py <ScheherazadeNew-Regular.ttf> > lichtjes.json
In dit lettertype is elke letter met puntjes een losse romp met puntjes erop. Per letter en per vorm (los, begin, midden, eind):
van = nummer van het teken in het lettertype, nr = nummer van dezelfde letter zonder puntjes, romp = het losse teken daarvoor, lichtjes = het midden van elk puntje in delen van de lettermaat,
vanaf het beginpunt van het teken op de regel (y omhoog). De nummers horen bij precies dit bestand: maak je een ingekorte versie van het lettertype, draai dit dan opnieuw op die versie."""
import json, sys
from fontTools.ttLib import TTFont
f = TTFont(sys.argv[1]); cm, G, em = f.getBestCmap(), f["glyf"], f["head"].unitsPerEm
teken = {n: chr(u) for u, n in cm.items()}
def plekken(naam, dx, dy):
    """De puntjes van een (samengesteld) puntjesteken, elk apart."""
    g = G[naam]
    if g.isComposite(): return [p for c in g.components for p in plekken(c.glyphName, dx + c.x, dy + c.y)]
    uit, begin = [], 0
    xy, eind, _ = g.getCoordinates(G)
    for e in eind:
        deel = [xy[i] for i in range(begin, e + 1)]; begin = e + 1
        x0, x1, y0, y1 = min(p[0] for p in deel), max(p[0] for p in deel), min(p[1] for p in deel), max(p[1] for p in deel)
        n = round((x1 - x0) / (y1 - y0))                                      # twee puntjes naast elkaar zijn hier een vlek: die delen we
        uit += [[(x0 + (x1 - x0) * (i + .5) / n + dx) / em, ((y0 + y1) / 2 + dy) / em] for i in range(n)]
    return uit
uit = {}
for c in "بتثجخذزشضظغفقني":
    for vorm, staart in (("los", ""), ("begin", ".init"), ("midden", ".medi"), ("eind", ".fina")):
        n = cm[ord(c)] + staart
        if n not in G.glyphs: continue
        delen = G[n].components if G[n].isComposite() else []
        romp = [d.glyphName for d in delen if not d.glyphName.startswith("_")]; punt = [p for d in delen if d.glyphName.startswith("_") for p in plekken(d.glyphName, d.x, d.y)]
        if len(romp) != 1: print("let op:", c, vorm, [d.glyphName for d in delen], file=sys.stderr); continue
        uit.setdefault(c, {})[vorm] = {"romp": teken.get(romp[0].split(".")[0], "?"), "nr": f.getGlyphID(romp[0]), "van": f.getGlyphID(n), "lichtjes": [[round(x, 4), round(y, 4)] for x, y in punt]}
json.dump(uit, sys.stdout, ensure_ascii=False, indent=1); print()
print(sum(len(v) for v in uit.values()), "vormen van", len(uit), "letters;", {k: sorted({len(w["lichtjes"]) for w in v.values()}) for k, v in uit.items()}, file=sys.stderr)
