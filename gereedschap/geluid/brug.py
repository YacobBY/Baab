# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 5, bij de brug en op de berg (hoofdstukje 22): kettingen, een brug die zakt en neerkomt, een broodmand die kraakt, zand dat schuift, wind over de berg, en een bel die nog maar half klinkt.
Het luiden zelf staat in luiden.py; de lagen `brug` en `berg` in sfeer.py. Een recept werkt zoals in effecten.py."""
from klank import *
from effecten import klank, hout_
from huis import ongelijk_

def schakel_(r, hz): return staven(0.12, ((hz, 1, 0.09), (hz * 1.62, 0.6, 0.06), (hz * 2.7, 0.25, 0.035))) + 0.5 * ruis(0.12, r, 900, 3600, -3) * omhul(0.12, 0.001, 0.03)

@klank("kettingen", "ding", "twee zware kettingen rammelen, en de brug blijft staan waar hij staat")
def _(r):
    uit = np.zeros(n_(0.9))
    for i, t in enumerate(np.cumsum(r.uniform(0.035, 0.085, 11))): leg(uit, schakel_(r, r.uniform(620, 1150)), t, (0.9 - 0.05 * i) * r.uniform(0.6, 1))
    leg(uit, hout_(150, 0.16, r), 0.05, 0.45)
    return galm(uit, 0.12, 0.35, 2600)
@klank("brug_zakt", "ding", "krrr: de kettingen lopen los, schakel voor schakel, en de brug zakt")
def _(r):
    d = 1.9; uit = np.zeros(n_(d)); t = 0.05
    while t < d - 0.2:                                                             # eerst langzaam, dan sneller
        v = t / d; leg(uit, schakel_(r, r.uniform(500, 820) * (1 - 0.25 * v)), t, r.uniform(0.45, 0.8) * (0.7 + 0.3 * v)); t += lerp_(0.105, 0.05, v) * r.uniform(0.85, 1.15)
    kreun = toon(glij(d, (0, 168), (0.4, 142), (1, 104)) * (1 + 0.03 * ongelijk_(r, d, 24)), (0.5, 0.7, 0.6, 0.45, 0.35, 0.25, 0.16, 0.1)) * bol(d, 0.15, 0.2)
    leg(uit, filter_(kreun, 'low', 1500, 1), 0, 0.22)
    return galm(uit, 0.14, 0.4, 2400)
def lerp_(a, b, t): return a + (b - a) * min(1.0, max(0.0, t))
@klank("brug_plof", "ding", "de brug ligt: een zware plof van hout op steen, en de planken veren na")
def _(r):
    uit = np.zeros(n_(0.8))
    leg(uit, hout_(118, 0.3, r), 0, 1.0); leg(uit, ruis(0.22, r, 90, 900, -5) * omhul(0.22, 0.003, 0.2), 0, 0.9); leg(uit, hout_(236, 0.16, r), 0.008, 0.55)
    leg(uit, hout_(262, 0.12, r), 0.17, 0.3); leg(uit, hout_(284, 0.1, r), 0.3, 0.16)
    for t in (0.06, 0.12, 0.2): leg(uit, schakel_(r, r.uniform(600, 900)), t, 0.14)
    return galm(uit, 0.2, 0.5, 2000)
@klank("mand_kraakt", "ding", "een rieten mand kraakt: er beweegt iets in", keer=2)
def _(r, i):
    d = 0.62; uit = np.zeros(n_(d)); t = 0.02
    while t < d - 0.1:
        leg(uit, staven(0.03, ((r.uniform(720, 1250), 1, 0.02), (r.uniform(1500, 2300), 0.4, 0.012))) + 0.4 * ruis(0.03, r, 900, 3800, -2) * omhul(0.03, 0.001, 0.02), t, r.uniform(0.2, 0.9) * np.sin(np.pi * min(1, t / d + 0.15)))
        t += r.exponential((0.021, 0.026)[i]) + 0.006
    leg(uit, ruis(0.3, r, 500, 2400, -3) * bol(0.3, 0.4, 0.4), 0.15, 0.12)
    return uit
@klank("zand_schuift", "natuur", "een hoopje zand schuift opzij: sssjjj, en er rollen korrels achteraan", keer=2)
def _(r, i):
    d = (0.85, 0.75)[i]
    uit = ruis(d, r, 500, 3600, -3.5) * bol(d, 0.35, 0.5) * np.clip(1 + 0.45 * ongelijk_(r, d, 30), 0.2, 2) * 0.8
    leg(uit, ruis(d * 0.7, r, 120, 500, -3) * bol(d * 0.7, 0.3, 0.6), 0.04, 0.35)
    for t in r.uniform(0.3, 1.0, 16) * d * 0.94: leg(uit, ruis(0.008, r, 1200, 4200, -2) * omhul(0.008, 0.0006), t, r.uniform(0.15, 0.5))
    return uit
@klank("wind_berg", "natuur", "de wind waait om de top van de berg: hoe-oe, hol en van ver")
def _(r):
    d = 1.8; f = glij(d, (0, 420), (0.35, 760), (0.6, 640), (0.8, 700), (1, 430))
    x = ruisglij(d, r, f, 0.22) + 0.5 * ruisglij(d, r, f * 1.5, 0.35)
    return galm(x * bol(d, 0.35, 0.45), 0.35, 0.8, 2200)
@klank("bel_dof", "ding", "de bel wiebelt in de wind, en de klepel raakt hem maar half: dj, dj")
def _(r):
    uit = np.zeros(n_(0.75))
    for t, s, h in ((0.0, 1.0, 523.3), (0.27, 0.6, 519.0)):                       # dezelfde noten als de toon van Djiem, een octaaf lager
        leg(uit, staven(0.42, ((h, 1, 0.34), (h * 1.19, 0.32, 0.22), (h * 2.0, 0.5, 0.2), (h * 2.74, 0.2, 0.1))), t, s)
        leg(uit, ruis(0.02, r, 700, 3000, -3) * omhul(0.02, 0.001, 0.015), t, 0.35 * s)
    return galm(uit, 0.2, 0.6, 2200)
