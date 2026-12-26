# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 3, in de leeszaal: het elastiek van het grote boek, boeken die omvallen, lampen, het gordijn, het bord dat omdraait, de koektrommel, de pen en de sok in de toeter. En de laag van die
plek: bijna niets. Een recept werkt zoals in effecten.py. De snurk van de leeuw staat in trap.py.
"""
from klank import *
import effecten as F
from effecten import klank, bel_, hout_, tikje
from sfeer import laag, traag, strooi
from stad import hz, plank_, klink_, kreun_, D4, G4, B4, D5, G5
from huis import tijd_, ongelijk_, blik_

def papier_(r, d, van, tot):
    """Een groot vel dat beweegt: lucht, en heel fijn geknisper."""
    x = ruisglij(d, r, glij(d, (0, van), (0.6, tot), (1, van)), 0.9) * bol(d, 0.35, 0.4)
    for _ in range(int(70 * d)): l = r.uniform(0.002, 0.006); leg(x, ruis(l, r, 1400, 6500, -1) * omhul(l, 0.0005), r.uniform(0.0, d * 0.9), r.uniform(0.1, 0.5))
    return x

# ================================================================== het grote boek
@klank("elastiek", "grap", "het elastiek van het boek springt los: tjoing")
def _(r):
    d = 0.62; t = tijd_(d); f = 196 * (1 + 0.5 * np.exp(-t * 16)) * (1 + 0.035 * np.sin(2 * np.pi * 13 * t) * np.exp(-t * 3.5))
    veer = toon(f, (1, 0.7, 0.45, 0.4, 0.22, 0.14, 0.08)) * omhul(d, 0.002, 0.5) * (0.75 + 0.25 * np.cos(2 * np.pi * 26 * t))
    return galm(rij(0.8, (tikje(r, 0.012, 700, 5000), 0, 0.9), (veer, 0.004, 0.55), (ruisglij(0.18, r, glij(0.18, 700, 2300), 0.6) * bol(0.18, 0.4, 0.4), 0.02, 0.35)), 0.12, 0.4)
@klank("boek_open", "ding", "een heel dik boek valt open: de kaft gaat om, bladzijden ritselen, en plof")
def _(r):
    uit = np.zeros(n_(1.7)); leg(uit, filter_(kreun_(r, 0.42, 40, 70), 'low', 1500, 1), 0, 0.22); leg(uit, papier_(r, 0.5, 500, 1300), 0.16, 0.55)
    leg(uit, plank_(r, 88, 22, 0.5), 0.58, 0.85); leg(uit, ruis(0.3, r, 110, 1500, -4) * omhul(0.3, 0.006, 0.3), 0.58, 1.1)      # honderden bladzijden tegelijk
    t = 0.72
    for i in range(6): leg(uit, papier_(r, 0.12, 800, 1500 + 90 * i), t, 0.30 * 0.8 ** i); t += 0.085 + 0.012 * i      # en de laatste paar waaien na
    return galm(uit, 0.18, 0.7)
@klank("boeken_om", "grap", "er vallen boeken om, een voor een: tok, tok, tok", keer=2)
def _(r, i):
    uit = np.zeros(n_(1.15)); t = 0.03
    for k in range((4, 5)[i]): s = 1 - 0.13 * k; leg(uit, plank_(r, r.uniform(190, 250), 46, 0.2), t, 0.7 * s); leg(uit, papier_(r, 0.07, 900, 1700), t + 0.01, 0.4 * s); t += (0.19, 0.16)[i] * (1 + 0.05 * k)
    return galm(uit, 0.16, 0.5)
@klank("pen_krast", "ding", "een pen krast over papier: drie woorden, en een punt", keer=2)
def _(r, i):
    uit = np.zeros(n_(1.4)); t = 0.02
    for lang in ((0.30, 0.22, 0.34), (0.2, 0.36, 0.24))[i]:
        tt = tijd_(lang); hand = 0.35 + 0.65 * np.abs(np.sin(2 * np.pi * (5.2 + i) * tt + r.uniform(0, 3)))      # elke haal van de hand
        leg(uit, ruisglij(lang, r, 2100 * np.exp(0.22 * ongelijk_(r, lang, 900)), 0.7) * hand * bol(lang, 0.12, 0.15), t, 0.5); t += lang + 0.09
    leg(uit, tikje(r, 0.012, 900, 4200), t + 0.02, 0.8); return galm(uit, 0.06, 0.25)

# ================================================================== lampen, gordijn en het bord met twee kanten
@klank("lamp_aan", "licht", "een lamp gaat aan: tik, en een warme toon; elke volgende een treetje hoger", keer=4)
def _(r, i):
    m = (G4, B4, D5, G5)[i]
    return galm(rij(1.0, (klink_(r, 1100, 0.03), 0, 0.10), (bel_(hz(m), 0.7), 0.03, 0.22), (toon(np.full(n_(0.8), hz(m - 12)), (1, 0.35, 0.12)) * bol(0.8, 0.12, 0.8), 0.03, 0.14)), 0.22, 0.8)
def ringen_(r, d, hoeveel, sterk=0.12):
    uit = np.zeros(n_(d + 0.1))
    for t in np.sort(r.uniform(0, d, hoeveel)): leg(uit, klink_(r, r.uniform(1500, 2100), 0.035), t, sterk * r.uniform(0.4, 1))
    return uit
@klank("gordijn_dicht", "ding", "zoef: een zwaar gordijn valt dicht, met koperen ringen aan de stang")
def _(r):
    d = 0.5; stof = ruisglij(d, r, glij(d, (0, 420), (0.6, 1150), (1, 520)), 0.9) * bol(d, 0.55, 0.3)
    return galm(rij(1.0, (stof, 0, 0.9), (ringen_(r, 0.42, 9), 0.03, 1.0), (ruis(0.24, r, 90, 900, -4) * omhul(0.24, 0.012, 0.24), 0.46, 1.3)), 0.14, 0.5)
@klank("gordijn_open", "ding", "en het gaat weer open")
def _(r):
    d = 0.44; return galm(rij(0.75, (ruisglij(d, r, glij(d, (0, 520), (0.5, 1300), (1, 900)), 0.9) * bol(d, 0.3, 0.5), 0, 0.75), (ringen_(r, 0.4, 9), 0.0, 1.0)), 0.14, 0.4)
@klank("bord_draait", "ding", "een bord aan twee kettinkjes draait om: krrr, tik")
def _(r):
    uit = rij(0.8, (filter_(kreun_(r, 0.4, 24, 60, 38), 'low', 1100, 2), 0, 0.42), (ringen_(r, 0.42, 7, 0.10), 0.02, 1.0)); leg(uit, hout_(430, 0.09, r), 0.44, 0.6); leg(uit, hout_(455, 0.06, r), 0.53, 0.2); return galm(uit, 0.12, 0.4)

# ================================================================== de koektrommel, en wie er door het luikje wil
@klank("trommel_rammel", "ding", "er zit iets in de koektrommel, en het wil eruit", keer=2)
def _(r, i):
    uit = np.zeros(n_(0.75)); t = 0.0
    for k in range((6, 5)[i]): leg(uit, blik_(410, 0.1, 31), t, r.uniform(0.35, 0.7)); leg(uit, ruis(0.05, r, 250, 1500, -3) * omhul(0.05, 0.002), t, 0.5); t += r.uniform(0.07, 0.12)
    return galm(uit, 0.1, 0.3)
@klank("deksel_op", "ding", "het deksel gaat van de trommel, met een plopje lucht")
def _(r): return galm(rij(0.6, (F.LIJST["plop"][3](r), 0, 0.5), (blik_(520, 0.34, 32), 0.03, 0.42)), 0.12, 0.4)
@klank("deksel_dicht", "ding", "en het gaat er weer op: tonk")
def _(r): return galm(rij(0.45, (blik_(350, 0.2, 31), 0, 0.6), (ruis(0.08, r, 150, 1300, -3) * omhul(0.08, 0.002), 0, 1.0)), 0.1, 0.3)
@klank("krabbelt", "dier", "iemand krabbelt aan het luikje, met drie soorten pootjes")
def _(r):
    uit = np.zeros(n_(0.95)); t = 0.0
    for groep in (4, 3, 5):
        for _ in range(groep): l = 0.045; leg(uit, ruisglij(l, r, glij(l, r.uniform(1100, 1500), r.uniform(1700, 2300)), 0.7) * bol(l, 0.2, 0.5), t, r.uniform(0.5, 0.9)); leg(uit, hout_(r.uniform(620, 860), 0.03, r), t, 0.25); t += 0.058
        t += 0.11
    return galm(uit, 0.1, 0.3)

# ================================================================== de sok
@klank("sok_erin", "grap", "een dikke sok vliegt in de mond van de toeter: fwiep, plomp")
def _(r): return galm(rij(0.62, (ruisglij(0.26, r, glij(0.26, 600, 1500, 900), 0.6) * bol(0.26, 0.6, 0.25), 0, 0.6), (ruis(0.14, r, 120, 900, -4) * omhul(0.14, 0.004, 0.14), 0.25, 1.4), (toon(glij(0.1, 230, 150), (1, 0.3)) * omhul(0.1, 0.004, 0.1), 0.25, 0.5)), 0.08, 0.3)
@klank("sok_eruit", "grap", "plop: de sok schiet uit de hoorn")
def _(r): return galm(rij(0.6, (toon(glij(0.13, (0, 170), (0.5, 520), (1, 800)), (1, 0.35, 0.1)) * omhul(0.13, 0.003, 0.16), 0, 1.0), (ruisglij(0.34, r, glij(0.34, 1900, 700), 0.6) * bol(0.34, 0.12, 0.7), 0.05, 0.5)), 0.1, 0.4)

# ================================================================== de laag
@laag("leeszaal", "de leeszaal: bijna niets. Hout dat kraakt, en ver weg slaat iemand een bladzijde om", 16.0, 6.0)
def _(r, D):
    uit = 0.5 * ruis(D, r, 260, 900, -3) * traag(r, D, 0.7, 1, 2)
    strooi(uit, r, 0.28, lambda: filter_(F.LIJST["krak"][3](r), 'low', 900, 1), 0.06, 0.18)
    strooi(uit, r, 0.16, lambda: filter_(galm(papier_(r, 0.42, 700, 1500), 0.4, 0.9, 2400), 'low', 2600, 1), 0.05, 0.09); return uit
