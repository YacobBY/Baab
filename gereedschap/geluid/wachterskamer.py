# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 7, in de kamer van de wachter (hoofdstukje 33): de trommel, de mand aan zijn katrol, de hommel met zijn reuzenschaduw, het rolgordijn, de brillendoos, het bed dat wiebelt, en het snoep.
Een recept werkt zoals in effecten.py, de laag zoals in sfeer.py."""
from klank import *
from effecten import klank, tikje, hout_
from sfeer import laag, traag

@laag("wachterskamer", "hoog in de toren, laat in de middag: een zachte wind om de muur, heel ver de zee, en hout dat af en toe kraakt", 16.0, 3.0)
def _(r, D):
    uit = 0.30 * ruis(D, r, 140, 520, -4) * traag(r, D, 0.35, 1, 2.4) + 0.10 * ruisglij(D, r, 520 * 2 ** traag(r, D, -0.35, 0.35, 2.0), 0.5) * traag(r, D, 0.1, 1, 2.2); t = 1.5 + r.exponential(1.5)
    while t < D - 0.6:                                       # een balk die zich uitrekt in de zon
        for i in range(int(r.integers(2, 5))): leg(uit, filter_(hout_(r.uniform(180, 260), 0.05, r), 'low', 1500, 1), t + i * r.uniform(0.03, 0.07), r.uniform(0.05, 0.12))
        t += 2.2 + r.exponential(2.6)
    return uit

def vel_(hz, d=0.42):
    """Het vel van een trommel: een toon die meteen een stukje zakt, met een doffe klap."""
    return toon(glij(d, (0, hz * 1.5), (0.06, hz * 1.08), (1, hz)), (1, 0.34, 0.16, 0.06)) * omhul(d, 0.002, d * 1.1)
@klank("trommel_tok", "ding", "de stok op de trommel: tok! dik en rond")
def _(r): return galm(rij(0.6, (vel_(174), 0, 1.0), (vel_(277, 0.16), 0, 0.35), (tikje(r, 0.012, 300, 3000), 0, 0.8)), 0.14, 0.4)
@klank("trommel_neer", "ding", "Baba zet de trommel op een krukje: plof, en het vel bromt na")
def _(r): return galm(rij(0.7, (hout_(330, 0.16, r), 0, 1.0), (vel_(174, 0.4), 0.03, 0.35), (tikje(r, 0.012, 500, 3600), 0, 0.8), (hout_(392, 0.1, r), 0.16, 0.5)), 0.1, 0.3)

@klank("katrol", "ding", "een touw loopt over een houten katrol: iep, iep, iep")
def _(r):
    uit = np.zeros(n_(1.3))
    for i in range(4):
        d = 0.2; piep = toon(glij(d, (0, 300 + 8 * i), (0.5, 372 + 8 * i), (1, 330)) * (1 + 0.015 * np.sin(2 * np.pi * 37 * np.arange(n_(d)) / HZ)), (0.5, 0.35, 0.22, 0.1)) * bol(d, 0.35, 0.45)
        leg(uit, piep, 0.05 + i * 0.29, 0.34); leg(uit, hout_(210, 0.05, r), 0.24 + i * 0.29, 0.3)
    leg(uit, ruis(1.2, r, 300, 1800, -4) * bol(1.2, 0.1, 0.2), 0, 0.4); return galm(uit, 0.08, 0.25)
@klank("mand_plof", "ding", "het touw staat stil, en de mand zakt een stukje: riet dat kraakt")
def _(r):
    uit = np.zeros(n_(0.8))
    for i in range(12): leg(uit, ruis(0.014, r, 700, 3600) * omhul(0.014, 0.001), 0.02 + 0.03 * i + r.uniform(0, 0.02), 0.25 + 0.4 * r.uniform())
    leg(uit, hout_(150, 0.16, r), 0.1, 0.8); return galm(uit, 0.08, 0.2)
@klank("schild_rolt", "dier", "een schild rolt over een vensterbank, en komt op vier poten terecht")
def _(r):
    uit = np.zeros(n_(1.2))
    for i, t in enumerate((0, 0.13, 0.25, 0.36, 0.46)): leg(uit, hout_(220 - 12 * i, 0.09, r), t, 0.5)
    leg(uit, ruisglij(0.5, r, glij(0.5, 300, 520), 0.6) * bol(0.5, 0.2, 0.3), 0, 0.4)
    for i, t in enumerate((0.72, 0.8, 0.9, 0.97)): leg(uit, hout_(140 + 9 * i, 0.12, r), t, 0.8 - 0.12 * i)
    return galm(uit, 0.1, 0.25)

def zoem_(d, hz, r, diep=0.35):
    """Vleugels: een lage toon met veel boventonen, die trilt en zweeft."""
    t = np.arange(n_(d)) / HZ; f = hz * (1 + 0.018 * np.sin(2 * np.pi * 5.3 * t) + 0.012 * np.sin(2 * np.pi * 8.9 * t + 1))
    return filter_(toon(f, (1, 0.7, 0.5, 0.34, 0.24, 0.16, 0.1)), 'low', 1500, 1) * (1 - diep + diep * np.sin(2 * np.pi * 21 * t) ** 2)
@klank("hommel_zoemt", "dier", "Zafir de hommel zoemt een rondje: laag, dik en dichtbij")
def _(r): d = 1.5; return zoem_(d, glij(d, (0, 104), (0.35, 128), (0.7, 112), (1, 120)), r) * lijn(d, (0, 0), (0.12, 0.8), (0.45, 1), (0.8, 0.7), (1, 0))
@klank("hommel_schaduw", "dier", "ergens in de kamer zoemt iets heel laags, en je ziet nog niet wat")
def _(r): d = 2.4; return galm(zoem_(d, glij(d, (0, 82), (0.4, 92), (1, 84)), r, 0.5) * bol(d, 0.35, 0.4), 0.25, 0.8)

@klank("gordijn_rolt", "ding", "een rolgordijn: rrrt, en een tikje van het houten latje")
def _(r):
    uit = np.zeros(n_(0.75))
    for i in range(16): leg(uit, tikje(r, 0.007, 900, 3800), 0.01 + 0.45 * (i / 16) ** 0.85, 0.35 + 0.02 * i)
    leg(uit, ruisglij(0.5, r, glij(0.5, 500, 1100), 0.6) * bol(0.5, 0.2, 0.2), 0, 0.5); leg(uit, hout_(330, 0.12, r), 0.5, 0.8); return galm(uit, 0.08, 0.2)
@klank("doos_zwaait", "ding", "een doos zwaait aan een haakje, en tikt tegen de muur")
def _(r): return galm(rij(0.75, (staven(0.2, [(620, 0.3, 0.1), (934, 0.2, 0.08)]), 0, 0.5), (hout_(262, 0.1, r), 0.2, 0.8), (hout_(247, 0.1, r), 0.52, 0.45)), 0.08, 0.2)
@klank("doos_springt", "ding", "de brillendoos springt open: klak, en een pufje stof")
def _(r): return galm(rij(0.9, (hout_(370, 0.09, r), 0, 1.0), (tikje(r, 0.008, 900, 4200), 0, 0.7), (ruis(0.6, r, 400, 2600, -4) * lijn(0.6, (0, 0), (0.12, 1), (0.5, 0.4), (1, 0)), 0.08, 0.7)), 0.08, 0.25)
@klank("bril_plof", "grap", "de bril zakt van zijn kop op zijn neus: tjoep, tik")
def _(r): return rij(0.6, (toon(glij(0.2, (0, 760), (1, 330)), (1, 0.2)) * bol(0.2, 0.2, 0.3), 0, 0.5), (staven(0.25, [(1180, 0.5, 0.16), (1770, 0.25, 0.1)]), 0.2, 0.55), (hout_(294, 0.08, r), 0.2, 0.7))

@klank("schelp_wiebelt", "ding", "een grote schelp wiebelt op een houten vloer: klok, klok, klok")
def _(r): return galm(rij(1.1, *[(filter_(rij(0.2, (staven(0.16, [(h, 1, 0.14), (h * 2.42, 0.4, 0.07), (h * 3.1, 0.12, 0.08)], 0.006), 0.002, 1)), 'low', 3400, 1), t, s) for h, t, s in ((370, 0.05, 1), (415, 0.36, 0.75), (370, 0.62, 0.5), (415, 0.82, 0.3))]), 0.1, 0.3)
@klank("plank_stof", "grap", "je blaast over een stoffige plank: fff")
def _(r): return ruis(0.6, r, 500, 3200, -4) * lijn(0.6, (0, 0), (0.15, 1), (0.6, 0.4), (1, 0))
@klank("snoepdoos_wip", "ding", "het deksel van een blikken doos wipt op: tik, tik, en er rammelt iets lekkers")
def _(r):
    uit = np.zeros(n_(0.6))
    for t, h in ((0.02, 494), (0.3, 440)): leg(uit, staven(0.2, [(h, 0.7, 0.14), (h * 2.6, 0.3, 0.08)]), t, 0.8)
    for i in range(6): leg(uit, hout_(r.uniform(520, 760), 0.03, r), 0.08 + i * 0.045, 0.22)
    return galm(uit, 0.08, 0.2)
@klank("snoepje", "ding", "een snoepje springt uit de doos: poep, met een ritsel van papier")
def _(r): return rij(0.45, (toon(glij(0.12, (0, 420), (1, 840)), (1, 0.25)) * omhul(0.12, 0.003, 0.14), 0, 0.8), *[(filter_(tikje(r, 0.012, 1200, 3600), 'low', 3000, 1), 0.13 + 0.035 * i, 0.3) for i in range(5)])
@klank("kleed_glijdt", "ding", "een zacht kleed glijdt op de grond")
def _(r): return ruisglij(0.55, r, glij(0.55, (0, 900), (0.6, 520), (1, 300)), 0.8) * bol(0.55, 0.25, 0.4)
@klank("kussen_pof", "grap", "een bobbelig kussen veert in: pof, en eronder rammelt iets")
def _(r): return rij(0.55, (ruis(0.18, r, 120, 900, -4) * omhul(0.18, 0.004), 0, 1.0), *[(hout_(560 + 40 * i, 0.03, r), 0.12 + 0.05 * i, 0.18) for i in range(5)])
@klank("slak_in", "dier", "Sabir trekt zijn voelsprieten in: twiep, twiep")
def _(r): return rij(0.5, *[(toon(glij(0.1, (0, 700 - 60 * i), (1, 350)), (1, 0.15)) * bol(0.1, 0.3, 0.4), 0.16 * i, 0.6) for i in range(2)])
@klank("druppel_tik", "natuur", "het lekt hier ook een beetje: een druppel in een theeglas")
def _(r): return galm(rij(0.55, (toon(glij(0.09, (0, 760), (0.25, 800), (1, 1400)), (1, 0.12)) * omhul(0.09, 0.003), 0.22, 0.8), (staven(0.3, [(1320, 0.3, 0.22)]), 0.22, 0.4)), 0.12, 0.35)
@klank("lichtjes_gapen", "dier", "twee heel kleine lichtjes gapen: haa-aah, haa-aah")
def _(r): return rij(0.95, *[(toon(glij(0.42, (0, 740 + 90 * i), (0.4, 930 + 90 * i), (1, 560 + 60 * i)), (1, 0.14)) * bol(0.42, 0.35, 0.5), 0.36 * i, 0.4) for i in range(2)])
@klank("lichtjes_huppen", "dier", "ze huppen eraf, en rollen zich op: tip, tip, frr")
def _(r): return rij(0.95, *[(toon(glij(0.09, (0, 620 + 90 * i), (1, 980 + 90 * i)), (1, 0.12)) * omhul(0.09, 0.003), 0.12 * i, 0.5) for i in range(2)], (ruis(0.25, r, 700, 2800, -4) * bol(0.25, 0.3, 0.5), 0.66, 0.4))
