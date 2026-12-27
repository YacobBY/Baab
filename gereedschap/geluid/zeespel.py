# SPDX-License-Identifier: GPL-3.0-or-later
"""De spelletjes van verhaal 6 (docs/VERHAAL-6.md, "Zo gaan de schelpen" en "Zo gaat de sleep"), en de straal van de fontein. Een recept werkt zoals in effecten.py."""
from klank import *
from effecten import klank
from effecten import druppel_
from sfeer import laag, traag, strooi

def bubbel_(h, d=0.13): return toon(glij(d, (0, h), (0.5, h * 1.5), (1, h * 2.2)), (1, 0.3, 0.1)) * bol(d, 0.2, 0.45)
def schuim_(r, d, hoog=3200): return ruis(d, r, 380, hoog, -3)
def belletje_(f, d, lang=0.3): return staven(d, ((f, 1.0, lang), (f * 2.01, 0.35, lang * 0.6), (f * 3.9, 0.12, lang * 0.25)), 0.003)

# ================================================================== de sleep
@klank("bel_plop", "grap", "een grote bel op zee knapt, en er spetteren druppels rond")
def _(r):
    x = rij(0.42, (toon(glij(0.13, (0, 180), (0.5, 520), (1, 960)), (1, 0.3)) * omhul(0.13, 0.003, 0.18), 0, 1.0), (ruis(0.1, r, 700, 5000, -2) * omhul(0.1, 0.002), 0.015, 0.35))
    for k in range(5): leg(x, druppel_(r.uniform(700, 1500), 0.05), 0.09 + 0.05 * k, r.uniform(0.1, 0.28))
    return x
@klank("sleep_ting", "deun", "een letter haakt aan: een ronde toon, bij elke volgende iets hoger")
def _(r): return galm(belletje_(587.33, 0.6, 0.42) + 0.5 * belletje_(293.66, 0.6, 0.5), 0.16, 0.5)
@klank("plons_klein", "natuur", "een letter landt achter de boot in het water")
def _(r):
    x = rij(0.5, (toon(glij(0.1, 380, 150), (1, 0.2)) * omhul(0.1, 0.003), 0, 0.8), (schuim_(r, 0.32, 4500) * omhul(0.32, 0.008, 0.3), 0.01, 0.8))
    for k in range(4): leg(x, druppel_(r.uniform(600, 1300), 0.06), 0.13 + 0.07 * k, r.uniform(0.12, 0.3))
    return x
@klank("bel_terug", "grap", "een letter zit weer in een bel: bloep")
def _(r): return rij(0.3, (bubbel_(300, 0.16), 0, 1.0), (druppel_(1050, 0.07), 0.15, 0.35))
@klank("golf_zacht", "natuur", "het beeld gaat een stap naar achteren: een brede golf")
def _(r): return ruisglij(1.3, r, glij(1.3, (0, 380), (0.4, 1200), (1, 480)), 0.8) * bol(1.3, 0.35, 0.6)
@klank("golf_komt", "natuur", "een golf komt aanrollen, en tilt de sleep op")
def _(r):
    x = ruisglij(2.2, r, glij(2.2, (0, 240), (0.35, 900), (0.55, 1300), (1, 420)), 0.9) * bol(2.2, 0.35, 0.6)
    leg(x, toon(glij(1.0, (0, 98), (0.5, 175), (1, 130)), (1, 0.4, 0.15)) * bol(1.0, 0.4, 0.5), 0.1, 0.10)
    return x
@klank("glas_spat", "natuur", "een druppel spat tegen het glas", keer=2)
def _(r): return rij(0.16, (ruis(0.05, r, 900, 5000, -1) * omhul(0.05, 0.001), 0, 0.8), (druppel_(r.uniform(850, 1250), 0.06), 0.02, 0.7))
@klank("water_tik", "natuur", "je vinger raakt het water", keer=2)
def _(r): return rij(0.24, (druppel_(r.uniform(560, 700), 0.09), 0, 1.0), (druppel_(r.uniform(900, 1100), 0.06), 0.09, 0.4))
@klank("walvis_spuit", "dier", "de walvis blaast: een zucht, en een fontein die neerspettert")
def _(r):
    x = np.zeros(n_(1.5)); leg(x, ruisglij(0.75, r, glij(0.75, (0, 500), (0.25, 1900), (1, 900)), 0.8) * lijn(0.75, (0, 0), (0.08, 1), (0.5, 0.5), (1, 0)), 0, 0.9)
    leg(x, toon(glij(0.6, (0, 92), (0.3, 130), (1, 84)), (1, 0.5, 0.3, 0.15)) * bol(0.6, 0.2, 0.6), 0, 0.16)
    for k in range(16): leg(x, druppel_(r.uniform(600, 1700), r.uniform(0.04, 0.07)), 0.4 + 0.95 * r.beta(1.5, 2), r.uniform(0.06, 0.18))
    return x
