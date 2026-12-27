# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 7, de laatste nacht (hoofdstukje 35): het feest op de kade, en de werkplaats. De trommel, de tonen en de lamp zijn er al (torenspel.py, dik.py). Een recept werkt zoals in effecten.py.

`feest` is een laag die over die van de plek heen klinkt (Geluid.lus("feest")): het liedje van de stad, alle achtentwintig tonen, op harp en speeldoos, met een trommel en een rinkelbom. Een tel duurt TEL,
net als in spel/plekken/kade/schaduwdans.gd: zo hupt iedereen in de maat."""
from klank import *
from effecten import klank, tikje, bel_
from stad import harp, klokspel, speeldoos, bas, hz, hout_, G3, D4, G4
import stad, tuin, markt, strandpoort, bakker, keel, dik, sfeer

TEL = 0.46
LIED = [q for m in (stad, tuin, markt, strandpoort, bakker, keel, dik) for q in m.LIEDJE]          # achtentwintig tonen, per verhaal vier: lang, kort, kort, lang
RONDE = TEL * 32                                                                                    # zeven keer vier tellen, en vier tellen alleen trommel

def _dun(m):
    """De heel lage tonen een octaaf hoger: op een feest zingt iedereen mee."""
    return m if m >= 55 else m + 12

@sfeer.laag("feest", "het feest op de kade: het liedje van de stad, met een trommel, ver weg genoeg om bij te praten", RONDE, 2.0)
def _(r, D):
    x = np.zeros(n_(D)); t = -TEL * 4
    def zing(begin):
        t = begin
        for m, l in LIED:
            if 0 <= t < D: leg(x, harp(_dun(m), 1, 0.5, r), t, 0.9); leg(x, speeldoos(_dun(m) + (12 if m < 79 else 0), 1, 0.2, r), t, 0.6)
            t += l * TEL
    zing(0.0); zing(RONDE)                                          # het begin van de volgende ronde ligt over het eind van deze
    for k in range(int(D / TEL) + 1):
        s = k * TEL
        if k % 2 == 0: leg(x, toon(glij(0.3, (0, 190), (0.08, 128), (1, 118)), (1, 0.5, 0.2)) * omhul(0.3, 0.003, 0.24), s, 0.62)
        else: leg(x, toon(glij(0.16, 330, 262), (1, 0.4)) * omhul(0.16, 0.003, 0.12), s, 0.30)
        for h in (0.5,) if k % 4 != 3 else (0.5, 0.75):              # de rinkelbom, ertussenin
            for _i in range(3): leg(x, bel_(r.uniform(2100, 2900), 0.07) * 0.5, s + h * TEL + r.uniform(0, 0.012), 0.06)
        if k % 4 == 0: leg(x, bas(G3 if k % 8 == 0 else D4 - 12, 1.2, 0.5, r), s, 0.7)
    return x

@klank("slinger_ritselt", "ding", "papieren slingers in een kist: ritsel, ritsel")
def _(r):
    uit = np.zeros(n_(0.8))
    for i in range(16): leg(uit, ruis(0.035, r, 1200, 5200, -2) * omhul(0.035, 0.003), 0.04 * i + r.uniform(0, 0.02), r.uniform(0.25, 0.9) * np.sin(np.pi * (i + 1) / 18))
    return uit
@klank("lamp_langs", "licht", "de lamp van de toren glijdt langs het raam: een zachte zwaai van licht")
def _(r):
    d = 1.8; uit = ruisglij(d, r, glij(d, (0, 320), (0.5, 900), (1, 360)), 0.6) * bol(d, 0.5, 0.5) * 0.5
    for k, m in enumerate((G4, D4 + 12, G4 + 12)): leg(uit, klokspel(m, 1, 0.3, r)[:n_(0.9)], 0.45 + 0.16 * k, 0.4)
    return galm(uit, 0.25, 0.9)
@klank("plankje_aan", "licht", "een plankje boven de haven licht op: ting, en het touw kraakt")
def _(r): return galm(rij(0.9, (klokspel(G4 + 12, 1, 0.5, r)[:n_(0.8)], 0, 0.9), (hout_(210, 0.1, r), 0.05, 0.4), (hout_(170, 0.12, r), 0.22, 0.3)), 0.2, 0.6)
@klank("leeuw_leunt", "ding", "een grote leeuwenkop komt door een raampje: schuif, en het hout kraakt")
def _(r):
    uit = np.zeros(n_(1.0)); leg(uit, ruisglij(0.6, r, glij(0.6, 380, 760, 420), 0.7) * bol(0.6, 0.4, 0.5), 0, 0.8)
    for i in range(5): leg(uit, hout_(r.uniform(130, 230), 0.09, r), 0.32 + 0.09 * i, 0.7 - 0.1 * i)
    return galm(uit, 0.12, 0.3)
