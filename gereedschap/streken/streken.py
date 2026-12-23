#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Legt pennenstreken over de letters van het lettertype en maakt daar spel/kern/letters.json van. Verander dat bestand nooit met de hand.
  streken.py                maakt letters.json
  streken.py --vel vel.png  tekent ook een vel: grijs = de letter uit het lettertype, goud = de streek, zoals het kind hem schrijft
  streken.py --lettertype ScheherazadeNew-Regular.ttf      als het volledige lettertype ergens anders staat
Nodig: fontTools, numpy, scipy en Pillow. Zie LEESMIJ.md.

De romp van een letter is een vlek. Daar loopt een lijn midden doorheen (de middellijn): van waar je op school begint tot waar je ophoudt, zo ver mogelijk van
de randen. Op die lijn komen een paar punten, net genoeg om met Schrijver.lees() weer dezelfde bocht te krijgen. De puntjes staan in het lettertype al los."""
import heapq, json, os, sys
import numpy as np
from PIL import Image, ImageDraw
from fontTools.pens.basePen import BasePen
from fontTools.ttLib import TTFont
from scipy.ndimage import distance_transform_edt

HIER = os.path.dirname(os.path.abspath(__file__))
SPEL = os.path.join(HIER, "..", "..", "spel")
def keuze(naam, anders): return sys.argv[sys.argv.index(naam) + 1] if naam in sys.argv else anders
LETTERTYPE = keuze("--lettertype", os.path.join(SPEL, "letters", "ScheherazadeNew-Regular.ttf"))
UIT = os.path.join(SPEL, "kern", "letters.json")

ALIF = 150.0                    # zo hoog is Alif, in letterhonderdsten; de rest gaat mee. x = 0 is het beginpunt van de letter in het lettertype, y = 0 de regel
FIJN = 3.0                      # net als in schrijver.gd
RASTER = 3                      # beeldpunten per letterhonderdste
SPITS = 7.0                     # een punt van de pen is dun, een vinger niet: zoveel korter begint en eindigt de streek
ROND = 60                       # zo vaak strijken we de middellijn glad: een vinger neemt een hoek ruimer dan een pen
RUIM = {"los": 1.5, "begin": 1.0}       # twee puntjes zitten in het lettertype tegen elkaar aan. Een losse letter staat in het vlak kleiner, dus daar moeten ze verder uit elkaar

# sleutel: (letter, staart van de vorm, waar je begint, waar je ophoudt, hoeveel de streek van de middellijn af mag)
ROMPEN = {
    "alif_los": ("ا", "", "hoog", "laag", 5.0),             # een rechte streep: het lettertype wiegt een beetje, een kind niet
    "alif_eind": ("ا", ".fina", "rechts", "hoog", 1.8),     # komt van zijn buur, en gaat dan omhoog
    "baa_los": ("ٮ", "", "hoog rechts", "hoog links", 1.8),
    "baa_begin": ("ٮ", ".init", "hoog", "links", 1.8),
    "noen_los": ("ں", "", "hoog rechts", "hoog links", 1.8),
    "raa_los": ("ر", "", "hoog", "links", 1.8),
    "streepje_boven": ("\u064e", "", "rechts hoog", "links laag", 1.5),
}
# wie op dezelfde romp staat: alleen de puntjes verschillen
PUNTJES = {
    "baa_los": "ب", "taa_los": "ت", "thaa_los": "ث", "noen_los": "ن", "zaaj_los": "ز",
    "baa_begin": "ب", "taa_begin": "ت", "thaa_begin": "ث", "noen_begin": "ن", "jaa_begin": "ي",
}
OP = {"taa_los": "baa_los", "thaa_los": "baa_los", "zaaj_los": "raa_los", "taa_begin": "baa_begin", "thaa_begin": "baa_begin", "noen_begin": "baa_begin", "jaa_begin": "baa_begin"}
STAART = {"los": "", "begin": ".init", "midden": ".medi", "eind": ".fina"}

font = TTFont(LETTERTYPE)
teken_van, glyf = font.getBestCmap(), font["glyf"]


class Omtrek(BasePen):
    """De omtrek van een letter als veelhoeken, in de maten van het lettertype."""
    def __init__(self): super().__init__(font.getGlyphSet()); self.vlakken = []
    def _moveTo(self, p): self.vlakken.append([p])
    def _lineTo(self, p): self.vlakken[-1].append(p)
    def _qCurveToOne(self, a, b):
        p = self.vlakken[-1][-1]
        for t in np.linspace(0, 1, 13)[1:]: self.vlakken[-1].append(tuple((1 - t) ** 2 * p[k] + 2 * t * (1 - t) * a[k] + t * t * b[k] for k in (0, 1)))


def omtrek(naam):
    pen = Omtrek(); font.getGlyphSet()[naam].draw(pen)
    return [np.array(v) * MAAT for v in pen.vlakken]


pen = Omtrek(); font.getGlyphSet()[teken_van[ord("ا")]].draw(pen)
MAAT = ALIF / max(p[1] for v in pen.vlakken for p in v)


class Vlek:
    """De romp op een raster: waar is er letter, en hoe ver is het daar tot de rand."""
    def __init__(self, vlakken):
        alles = np.concatenate(vlakken)
        self.nul = alles.min(0) - 4.0
        self.maat = np.ceil((alles.max(0) + 4.0 - self.nul) * RASTER).astype(int)
        beeld = Image.new("1", tuple(self.maat)); d = ImageDraw.Draw(beeld)
        for v in vlakken: d.polygon([tuple(p) for p in (v - self.nul) * RASTER], fill=1)
        self.is_ = np.array(beeld).T                                          # [x, y], y omhoog
        self.ver = distance_transform_edt(self.is_)

    def punt(self, waar):
        """Een uiteinde: `hoog rechts` = het hoogste punt van de rechterhelft; alleen `links` of `rechts` = midden op die rand (daar zit een buur vast)."""
        x, y = np.nonzero(self.is_)
        if waar in ("links", "rechts") and self._dik(waar) > 5.0:
            rand = x.min() + 2 if waar == "links" else x.max() - 2
            return rand, int(np.median(y[x == rand]))
        woorden = waar.split()
        half = (x > (x.min() + x.max()) / 2 if "rechts" in woorden else x < (x.min() + x.max()) / 2 if "links" in woorden else x > -1) if woorden[0] in ("hoog", "laag") else x > -1
        best = {"hoog": y, "laag": -y, "links": -x, "rechts": x}[woorden[0]].astype(float)
        best[~half] = -1e9
        i = int(np.argmax(best)); return int(x[i]), int(y[i])

    def _dik(self, waar):
        x, y = np.nonzero(self.is_); rand = x.min() + 2 if waar == "links" else x.max() - 2
        return np.ptp(y[x == rand]) / RASTER

    def middellijn(self, van, tot):
        """De weg van `van` naar `tot` die het verst van de randen blijft (Dijkstra): precies, en gladgestreken."""
        begin, eind = self.punt(van), self.punt(tot)
        duur = np.where(self.is_, (self.ver.max() / np.maximum(self.ver, 0.7)) ** 3, np.inf)
        kost, vorige, rij = {begin: 0.0}, {}, [(0.0, begin)]
        while rij:
            k, p = heapq.heappop(rij)
            if p == eind: break
            if k > kost[p]: continue
            for dx in (-1, 0, 1):
                for dy in (-1, 0, 1):
                    q = p[0] + dx, p[1] + dy
                    if q == p or not (0 <= q[0] < self.maat[0] and 0 <= q[1] < self.maat[1]) or not self.is_[q]: continue
                    nieuw = k + duur[q] * (dx * dx + dy * dy) ** 0.5
                    if nieuw < kost.get(q, np.inf): kost[q] = nieuw; vorige[q] = p; heapq.heappush(rij, (nieuw, q))
        weg = [eind]
        while weg[-1] != begin: weg.append(vorige[weg[-1]])
        lijn = np.array(weg[::-1]) / RASTER + self.nul
        return [inkorten(strijk(lijn, keer), 0.0 if van in ("links", "rechts") else SPITS, 0.0 if tot in ("links", "rechts") and self._dik(tot) > 5.0 else SPITS) for keer in (9, ROND)]


def strijk(lijn, keer):
    for _ in range(keer):
        for stap in (1, 3): lijn = np.concatenate([lijn[:stap], (lijn[:-2 * stap] + 2 * lijn[stap:-stap] + lijn[2 * stap:]) / 4, lijn[-stap:]])
    return lijn


def langs(lijn): return np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(lijn, axis=0), axis=1))])


def verdeel(lijn, n):
    s = langs(lijn); t = np.linspace(0, s[-1], n)
    return np.stack([np.interp(t, s, lijn[:, 0]), np.interp(t, s, lijn[:, 1])], 1)


def inkorten(lijn, voor, na):
    s = langs(lijn); return lijn[(s >= voor) & (s <= s[-1] - na)]


def bocht(p):
    """Wat Schrijver.lees() van deze punten maakt."""
    p = np.array(p, float); uit = [p[0]]
    for i in range(len(p) - 1):
        a, b, voor, na = p[i], p[i + 1], p[max(i - 1, 0)], p[min(i + 2, len(p) - 1)]
        n = max(1, round(np.linalg.norm(b - a) / FIJN))
        for t in np.arange(1, n + 1) / n: uit.append(0.5 * (2 * a + (b - voor) * t + (2 * voor - 5 * a + 4 * b - na) * t ** 2 + (-voor + 3 * a - 3 * b + na) * t ** 3))
    uit = np.array(uit)
    if len(p) > 2:
        for _ in range(6): uit[1:-1] = (uit[:-2] + 2 * uit[1:-1] + uit[2:]) / 4
    return uit


def ernaast(a, b):
    """Hoe ver elk punt van a van lijn b af ligt."""
    return np.sqrt(((a[:, None] - b[None]) ** 2).sum(2)).min(1)


def fout(p, lijn): q = verdeel(bocht(p), 160); return np.concatenate([ernaast(q, lijn), ernaast(lijn, q)])


def punten(lijn, mag):
    """Zo weinig mogelijk punten waarmee de bocht nergens verder dan `mag` van de middellijn komt, in hele letterhonderdsten."""
    lijn = verdeel(lijn, 160)
    for n in range(2, 12):
        p = np.round(verdeel(lijn, n))
        best = (fout(p, lijn) ** 2).mean()
        beter = True
        while beter:
            beter = False
            for i in range(n):
                for zet in ((1, 0), (-1, 0), (0, 1), (0, -1), (3, 0), (-3, 0), (0, 3), (0, -3)):
                    if i in (0, n - 1): continue                              # begin en eind liggen vast
                    q = p.copy(); q[i] += zet; f = (fout(q, lijn) ** 2).mean()
                    if f < best - 1e-9: p, best, beter = q, f, True
        if fout(p, lijn).max() <= mag: break
    return p


def puntjes(naam, dx=0.0, dy=0.0):
    """Het midden van elk puntje van een letter, van rechts naar links, de onderste rij eerst."""
    g, uit = glyf[naam], []
    if g.isComposite():
        for c in g.components:
            if c.glyphName.startswith("_"): uit += puntjes(c.glyphName, dx + c.x, dy + c.y)
    else:
        for v in omtrek(naam):
            v = v / MAAT; laag, hoog = v.min(0), v.max(0); n = round((hoog[0] - laag[0]) / (hoog[1] - laag[1]))
            uit += [np.array([laag[0] + (hoog[0] - laag[0]) * (i + 0.5) / n + dx, (laag[1] + hoog[1]) / 2 + dy]) * MAAT for i in range(n)]
    return uit


def zet_puntjes(sleutel):
    p = np.array(puntjes(teken_van[ord(PUNTJES[sleutel])] + STAART[sleutel.split("_")[1]]))
    p = p.mean(0) + (p - p.mean(0)) * RUIM[sleutel.split("_")[1]]
    return sorted(np.round(p).tolist(), key=lambda q: (round(q[1] / 12), -q[0]))


def tekst(p): return " ".join("%g,%g" % tuple(q) for q in np.atleast_2d(p))


def maak():
    rompen = {}
    for sleutel, (c, staart, van, tot, mag) in ROMPEN.items():
        vlek = Vlek(omtrek(teken_van[ord(c)] + staart)); lijn, rond = vlek.middellijn(van, tot); p = punten(rond, mag)
        rompen[sleutel] = p
        f = fout(p, lijn); print("%-15s %d punten, van de middellijn af: gemiddeld %.1f, hoogstens %.1f; halve dikte van de letter %.1f" % (sleutel, len(p), f.mean(), f.max(), np.median([vlek.ver[tuple(((q - vlek.nul) * RASTER).astype(int))] for q in verdeel(lijn, 40)]) / RASTER))
    uit = {}
    for sleutel in list(ROMPEN) + [s for s in PUNTJES if s not in ROMPEN]:
        uit[sleutel] = " / ".join([tekst(rompen[OP.get(sleutel, sleutel)])] + [tekst(p) for p in (zet_puntjes(sleutel) if sleutel in PUNTJES else [])])
    return uit


def vel(streken, pad):
    """Een vel om te bekijken: klopt elke streek met de letter eronder?"""
    k, vak, per = 3.0, (720, 660), 4
    beeld = Image.new("RGB", (vak[0] * per, vak[1] * -(-len(streken) // per)), "#fffaf0"); d = ImageDraw.Draw(beeld, "RGBA")
    for nr, (sleutel, tekst_) in enumerate(streken.items()):
        o = np.array([nr % per * vak[0] + 90, nr // per * vak[1] + 480 if sleutel != "streepje_boven" else nr // per * vak[1] + 850])
        naar = lambda p: [tuple(q) for q in np.atleast_2d(p) * (k, -k) + o]
        letter, vorm = sleutel.split("_")
        glyf_ = teken_van[ord(PUNTJES.get(sleutel) or ROMPEN[sleutel][0])] + ("" if letter == "streepje" else STAART[vorm])
        d.line([(o[0] - 70, o[1]), (o[0] + 600, o[1])], fill="#c9b9e6", width=2)
        for v in omtrek(glyf_): d.polygon(naar(v), fill="#8a8490")
        for i, deel in enumerate(tekst_.split(" / ")):
            p = np.array([[float(x) for x in q.split(",")] for q in deel.split()]); b = bocht(p) if len(p) > 1 else p
            for q in naar(b): d.ellipse([q[0] - 31, q[1] - 31, q[0] + 31, q[1] + 31], fill=(255, 196, 40, 16 if len(p) > 1 else 110))
            if len(p) > 1: d.line(naar(b), fill="#c2410c", width=4)
            for q in naar(p): d.ellipse([q[0] - 6, q[1] - 6, q[0] + 6, q[1] + 6], fill="#1d5fae")
            if len(p) > 1:
                for t in (0.12, 0.5, 0.88):                                   # welke kant je op gaat
                    a, c = b[int(len(b) * t)], b[min(int(len(b) * t) + 2, len(b) - 1)]; r = (c - a) / np.linalg.norm(c - a); n = np.array([-r[1], r[0]])
                    d.polygon(naar([a + r * 7, a - r * 5 + n * 5, a - r * 5 - n * 5]), fill="#2f8f3a")
            d.text((naar(p[0])[0][0] + 14, naar(p[0])[0][1] - 22), str(i + 1), fill="#b3245f", font_size=26)
        d.text((o[0] - 70, nr // per * vak[1] + 14), sleutel, fill="#4b3f52", font_size=30)
    beeld.save(pad)


if __name__ == "__main__":
    streken = maak()
    with open(UIT, "w") as f: f.write('{"letters": {\n' + ",\n".join(' "%s": "%s"' % s for s in streken.items()) + "\n}}\n")
    print("letters.json: %d vormen" % len(streken))
    if keuze("--vel", ""): vel(streken, keuze("--vel", ""))
