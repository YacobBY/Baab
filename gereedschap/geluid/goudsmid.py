# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 5, bij de goudsmid (hoofdstukje 23): alles wat er glimt, rolt en tikt, en de stille winkel zelf, met een klok. De plons en Dana zijn er al. Een recept werkt zoals in effecten.py."""
from klank import *
from effecten import klank, hout_, bel_, tikje
from sfeer import laag, golven, traag
from stad import plank_

@klank("goud_glim", "ding", "iets van goud glimt: twee heldere tikjes, laag en rond genoeg om warm te zijn")
def _(r): return galm(rij(0.7, (bel_(1175, 0.45), 0, 0.8), (bel_(1568, 0.5), 0.09, 0.6)), 0.15)
@klank("kaartje_om", "ding", "een kartonnen kaartje draait om aan zijn touwtje")
def _(r): return rij(0.32, (ruisglij(0.13, r, glij(0.13, 900, 2300), 0.7) * bol(0.13, 0.5, 0.4), 0, 0.8), (hout_(620, 0.05, r), 0.14, 0.5), (hout_(560, 0.04, r), 0.21, 0.2))
@klank("lepel_tinkt", "ding", "lepels in een beker tikken tegen elkaar")
def _(r): return galm(rij(0.7, *[(staven(0.3, [(h, 1, 0.22), (h * 2.7, 0.4, 0.1)]) * lijn(0.3, (0, 0), (0.008, 1), (1, 1)), t, s) for h, t, s in ((1420, 0, 0.8), (1610, 0.08, 0.6), (1290, 0.19, 0.5), (1530, 0.27, 0.25))]), 0.12)
@klank("lepel_valt", "ding", "een lepel valt op steen, stuitert, en ligt stil")
def _(r):
    uit = np.zeros(n_(1.1))
    for t, s in ((0.32, 1.0), (0.56, 0.55), (0.68, 0.35), (0.76, 0.24), (0.81, 0.16), (0.85, 0.1)):
        h = r.uniform(1250, 1500); leg(uit, staven(0.3, [(h, 1, 0.2), (h * 1.9, 0.5, 0.12), (h * 3.1, 0.2, 0.05)]) + rij(0.3, (tikje(r), 0, 0.5)), t, s)
    leg(uit, ruisglij(0.3, r, glij(0.3, 700, 1500), 0.7) * bol(0.3, 0.6, 0.3), 0, 0.15); return galm(uit, 0.12)
@klank("bal_rolt", "ding", "een zware gladde bal rolt over hout")
def _(r):
    d = 0.7; t = np.arange(n_(d)) / HZ
    return (ruis(d, r, 120, 900, -3) * (0.6 + 0.4 * np.sin(2 * np.pi * 11 * t)) + 0.35 * toon(glij(d, 150, 210), (1, 0.4, 0.2))) * bol(d, 0.3, 0.2)
@klank("bal_stuit", "ding", "de gouden bal stuit op een tree: laag en rond, met een zweem van een bel")
def _(r): return galm(rij(0.6, (staven(0.45, [(392, 1, 0.3), (1080, 0.35, 0.16), (2110, 0.1, 0.06)]), 0, 1), (hout_(170, 0.08, r), 0, 0.8)), 0.12)
@klank("klok_tik", "ding", "de klok aan de muur tikt twee keer")
def _(r): return rij(0.75, (hout_(1050, 0.05, r), 0, 0.8), (hout_(820, 0.05, r), 0.5, 0.7))
@klank("lamp_flakkert", "ding", "een vlam waait bijna uit, en komt weer overeind")
def _(r):
    d = 0.6; t = np.arange(n_(d)) / HZ
    return ruis(d, r, 160, 1300, -3) * bol(d, 0.3, 0.4) * (0.55 + 0.45 * np.sin(2 * np.pi * 17 * t + 3 * np.sin(2 * np.pi * 3 * t)))
