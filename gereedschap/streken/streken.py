#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Legt pennenstreken over de letters van het lettertype en maakt daar spel/kern/letters.json van. Verander dat bestand nooit met de hand.
  streken.py                maakt letters.json
  streken.py --vel vel.png  tekent ook een vel: grijs = de letter uit het lettertype, goud = de streek, zoals het kind hem schrijft
  streken.py --alleen-vel vel.png      alleen dat vel, van de streken die er al zijn
Nodig: fontTools, numpy, scipy en Pillow. Zie LEESMIJ.md.

De romp van een letter is een vlek. Daar loopt een lijn midden doorheen (de middellijn): van waar je op school begint tot waar je ophoudt, zo ver mogelijk van
de randen. Moet hij onderweg ergens langs (omhoog en terug, of rond een gat), dan staat dat erbij. Op die lijn komen een paar punten, net genoeg om met Schrijver.lees()
weer dezelfde bocht te krijgen. Waar de puntjes horen staat in spel/letters/lichtjes.json."""
import heapq, json, os, sys
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from PIL import Image, ImageDraw
from fontTools.pens.basePen import BasePen
from fontTools.ttLib import TTFont
from scipy.ndimage import distance_transform_edt, label

HIER = os.path.dirname(os.path.abspath(__file__))
SPEL = os.path.join(HIER, "..", "..", "spel")
LETTERTYPE = os.path.join(SPEL, "letters", "Bordletter-Bold.ttf")      # die van de borden: wat het kind schrijft is de letter die het leest
LICHTJES = os.path.join(SPEL, "letters", "lichtjes.json")
UIT = os.path.join(SPEL, "kern", "letters.json")

ALIF = 150.0                    # zo hoog is Alif, in letterhonderdsten; de rest gaat mee. x = 0 is het beginpunt van de letter in het lettertype, y = 0 de regel
FIJN = 3.0                      # net als in schrijver.gd
RASTER = 3                      # beeldpunten per letterhonderdste
SPITS = 7.0                     # een punt van de pen is dun, een vinger niet: zoveel korter begint en eindigt de streek
ROND = 60                       # zo vaak strijken we de middellijn glad: een vinger neemt een hoek ruimer dan een pen
KRAP = 24                       # ... maar minder als hij ergens langs moet: anders verdwijnt het tandje
LUS = 10                        # ... en een lus nog minder: die loopt anders dicht
RUIM = {"los": 1.5, "begin": 1.0, "midden": 1.0, "eind": 1.0}      # twee puntjes zitten in het lettertype tegen elkaar aan. Een losse letter staat in het vlak kleiner, dus daar moeten ze verder uit elkaar

# sleutel: (letter, staart van de vorm, waar je begint, waar je ophoudt, hoeveel de streek van de middellijn af mag). Een begin of eind mag ook een punt zijn, in letterhonderdsten.
ROMPEN = {
    "alif_los": ("ا", "", "hoog", "laag", 5.0),             # een rechte streep: het lettertype wiegt een beetje, een kind niet
    "alif_eind": ("ا", ".fina", "rechts", "hoog", 1.8),     # komt van zijn buur, en gaat dan omhoog
    "baa_los": ("ٮ", "", "hoog rechts", "hoog links", 1.8),
    "baa_begin": ("ٮ", ".init", "hoog", "links", 1.8),
    "noen_los": ("ں", "", "hoog rechts", "hoog links", 1.8),
    "raa_los": ("ر", "", "hoog", "links", 1.8),
    "streepje_boven": ("\u064e", "", "rechts hoog", "links laag", 4.0),      # ook recht: het is een streepje
    "baa_midden": ("ٮ", ".medi", "rechts", "links", 2.0),    # komt van zijn buur, omhoog, en langs dezelfde weg terug
    "raa_eind": ("ر", ".fina", "rechts", "links", 2.2),
    "waaw_los": ("و", "", (64, 24), "links", 2.5),           # begint op de regel, onder aan zijn kop: met de klok mee rond, en door in de staart
    "waaw_eind": ("و", ".fina", "rechts", "links", 2.5),     # zijn arm komt op datzelfde punt binnen
    "daal_los": ("د", "", "hoog", (18, 15), 2.2),          # schuin omlaag, de hoek om, en plat langs de regel
    "daal_eind": ("د", ".fina", "rechts", (18, 38), 2.2),    # langs de regel, omhoog, en langs dezelfde weg terug
    "jaa_los": ("ى", "", "rechts", (30, 58), 2.2),           # een bocht, en door in de kom
    "jaa_eind": ("ى", ".fina", "rechts", "hoog links", 2.2),
    "krul_boven": ("\u064f", "", (46, 170), "links", 2.0),    # als een kleine Waaw
    "istreepje_onder": ("\u0650", "", "rechts", "links", 4.0),
    # verhaal 3. Kaaf heeft twee streken, en Laam met Alif samen ook: hier staat de eerste, in TWEEDE de andere
    "kaaf_los": ("ك", "", "hoog rechts", (22, 45), 2.2),     # recht omlaag, de hoek om, en langs de regel
    "kaaf_begin": ("ك", ".init", (16, 95), "links", 2.2),    # begint waar zijn arm straks vastzit
    "kaaf_eind": ("ك", ".fina", "rechts", (23, 59), 2.2),    # komt van zijn buur, omhoog, en langs dezelfde weg terug
    "kaaf_midden": ("ك", ".medi", "rechts", "links", 2.5),    # langs de regel, schuin omhoog tot waar zijn arm vastzit, en terug naar beneden
    "laam_los": ("ل", "", "hoog rechts", "hoog links", 1.8),
    "laam_begin": ("ل", ".init", "hoog", "links", 1.8),
    "laam_midden": ("ل", ".medi", "rechts", "links", 2.2),    # omhoog, en langs dezelfde weg terug
    "laam_eind": ("ل", ".fina", "rechts", "hoog links", 2.2),
    "laamalif_los": ("uni06440627", "", (117, 166), (46, 14), 2.2),      # Laam: van boven omlaag, en naar links weg
    "miem_los": ("م", "", (21, 51), "laag", 1.5),            # een rondje, en dan recht omlaag
    "miem_begin": ("م", ".init", (37, 31), "links", 1.5),    # begint op de regel: met de klok mee rond, en door naar zijn buur
    "miem_midden": ("م", ".medi", "rechts", "links", 2.5),   # over de top, van boven naar beneden rond, en nog eens over de top
    "miem_eind": ("م", ".fina", "rechts", "laag", 2.5),
    "sien_los": ("س", "", "hoog", (27, 13), 2.2),            # drie hobbels, en dan een kom
    "sien_begin": ("س", ".init", "hoog", "links", 2.2),
    "sien_midden": ("س", ".medi", "rechts", "links", 2.2),
    "sien_eind": ("س", ".fina", "rechts", (27, 13), 2.4),
    "baa_eind": ("ٮ", ".fina", "rechts", "hoog links", 2.2),
    "noen_eind": ("ں", ".fina", "rechts", "hoog links", 2.2),
    "rondje_boven": ("\u0652", "", (17, 194), (8, 192), 0.5),         # rond, zoals een o, en net dicht: het mag ook de andere kant op
    "vogeltje_boven": ("uni0654", "", (37, 191), "links", 1.2),        # een haakje, en dan een streepje eronder langs
}
# De tweede streek van een letter: na de eerste gaat de pen van het papier. Waar hij begint, waar hij ophoudt, en hoeveel hij van de middellijn af mag.
TWEEDE = {
    "kaaf_los": ((78, 107), (42, 57), 2.0),                  # zijn krul
    "kaaf_eind": ((99, 114), (62, 65), 2.0),
    "kaaf_begin": ((127, 151), (15, 93), 2.0),               # zijn arm: van boven, naar de romp toe
    "kaaf_midden": ((131, 166), (18, 99), 2.0),
    "laamalif_los": ((13, 160), (76, 14), 2.2),              # Alif: schuin omlaag, tot in de hoek van Laam
}
# Hier vindt de middellijn de weg niet zelf: hij gaat langs deze punten.
LANGS = {
    "baa_midden": [(41, 42)],
    "daal_los": [(74, 30), (52, 14)],
    "daal_eind": [(100, 30), (83, 104), (86, 60), (70, 22)],
    "kaaf_eind": [(176, 24), (166, 146), (168, 40), (140, 12)],
    "kaaf_midden": [(125, 28), (75, 68), (22, 91), (52, 66), (67, 38), (40, 15)],
    "laam_midden": [(41, 22), (31, 141), (25, 20)],
    "laam_eind": [(108, 22), (96, 141), (102, 20)],
    "laamalif_los": [(112, 120), (103, 60), (88, 38)],       # aan de kant van zijn voet langs het gaatje; Alif gaat er aan de andere kant omheen
    "baa_eind": [(186, 36)],
    "noen_eind": [(120, 36), (127, 0)],
}
# en dit zijn die van de tweede streek
LANGS_2 = {"laamalif_los": [(60, 100), (101, 52), (109, 32), (98, 15)]}
# Een lus zou hij onder het gat door afsnijden: die leggen we met de hand, van het begin af. Van het laatste punt af is het weer de middellijn.
MET_DE_HAND = {
    "waaw_los": [(52, 20), (42, 30), (43, 48), (52, 63), (64, 64), (74, 52), (79, 32), (79, 8)],
    "waaw_eind": [(62, 14), (46, 17), (39, 29), (44, 46), (56, 60), (67, 52), (73, 32), (71, 6)],
    "krul_boven": [(29, 180), (15, 193), (18, 207), (32, 214), (40, 202), (36, 187), (24, 171)],
    "miem_begin": [(39, 43), (48, 62), (60, 69), (70, 58), (73, 38), (64, 22), (46, 27)],
    "miem_midden": [(100, 17), (82, 28), (70, 44), (60, 56), (49, 48), (41, 34), (50, 20), (66, 9), (77, 18), (72, 38), (60, 56), (46, 42)],
    "miem_eind": [(100, 17), (76, 24), (56, 36), (46, 18), (50, -8), (63, -20), (74, -6), (72, 16), (57, 35), (38, 28)],
    "sien_los": [(196, 60), (194, 38), (180, 25), (167, 33), (160, 51), (153, 34), (138, 18), (124, 23), (115, 37), (113, 12)],      # de tanden: omhoog en terug, zonder krulletje
    "sien_begin": [(131, 60), (129, 38), (115, 25), (102, 33), (95, 52), (88, 34), (74, 17), (58, 14), (48, 22), (42, 38), (35, 25), (20, 16)],
    "sien_midden": [(150, 16), (137, 26), (129, 45), (122, 29), (111, 20), (101, 29), (95, 45), (88, 28), (74, 17), (60, 14), (48, 22), (41, 42), (34, 25), (20, 16)],
    "sien_eind": [(212, 16), (200, 26), (193, 45), (186, 28), (175, 19), (165, 28), (158, 45), (151, 28), (138, 17), (124, 22), (115, 36), (113, 12)],
    "rondje_boven": [(4, 189), (-1, 177), (4, 164), (15, 160), (27, 167), (30, 179), (25, 190), (16, 194)],
    "vogeltje_boven": [(31, 203), (18, 199), (7, 186), (12, 175), (28, 174), (45, 181), (28, 173)],
}
LANGE = ("kaaf_eind", "kaaf_midden", "sien_los", "sien_eind", "baa_eind")      # een lange streek met een tand of een stok erin: met elf punten komt hij er niet
# wie op dezelfde romp staat: alleen de puntjes verschillen
PUNTJES = {
    "baa_los": "ب", "taa_los": "ت", "thaa_los": "ث", "noen_los": "ن", "zaaj_los": "ز",
    "baa_begin": "ب", "taa_begin": "ت", "thaa_begin": "ث", "noen_begin": "ن", "jaa_begin": "ي",
    "baa_midden": "ب", "noen_midden": "ن", "taa_midden": "ت", "jaa_midden": "ي", "thaa_midden": "ث",
    "jaa_los": "ي", "jaa_eind": "ي", "dhaal_los": "ذ",
    "baa_eind": "ب", "taa_eind": "ت", "noen_eind": "ن",
}
OP = {"taa_los": "baa_los", "thaa_los": "baa_los", "zaaj_los": "raa_los", "taa_begin": "baa_begin", "thaa_begin": "baa_begin", "noen_begin": "baa_begin", "jaa_begin": "baa_begin",
    "noen_midden": "baa_midden", "taa_midden": "baa_midden", "jaa_midden": "baa_midden", "thaa_midden": "baa_midden", "dhaal_los": "daal_los", "taa_eind": "baa_eind"}
STAART = {"los": "", "begin": ".init", "midden": ".medi", "eind": ".fina", "boven": "", "onder": ""}

font = TTFont(LETTERTYPE)
teken_van, lichtjes = font.getBestCmap(), json.load(open(LICHTJES))


class Omtrek(BasePen):
    """De omtrek van een letter als veelhoeken, in de maten van het lettertype."""
    def __init__(self): super().__init__(font.getGlyphSet()); self.vlakken = []
    def _moveTo(self, p): self.vlakken.append([p])
    def _lineTo(self, p): self.vlakken[-1].append(p)
    def _qCurveToOne(self, a, b):
        p = self.vlakken[-1][-1]
        for t in np.linspace(0, 1, 13)[1:]: self.vlakken[-1].append(tuple((1 - t) ** 2 * p[k] + 2 * t * (1 - t) * a[k] + t * t * b[k] for k in (0, 1)))


def glyf(c, staart=""):
    """De naam van een letter in het lettertype. Heeft een teken geen eigen letter (Laam met Alif samen, het vogeltje), dan staat de naam al in de tabel."""
    return (teken_van[ord(c)] if len(c) == 1 else c) + staart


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
        self.is_ = np.array(beeld).T & ~self._gaten(vlakken)                  # [x, y], y omhoog
        self.ver = distance_transform_edt(self.is_)

    def _gaten(self, vlakken):
        """Het gat in de kop van Waaw, en dat in de oe-krul: het ligt midden in de letter, en de omtrek draait er niet omheen (per beeldlijn geteld). Een lijn die over zichzelf heen loopt,
        zoals de krul doet, draait twee keer: daar is gewoon letter."""
        breed, hoog = self.maat; draait = np.zeros((breed + 1, hoog), int)
        for v in vlakken:
            q = (v - self.nul) * RASTER
            for a, b in zip(q, np.roll(q, -1, 0)):
                laag, top = sorted((a[1], b[1]))
                for y in range(int(np.ceil(laag - 0.5)), int(np.ceil(top - 0.5))):
                    x = a[0] + (y + 0.5 - a[1]) * (b[0] - a[0]) / (b[1] - a[1])
                    draait[int(np.clip(np.ceil(x - 0.5), 0, breed)), y] += 1 if b[1] > a[1] else -1
        leeg = label(np.cumsum(draait, 0)[:breed] == 0)[0]
        return (leeg > 0) & (leeg != leeg[0, 0])                              # buiten de letter is het ook leeg, maar dat is geen gat

    def bij(self, p):
        """Het punt van de vlek dat het dichtst bij p ligt (in letterhonderdsten)."""
        x, y = np.nonzero(self.is_); q = (np.array(p, float) - self.nul) * RASTER
        i = int(np.argmin((x - q[0]) ** 2 + (y - q[1]) ** 2)); return int(x[i]), int(y[i])

    def punt(self, waar):
        """Een uiteinde: `hoog rechts` = het hoogste punt van de rechterhelft; alleen `links` of `rechts` = midden op die rand (daar zit een buur vast). Of een punt in letterhonderdsten."""
        if not isinstance(waar, str): return self.bij(waar)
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

    def weg(self, begin, eind):
        """De weg tussen twee punten van het raster die het verst van de randen blijft (Dijkstra)."""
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
        return weg[::-1]

    def middellijn(self, van, tot, langs=(), met_de_hand=()):
        """Van `van` naar `tot`, midden door de letter: precies, en gladgestreken. `langs`: punten waar hij onderweg langs moet. `met_de_hand`: eerst met een bocht door deze punten."""
        los = lambda p: np.array(p) / RASTER + self.nul
        begin, eind, eerst = self.punt(van), self.punt(tot), np.zeros((0, 2))
        if met_de_hand:
            eerst = bocht([los(begin)] + list(met_de_hand)); begin = self.bij(met_de_hand[-1])
        haltes = [begin] + [self.bij(p) for p in langs] + [eind]; weg = [haltes[0]]
        for a, b in zip(haltes, haltes[1:]): weg += self.weg(a, b)[1:]
        lijn = np.concatenate([eerst, los(weg)])
        if langs or met_de_hand: lijn = verdeel(lijn, int(langs_(lijn)[-1] * 2))      # overal even fijn: anders strijkt hij het ene stuk gladder dan het andere
        kort = lambda waar: 0.0 if waar in ("links", "rechts") and self._dik(waar) > 5.0 or not isinstance(waar, str) and waar == van else SPITS
        return [inkorten(strijk(lijn, keer), kort(van), kort(tot)) for keer in ((4, LUS) if met_de_hand else (9, KRAP if langs else ROND))]


def strijk(lijn, keer):
    for _ in range(keer):
        for stap in (1, 3): lijn = np.concatenate([lijn[:stap], (lijn[:-2 * stap] + 2 * lijn[stap:-stap] + lijn[2 * stap:]) / 4, lijn[-stap:]])
    return lijn


def langs_(lijn): return np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(lijn, axis=0), axis=1))])


def verdeel(lijn, n):
    s = langs_(lijn); t = np.linspace(0, s[-1], n)
    return np.stack([np.interp(t, s, lijn[:, 0]), np.interp(t, s, lijn[:, 1])], 1)


def inkorten(lijn, voor, na):
    s = langs_(lijn); return lijn[(s >= voor) & (s <= s[-1] - na)]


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


def punten(lijn, mag, hoogstens=11):
    """Zo weinig mogelijk punten waarmee de bocht nergens verder dan `mag` van de middellijn komt, in hele letterhonderdsten."""
    lijn = verdeel(lijn, 160)
    for n in range(2, hoogstens + 1):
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


def zet_puntjes(sleutel):
    """Het midden van elk puntje van een letter, van rechts naar links, de onderste rij eerst. Waar ze horen staat al in de tabel van de lichtjes."""
    p = np.array(lichtjes[PUNTJES[sleutel]][sleutel.rsplit("_", 1)[1]]["lichtjes"]) * font["head"].unitsPerEm * MAAT
    p = p.mean(0) + (p - p.mean(0)) * RUIM[sleutel.rsplit("_", 1)[1]]
    return sorted(np.round(p).tolist(), key=lambda q: (round(q[1] / 12), -q[0]))


def tekst(p): return " ".join("%g,%g" % tuple(q) for q in np.atleast_2d(p))


def leg_streken(sleutel):
    """De streken van een romp, als punten; en hoe goed ze op de letter liggen."""
    c, staart, van, tot, mag = ROMPEN[sleutel]; vlek = Vlek(omtrek(glyf(c, staart))); uit, zegt = [], []
    hoe = [(van, tot, mag, LANGS.get(sleutel, ()), MET_DE_HAND.get(sleutel, ()))]
    if sleutel in TWEEDE: hoe.append(TWEEDE[sleutel] + (LANGS_2.get(sleutel, ()), ()))
    for nr, (van, tot, mag, langs, met_de_hand) in enumerate(hoe):
        lijn, rond = vlek.middellijn(van, tot, langs, met_de_hand); p = punten(rond, mag, 15 if sleutel in LANGE else 11); uit.append(p); f = fout(p, lijn)
        zegt.append("%-15s %d punten, van de middellijn af: gemiddeld %.1f, hoogstens %.1f; halve dikte van de letter %.1f" % (sleutel + " (2)" * nr, len(p), f.mean(), f.max(), np.median([vlek.ver[tuple(((q - vlek.nul) * RASTER).astype(int))] for q in verdeel(lijn, 40)]) / RASTER))
    return uit, "\n".join(zegt)


def maak():
    with ProcessPoolExecutor() as hulp: gelegd = dict(zip(ROMPEN, hulp.map(leg_streken, ROMPEN)))
    for _, zegt in gelegd.values(): print(zegt)
    uit = {}
    for sleutel in list(ROMPEN) + [s for s in PUNTJES if s not in ROMPEN]:
        uit[sleutel] = " / ".join([tekst(p) for p in gelegd[OP.get(sleutel, sleutel)][0]] + [tekst(p) for p in (zet_puntjes(sleutel) if sleutel in PUNTJES else [])])
    return uit


def vel(streken, pad):
    """Een vel om te bekijken: klopt elke streek met de letter eronder?"""
    k, vak, per = 3.0, (800, 900), 6
    beeld = Image.new("RGB", (vak[0] * per, vak[1] * -(-len(streken) // per)), "#fffaf0"); d = ImageDraw.Draw(beeld, "RGBA")
    for nr, (sleutel, tekst_) in enumerate(streken.items()):
        o = np.array([nr % per * vak[0] + 90, nr // per * vak[1] + {"boven": 890, "onder": 60}.get(sleutel.rsplit("_", 1)[1], 560)])
        naar = lambda p: [tuple(q) for q in np.atleast_2d(p) * (k, -k) + o]
        letter, vorm = sleutel.rsplit("_", 1)
        glyf_ = glyf(PUNTJES.get(sleutel) or ROMPEN[sleutel][0], STAART[vorm])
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
    if "--alleen-vel" in sys.argv: vel(json.load(open(UIT))["letters"], sys.argv[-1]); sys.exit()
    streken = maak()
    with open(UIT, "w") as f: f.write('{"letters": {\n' + ",\n".join(' "%s": "%s"' % s for s in streken.items()) + "\n}}\n")
    print("letters.json: %d vormen" % len(streken))
    if "--vel" in sys.argv: vel(streken, sys.argv[sys.argv.index("--vel") + 1])
