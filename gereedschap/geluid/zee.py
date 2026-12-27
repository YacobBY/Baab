# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 6, op zee (hoofdstukje 28 en 29, en het laatste beeld van 30): twee lagen (de zee als het bijna stil is, en de zee in de wolken), water tegen de boot, de wind die wolken brengt en weer
weghaalt, een touw dat strak trekt, een zeil dat bol staat, iets heel groots dat ademt, gorgelen (de walvis en Stip; dat van de fontein staat bij het plein), en schapen in de mist. De tonen van de
vier letters staan in keel.py. Een recept werkt zoals in effecten.py."""
from klank import *
from effecten import klank, hout_, druppel_
from huis import ongelijk_
from sfeer import laag, traag, strooi, golven

def tijd_(d): return np.arange(n_(d)) / HZ

def klots_(r, groot=1.0):
    """Een golfje tegen hout: een doffe klap, en dan loopt het water weg."""
    d = 0.5; uit = np.zeros(n_(d + 0.15))
    leg(uit, ruisglij(0.2, r, glij(0.2, 330 * groot, 210 * groot), 0.8) * bol(0.2, 0.2, 0.6), 0, 0.9)
    leg(uit, ruisglij(d, r, glij(d, (0, 500), (0.4, 1100), (1, 700)), 0.7) * bol(d, 0.35, 0.6), 0.08, 0.35)
    for _ in range(4): leg(uit, druppel_(r.uniform(260, 620), r.uniform(0.05, 0.09), 1.5), r.uniform(0.05, 0.45), r.uniform(0.05, 0.16))
    return uit

@laag("open_zee", "midden op zee, op een dag zonder wind: het water klotst zacht tegen de boot, en verder is het stil", 16.0, 2.5)
def _(r, D): return strooi(0.45 * filter_(golven(r, D), 'low', 900, 1) + 0.12 * ruis(D, r, 300, 1400, -3) * traag(r, D, 0.4, 1, 2.2), r, 0.42, lambda: klots_(r, r.uniform(0.8, 1.2)), 0.10, 0.30)
@laag("zee_wolken", "op zee in de wolken: alles klinkt dof en dichtbij, en er tikt een druppel van het zeil", 16.0, 4.0)
def _(r, D):
    x = 0.5 * ruisglij(D, r, np.exp(traag(r, D, np.log(260), np.log(430), 2.6)), 0.7) * traag(r, D, 0.5, 1, 2.4) + strooi(np.zeros(n_(D)), r, 0.26, lambda: klots_(r, 0.8), 0.10, 0.22)
    return filter_(x, 'low', 750, 1) + strooi(np.zeros(n_(D)), r, 0.3, lambda: druppel_(r.uniform(700, 1100), 0.08, 1.5), 0.01, 0.03)

@klank("klots", "ding", "het water klotst tegen de boot", keer=2)
def _(r, i): return klots_(r, (1.0, 1.2)[i])
@klank("plons_boot", "ding", "de boot krijgt een zet en glijdt weg: het water ruist langs de boeg")
def _(r):
    d = 2.4; uit = np.zeros(n_(d + 0.3)); leg(uit, klots_(r, 0.8), 0, 0.9)
    leg(uit, ruisglij(d, r, glij(d, (0, 420), (0.2, 1100), (1, 520)), 0.8) * lijn(d, (0, 0), (0.12, 1), (0.5, 0.5), (1, 0)), 0.1, 0.7)
    for _ in range(12): leg(uit, druppel_(r.uniform(420, 1100), r.uniform(0.04, 0.07), 1.6), r.uniform(0.3, 2.0), r.uniform(0.04, 0.12))
    return uit
@klank("touw_strak", "ding", "het touw trekt strak: het kraakt, en dan zingt het even")
def _(r):
    uit = np.zeros(n_(0.95)); t = 0.0
    for i in range(11):
        t += 0.045 * (1 - i / 16); leg(uit, ruisglij(0.035, r, glij(0.035, 900 + 45 * i, 700 + 45 * i), 0.4) * bol(0.035, 0.2, 0.6), t, 0.45 + 0.03 * i)
    leg(uit, toon(glij(0.42, (0, 128), (0.2, 168), (1, 160)), (1, 0.5, 0.3, 0.16)) * omhul(0.42, 0.006), t, 0.34); return galm(uit, 0.08, 0.3, donker=2600)
@klank("zeil_bol", "ding", "een vlaag wind: het zeil staat met een klap bol")
def _(r):
    uit = np.zeros(n_(1.3)); d = 0.55
    leg(uit, ruisglij(d, r, glij(d, 420, 1150), 0.7) * bol(d, 0.75, 0.2), 0, 0.55); leg(uit, ruisglij(0.16, r, glij(0.16, 420, 190), 0.9) * omhul(0.16, 0.004), 0.45, 1.0)
    leg(uit, ruisglij(0.7, r, glij(0.7, 900, 480), 0.8) * bol(0.7, 0.1, 0.8), 0.52, 0.35); leg(uit, hout_(150, 0.12, r), 0.47, 0.2); return uit
@klank("wind_grijs", "ding", "een zachte wind schuift de wolken om je heen: het wordt dof")
def _(r):
    d = 3.0; return ruisglij(d, r, glij(d, (0, 700), (0.35, 520), (1, 260)), 0.6) * lijn(d, (0, 0), (0.4, 1), (0.7, 0.75), (1, 0)) * (1 + 0.18 * ongelijk_(r, d, 9000))
@klank("wolken_weg", "ding", "de wind blaast de wolken weg, de een na de ander, en dan is het licht")
def _(r):
    uit = np.zeros(n_(3.4))
    for t, h, s in ((0, 380, 0.8), (0.55, 470, 0.9), (1.1, 600, 1.0), (1.65, 780, 0.7)):
        d = 1.35; leg(uit, ruisglij(d, r, glij(d, (0, h), (0.45, h * 2.1), (1, h * 1.5)), 0.6) * bol(d, 0.4, 0.55), t, s)
    return uit
@klank("wolk_plof", "ding", "een wolk laat los: een zachte ronde pof, en een zuchtje wind erachteraan", keer=2)
def _(r, i):
    uit = np.zeros(n_(0.75)); h = (250, 300)[i]
    leg(uit, ruisglij(0.16, r, glij(0.16, h * 1.5, h), 0.9) * bol(0.16, 0.2, 0.6), 0, 0.9); leg(uit, toon(glij(0.14, h * 0.9, h * 0.55), (1, 0.25)) * omhul(0.14, 0.012), 0, 0.22)
    leg(uit, ruisglij(0.6, r, glij(0.6, (0, h * 1.6), (0.4, h * 3.0), (1, h * 1.8)), 0.6) * bol(0.6, 0.35, 0.6), 0.08, 0.4); return uit
@klank("adem_groot", "dier", "iets heel groots komt boven en ademt uit: pfffoe, met een beetje water")
def _(r):
    uit = np.zeros(n_(3.0)); d = 1.5
    leg(uit, ruisglij(d, r, glij(d, (0, 520), (0.12, 1000), (1, 330)), 0.9) * lijn(d, (0, 0), (0.06, 1), (0.4, 0.6), (1, 0)), 0.1, 1.0)
    leg(uit, toon(glij(d, (0, 96), (0.3, 104), (1, 70)), (1, 0.6, 0.4, 0.25, 0.15)) * bol(d, 0.15, 0.7), 0.1, 0.16)
    for _ in range(16): leg(uit, druppel_(r.uniform(700, 1900), r.uniform(0.02, 0.045), 1.3), r.uniform(0.5, 2.2), r.uniform(0.03, 0.10))
    return galm(uit, 0.18, 0.6, donker=2200)

def gorgel_(r, d, hoog, per_s, laag_, bellen):
    """Een keel vol water: een toon die brokkelt, met een bel bij elke brok."""
    t = tijd_(d); tempo = per_s * (1 + 0.22 * ongelijk_(r, d, 5000)); fase = 2 * np.pi * np.cumsum(tempo) / HZ
    f = glij(d, (0, hoog * 0.86), (0.35, hoog * 1.06), (0.75, hoog), (1, hoog * 0.8)) * (1 + 0.05 * np.sin(fase))
    x = stem(f, [(0, (laag_, laag_ * 2.3, 2300)), (0.5, (laag_ * 1.35, laag_ * 2.6, 2400)), (1, (laag_, laag_ * 2.2, 2300))], schor=0.3, r=r, val=-10)
    x = x / (np.std(x) + 1e-9) * 0.1 * (0.12 + 0.88 * (0.5 + 0.5 * np.sin(fase)) ** 1.6)
    uit = np.zeros(n_(d + 0.25)); leg(uit, x * bol(d, 0.12, 0.2), 0, 1.0)
    top = 0.0
    for i in np.flatnonzero(np.diff(np.floor(fase / (2 * np.pi)))) / HZ: leg(uit, druppel_(bellen * r.uniform(0.75, 1.45), r.uniform(0.03, 0.06), 1.9), i, r.uniform(0.14, 0.34) * (0.5 + 0.5 * np.sin(np.pi * i / d)))
    return uit
@klank("gorgel_walvis", "dier", "de walvis gorgelt met een slok zee: heel laag, en de boot trilt mee")
def _(r):
    x = np.zeros(n_(2.6)); leg(x, gorgel_(r, 2.1, 84, 11, 300, 260), 0, 1.0); leg(x, ruis(2.1, r, 120, 420, -3) * bol(2.1, 0.15, 0.3) * (0.6 + 0.4 * np.sin(2 * np.pi * 11 * tijd_(2.1))), 0, 0.35)
    return galm(x, 0.16, 0.5, donker=2000)
@klank("gorgel_stip", "dier", "Stip gorgelt mee, klein en hoog")
def _(r): return gorgel_(r, 1.3, 330, 17, 620, 900)
@klank("druppel_plop", "ding", "een dikke druppel valt terug: plop")
def _(r): return rij(0.4, (druppel_(300, 0.16, 2.4), 0, 1.0), (ruis(0.1, r, 500, 2600, -2) * omhul(0.1, 0.003), 0.05, 0.35), (druppel_(720, 0.06), 0.17, 0.3), (druppel_(980, 0.05), 0.24, 0.18))
@klank("schaap", "dier", "een schaap: mèèè", keer=2)
def _(r, i):
    d = (0.85, 0.7)[i]; f0 = (300, 345)[i]; t = tijd_(d); tril = 1 + 0.075 * np.sin(2 * np.pi * (8.2, 9.0)[i] * t) * lijn(d, (0, 0.2), (0.25, 1), (1, 0.8))
    mond = [(0, (330, 1500, 2500)), (0.14, (620, 1850, 2650)), (0.8, (600, 1800, 2600)), (1, (450, 1600, 2500))]
    x = stem(glij(d, (0, f0 * 0.92), (0.2, f0 * 1.05), (0.7, f0), (1, f0 * 0.84)) * tril, mond, schor=0.35, r=r, val=-7)
    x = x / (np.std(x) + 1e-9) * 0.1 * bol(d, 0.1, 0.25) * (0.7 + 0.3 * np.sin(2 * np.pi * (8.2, 9.0)[i] * t + 1.0))
    return galm(x, 0.14, 0.4, donker=2600)
@klank("zee_zakt", "ding", "de zee zakt: het water loopt van de treden, langzaam, en het druppelt na")
def _(r):
    d = 5.2; uit = np.zeros(n_(d + 0.6)); leg(uit, ruisglij(d, r, glij(d, (0, 900), (0.5, 620), (1, 380)), 0.9) * lijn(d, (0, 0), (0.12, 0.8), (0.6, 0.6), (1, 0)) * (1 + 0.3 * ongelijk_(r, d, 12000)), 0, 0.6)
    for i in range(26): leg(uit, druppel_(r.uniform(420, 1300), r.uniform(0.04, 0.07), 1.6), r.uniform(0.6, d), r.uniform(0.05, 0.16))
    return galm(uit, 0.14, 0.6, donker=2600)