@klank("belletjes", "ding", "drie gouden belletjes, klein, middel en groot, door elkaar")
def _(r): return galm(rij(1.3, *[(bel_(h, 0.7), t, s) for h, t, s in ((1568, 0, 0.5), (1175, 0.1, 0.6), (880, 0.2, 0.7), (1568, 0.33, 0.3), (1175, 0.45, 0.35), (880, 0.56, 0.3))]), 0.15, 0.5)
@klank("streepje_weg", "licht", "een sliertje stof waait weg: een veeg met een spons, en een zucht")
def _(r): return rij(0.6, (ruisglij(0.16, r, glij(0.16, 700, 1700), 0.7) * bol(0.16, 0.4, 0.5), 0, 0.8), (ruisglij(0.38, r, glij(0.38, 1500, 3200), 0.5) * bol(0.38, 0.2, 0.7), 0.13, 0.5), (toon(glij(0.12, 500, 900), (1, 0.2)) * omhul(0.12, 0.004, 0.14), 0.12, 0.3))
@klank("winkel_glimt", "licht", "de hele winkel begint te glimmen, ding voor ding")
def _(r): return galm(rij(1.6, *[(bel_(h, 0.55), 0.15 * i, 0.75 - 0.06 * i) for i, h in enumerate((784, 988, 1175, 1480, 1568))]), 0.2, 0.7)
@klank("planken_klik", "ding", "twee stukjes plank schuiven tegen elkaar, en passen: klik")
def _(r): return rij(0.5, (ruisglij(0.14, r, glij(0.14, 500, 900), 0.6) * bol(0.14, 0.7, 0.2), 0, 0.5), (plank_(r, 210, 40, 0.25), 0.13, 1), (hout_(980, 0.05, r), 0.135, 0.7))
@klank("bril_piept", "ding", "een spons over een brillenglas: piep, piep")
def _(r):
    uit = np.zeros(n_(0.8))
    for t, a, b in ((0, 780, 1180), (0.34, 860, 1320)):
        d = 0.24; f = glij(d, (0, a), (0.6, b), (1, b * 0.93)) * (1 + 0.018 * np.sin(2 * np.pi * 38 * np.arange(n_(d)) / HZ))
        leg(uit, (toon(f, (1, 0.35, 0.18)) + 0.15 * ruis(d, r, 600, 2400, -3)) * bol(d, 0.3, 0.35), t, 0.7)
    return galm(uit, 0.08)
@klank("pet_vliegt", "ding", "ver weg blaast iemand: ffff, en een pet wappert voorbij")
def _(r):
    d = 1.5; t = np.arange(n_(d)) / HZ; uit = ruis(d, r, 600, 5200, -3) * lijn(d, (0, 0), (0.1, 1), (0.4, 0.75), (0.62, 0.12), (1, 0)) * 0.6
    leg(uit, ruis(1.0, r, 250, 1500, -3) * bol(1.0, 0.4, 0.5) * (0.5 + 0.5 * np.sin(2 * np.pi * 9 * t[:n_(1.0)])), 0.45, 0.7); return galm(uit, 0.15)
@klank("zand_op", "ding", "zand schuift omhoog en rolt opzij: er graaft iemand", keer=2)
def _(r, i):
    d = 0.75; uit = ruis(d, r, 300, 2600, -3) * bol(d, 0.35, 0.45) * 0.6
    for _ in range(26): leg(uit, tikje(r, 0.012, 500, 3500), r.uniform(0.08, 0.68), r.uniform(0.08, 0.35))
    for k in range(3): leg(uit, ruisglij(0.14, r, glij(0.14, 420, 900), 0.8) * bol(0.14, 0.5, 0.4), (0.05, 0.27, 0.48)[k] + 0.02 * i, 0.7)
    return uit

@laag("goudsmid", "de winkel van de goudsmid: een klok die tikt, en achter de winkel de zee", 16.0, 3.0)
def _(r, D):
    uit = 0.75 * filter_(golven(r, D), 'low', 800, 1) + 0.12 * ruis(D, r, 330, 1100, -2) * traag(r, D, 0.7, 1, 2)
    # een tik per seconde: zestien passen er precies in een ronde, dus over de naad heen loopt de klok door
    for k in range(int(D) + 1): leg(uit, hout_(760 if k % 2 else 940, 0.045, toeval('klok%d' % (k % 2))), k, 0.34)
    return uit