@klank("walvis_staart", "natuur", "zijn staart komt uit het water, en gooit alles de lucht in")
def _(r):
    x = np.zeros(n_(2.0)); leg(x, schuim_(r, 1.0, 5200) * omhul(1.0, 0.05, 0.9), 0, 1.0); leg(x, toon(glij(0.5, (0, 80), (1, 250)), (1, 0.4, 0.2)) * bol(0.5, 0.3, 0.4), 0.05, 0.4)
    leg(x, ruisglij(0.5, r, glij(0.5, 600, 2600, 1100), 0.5) * bol(0.5, 0.5, 0.45), 0.18, 0.5)
    for k in range(8): leg(x, bubbel_(260 + 45 * k, 0.1), 0.4 + 0.12 * k, 0.16)
    for k in range(14): leg(x, druppel_(r.uniform(600, 1500), 0.06), 0.6 + 1.2 * r.beta(1.4, 2), r.uniform(0.08, 0.2))
    return x
@klank("bel_boot", "deun", "het belletje van de boot: ting-ting")
def _(r): return galm(rij(0.8, (belletje_(1174.66, 0.5, 0.3) * omhul(0.5, 0.012, 1e9), 0, 0.9), (belletje_(1174.66, 0.5, 0.3), 0.17, 0.6)), 0.14, 0.4)

# ================================================================== de schelpen
def schaal_(r, f, d=0.06): return staven(d, ((f, 1, 0.03), (f * 1.62, 0.5, 0.02), (f * 2.7, 0.25, 0.012))) + rij(d, (ruis(0.012, r, 1200, 6000) * omhul(0.012, 0.0005), 0, 0.35))
@klank("schelp_kier", "ding", "een schelp gaat op een kier", keer=2)
def _(r): return rij(0.26, (schaal_(r, 900), 0, 0.7), (ruisglij(0.16, r, glij(0.16, 900, 2100), 0.5) * bol(0.16, 0.3, 0.5), 0.02, 0.35), (schaal_(r, 1250, 0.05), 0.12, 0.5))
@klank("schelp_dicht", "ding", "en weer dicht: tik")
def _(r): return rij(0.12, (schaal_(r, 1040), 0, 1.0), (schaal_(r, 760, 0.05), 0.03, 0.5))
@klank("schelp_schuift", "ding", "een schelp schuift over nat zand")
def _(r): return ruisglij(0.36, r, glij(0.36, 900, 1500, 1000), 0.8) * bol(0.36, 0.3, 0.5) * (0.8 + 0.2 * np.sin(2 * np.pi * 31 * np.arange(n_(0.36)) / HZ))
@klank("schelp_klik", "deun", "twee dezelfde klikken tegen elkaar, en gaan samen open")
def _(r): return galm(rij(0.8, (schaal_(r, 820), 0, 0.9), (schaal_(r, 1240), 0.05, 0.8), (belletje_(784, 0.6, 0.3), 0.09, 0.5), (belletje_(1174.66, 0.55, 0.3), 0.18, 0.5)), 0.14, 0.5)
@klank("schelp_lacht", "grap", "twee schelpen met de slappe lach: ze klepperen en giechelen")
def _(r):
    x = np.zeros(n_(1.35)); t = 0.0
    for k in range(13):
        leg(x, schaal_(r, (980, 1330)[k % 2] * r.uniform(0.97, 1.03)), t, 0.55)
        h = (560, 700)[k % 2]; leg(x, stem(glij(0.075, h * 1.15, h * 0.92), [(0, (420, 2000, 3000)), (1, (470, 1850, 2900))], schor=0.2, r=r, val=-9) * bol(0.075, 0.2, 0.5), t + 0.005, 0.7)
        t += 0.098 - 0.0015 * k
    return x
@klank("parel_ting", "deun", "een parel valt in een glazen pot: ting, en hij rolt nog even")
def _(r):
    x = np.zeros(n_(0.95)); leg(x, belletje_(1046.5, 0.8, 0.5), 0, 1.0); leg(x, belletje_(1570, 0.5, 0.3), 0.002, 0.3)
    for k, t in enumerate((0.13, 0.21, 0.27, 0.31)): leg(x, belletje_(1046.5 * 1.5, 0.12, 0.06), t, 0.28 - 0.05 * k)
    return galm(x, 0.1, 0.4)
@klank("parel_rolt", "ding", "een parel rolt uit een schelp")
def _(r):
    x = np.zeros(n_(0.42))
    for k in range(9): leg(x, staven(0.03, ((1900 + 90 * k, 1, 0.02), (3100, 0.3, 0.01))), 0.38 * (k / 9) ** 0.8, 0.4)
    return x + 0.12 * ruis(0.42, r, 700, 2600, -2) * bol(0.42, 0.2, 0.5)
@klank("parels_in_zee", "deun", "Stip strooit de pot uit in zee: een handvol parels, en plonsjes")
def _(r):
    x = np.zeros(n_(1.7))
    for k in range(9): leg(x, belletje_(2093 / 2 ** (k * 2 / 12), 0.25, 0.14), 0.07 * k, 0.45)
    for k in range(10): leg(x, druppel_(r.uniform(500, 1300), 0.08), 0.35 + 0.1 * k, r.uniform(0.25, 0.5))
    return galm(x, 0.12, 0.5)
@klank("krab_klik", "dier", "het is geen klank maar de krab: klik, klik-klik")
def _(r): return rij(0.5, *[(schaal_(r, f, 0.05), t, s) for f, t, s in ((1450, 0, 1), (1700, 0.2, 0.9), (1450, 0.31, 0.9))])
@klank("boertje", "grap", "in deze schelp zat een boertje. En dan: hihi")
def _(r):
    d = 0.42; t = np.arange(n_(d)) / HZ; f = glij(d, (0, 105), (0.3, 128), (1, 82))
    b = stem(f, [(0, (380, 850, 2300)), (0.5, (620, 1050, 2400)), (1, (400, 800, 2200))], schor=0.5, r=r, val=-6) * (0.55 + 0.45 * np.sin(2 * np.pi * 27 * t)) * bol(d, 0.12, 0.35)
    x = rij(0.95, (b, 0, 1.0))
    for k in range(3): leg(x, stem(glij(0.08, 760, 620), [(0, (420, 2100, 3000)), (1, (450, 1900, 2900))], schor=0.2, r=r, val=-9) * bol(0.08, 0.2, 0.5), 0.58 + 0.11 * k, 0.45)
    return x
@klank("snurk_schelp", "dier", "het gesnurk van de leeuw, heel klein, uit een schelp")
def _(r):
    from trap import snurk_
    x = snurk_(toeval('snurk_reus')); x = x[:n_(1.75)] * lijn(min(1.75, len(x) / HZ), (0, 1), (0.8, 1), (1, 0))[:len(x[:n_(1.75)])]
    return galm(filter_(filter_(x, 'low', 2400, 2), 'high', 260), 0.25, 0.3, 2600)

# ================================================================== de fontein
@laag("straal", "de straal van de fontein, dichtbij: water dat klatert en druppelt", 7.0)
def _(r, D): return strooi(ruis(D, r, 420, 2900, -2.5) * traag(r, D, 0.75, 1, 0.8), r, 26, lambda: druppel_(r.uniform(500, 1600), r.uniform(0.04, 0.08)), 0.03, 0.14)
@laag("vaart", "water dat langs de boot schuimt terwijl de walvis trekt", 7.0)
def _(r, D): return strooi(ruisglij(D, r, np.exp(traag(r, D, np.log(520), np.log(1150), 0.7)), 0.9) * traag(r, D, 0.55, 1, 0.5), r, 7, lambda: druppel_(r.uniform(450, 1200), 0.07), 0.04, 0.16)
