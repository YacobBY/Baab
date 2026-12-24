# SPDX-License-Identifier: GPL-3.0-or-later
"""Wat er klinkt op het plein, in de werkplaats en op het dak (hoofdstukje 2 tot en met 5). Een recept werkt zoals in effecten.py; de noten en instrumenten komen uit stad.py.

Alles is klein en dichtbij, en niets schrikt een kind op: elk geluid zet zacht in, en wat hard zou zijn (een deur, de toeter, het roepbord) is rond en warm.
"""
from klank import *
from effecten import klank, bel_, tikje, druppel_
import effecten as F
from stad import hz, klokspel, ocarina, leg_deken, plank_, klink_, kreun_, water_, G3, D4, G4, B4, D5, E5, G5, A5, B5, D6, E6, G6

def tijd_(d): return np.arange(n_(d)) / HZ
def ongelijk_(r, d, glad=2500):
    """Een kromme rond nul die rustig zwerft: een hand of een vlam doet nooit twee keer hetzelfde."""
    w = uniform_filter1d(r.normal(size=n_(d)), glad); return w / np.std(w)
def koper_(f, d, op=0.045, los=0.12, dof=2300):
    """Een koperen hoorn. Hoe harder hij blaast, hoe meer boventonen: daarom begint en eindigt hij rond."""
    t = tijd_(d); e = np.sin(np.clip(np.minimum(t / op, (d - t) / los), 0, 1) * np.pi / 2) ** 2; p = 2 * np.pi * np.cumsum(f) / HZ
    return filter_(sum(np.sin(k * p + 0.2 * k) * k ** (-0.75 - 1.3 * (1 - e)) for k in range(1, 12)), 'low', dof) * e
def blik_(h, d=0.07, zaad=0):
    """Een stuk blik: elf tonen die niet bij elkaar passen en meteen uitsterven. Hetzelfde zaad is hetzelfde stuk, dus een ketel klinkt bij elke tik als dezelfde ketel."""
    r = toeval('blik%d' % zaad); return staven(d, [(f, r.uniform(0.3, 1), d * r.uniform(0.3, 1)) for f in h * np.cumprod(np.r_[1, r.uniform(1.1, 1.7, 10)]) if f < 8000], 0.0006)
def giet_(r, d, laag, van, tot):
    """Water dat ergens in loopt: losse bellen, elk met een eigen toon die iets stijgt, en eronder de lucht in de pot die steeds hoger klinkt hoe voller hij wordt."""
    x = np.zeros(n_(d) + n_(0.15))
    for t in r.uniform(0, d - 0.02, int(205 * d)):
        f = np.exp(r.uniform(np.log(laag), np.log(6900))); w = 0.05 * f + 0.0028 * f ** 1.5; u = np.arange(n_(min(0.09, 5 / w))) / HZ
        leg(x, np.sin(2 * np.pi * f * u * (1 + 0.067 * w * u)) * np.exp(-w * u) * np.minimum(1, u / 0.0006), t, (laag / f) ** 0.35 * r.random())
    return (x[:n_(d)] / np.std(x) * 0.1 + 0.05 * ruisglij(d, r, glij(d, (0, van), (0.6, van * (tot / van) ** 0.45), (1, tot)), 0.4) + 0.03 * ruis(d, r, 1200, 6000, -2)) * bol(d, 0.08, 0.12)

# ================================================================== de toeter. Kort en lang zijn dezelfde hoorn op dezelfde toon: alleen de lengte verschilt, want dat leert het streepje
def toet_(d, tril=0.0):
    t = tijd_(d); f = lambda m: hz(m) * (1 - 0.07 * np.exp(-t / 0.03)) * (1 + tril * np.clip((t - 0.35) / 0.3, 0, 1) * np.sin(2 * np.pi * 5.3 * t))
    return koper_(f(D4), d) + 0.45 * koper_(f(G3), d)
@klank("toeter_pfff", "grap", "de toeter zonder streepje: alleen lucht, pfff")
def _(r):
    d = 0.8; t = tijd_(d); lucht = ruis(d, r, 250, 3000, -2); buis = sum(filter_(lucht, 'band', [hz(D4) * k * 0.95, hz(D4) * k * 1.05], 1) * s for k, s in ((1, 1), (2, 1.2), (3, 0.9), (4, 0.5)))
    return (1.6 * buis + 0.7 * ruisglij(d, r, glij(d, (0, 900), (0.2, 1500), (1, 500)), 0.7)) * lijn(d, (0, 0), (0.07, 1), (0.45, 0.65), (1, 0)) * (1 - 0.45 * np.clip((t - 0.35) / 0.2, 0, 1) * (0.5 + 0.5 * np.sin(2 * np.pi * 23 * t)))
@klank("toeter_kort", "deun", "de toeter stoot kort: ra!")
def _(r): return galm(toet_(0.34), 0.14, 0.5)
@klank("toeter_lang", "deun", "de toeter toetert lang: naaa!")
def _(r): return galm(toet_(1.1, 0.006), 0.14, 0.5)

# ================================================================== de ketel, het vuur en de thee
@klank("ketel_rammel", "ding", "de lege ketel rammelt: zijn deksel klepert, en van binnen klinkt hij hol")
def _(r):
    uit = np.zeros(n_(1.0)); t = 0.0
    for i in range(8):
        s = r.uniform(0.4, 1) * (1 - 0.05 * i); leg(uit, 0.5 * blik_((400, 524)[int(r.integers(2))], 0.12, int(r.integers(2))) + rij(0.12, (ruis(0.012, r, 400, 3800) * omhul(0.012, 0.0004), 0, 0.6)), t, s)
        if i % 3 == 1: leg(uit, blik_(524, 0.12, 1), t + r.uniform(0.012, 0.03), 0.3 * s)
        t += 0.083 * np.exp(0.45 * r.normal())
        if t > 0.8: break
    return galm(uit + 0.3 * filter_(uit, 'band', [364, 655], 1), 0.1, 0.3)
@klank("ketel_fluit", "ding", "de ketel gaat fluiten: de stoom sist, een klein fuut, en dan blijft hij fluiten")
def _(r):
    d = 2.6; adem = 1 + 0.1 * ongelijk_(r, d, 1800); hoog = lijn(d, (0, 0.967), (0.217, 0.967), (0.282, 1), (0.92, 1), (1, 0.87)) * (1 + 0.002 * np.sin(2 * np.pi * 6.3 * tijd_(d)))      # hij glijdt bijna niet: een lange glijder omhoog klinkt als een spook
    stoom = ruisglij(d, r, glij(d, (0, 1330), (0.4, 2950), (1, 2500)), 1.0) * lijn(d, (0, 0), (0.15, 0.6), (0.4, 1), (0.85, 0.75), (1, 0)); hard = lijn(d, (0, 0), (0.217, 0), (0.282, 1), (0.9, 0.9), (1, 0)); leg(hard, bol(0.16, 0.3, 0.4), 0.31, 0.8)
    return galm(0.37 * stoom + 0.33 * (toon(hz(B5) * hoog, (1, 0.14, 0.06)) + 0.3 * toon(hz(E6) * hoog, (1, 0.14))) * adem * hard, 0.15, 0.6)
@klank("ketel_vol", "natuur", "de ketel loopt vol: het water klimt, en er vallen nog twee druppels na")
def _(r): return galm(rij(2.1, (giet_(r, 1.6, 218, 350, 1050), 0), (blik_(900, 0.1), 0.02, 0.04), (druppel_(900, 0.07), 1.68, 0.12), (druppel_(1150, 0.06), 1.9, 0.09)), 0.1, 0.4)
@klank("lucifer", "ding", "een lucifer: kras, en dan een klein vlammetje")
def _(r):
    uit = np.zeros(n_(1.5)); dk = 0.36
    for i in range(120): u = i / 120; leg(uit, ruis(0.006, r, 910, 3700) * omhul(0.006, 0.0005), dk * u + r.uniform(0, 0.004), r.uniform(0.2, 1) * (0.35 + 0.65 * u))
    leg(uit, ruisglij(1.1, r, glij(1.1, (0, 3100), (0.3, 1500), (1, 730)), 1.2) * lijn(1.1, (0, 0), (0.18, 1), (0.3, 0.4), (1, 0)), 0.25, 0.3)
    for t in dk + 0.95 * r.random(17) ** 1.4: leg(uit, ruis(0.005, r, 600, 5000) * omhul(0.005, 0.0004), t, r.uniform(0.1, 0.9))
    return uit
@klank("vuur_aan", "ding", "het vuur onder de ketel gaat aan: woef, en het knispert")
def _(r):
    d = 2.0; uit = np.zeros(n_(d)); t = 0.1
    while t < d - 0.12: l = r.uniform(0.002, 0.0054); leg(uit, ruis(l, r, 690, 6800) * omhul(l, 0.0003), t, r.random() ** 3.2 * 2.2); t += r.exponential(1 / 30)
    for t in (0.62, 1.34):                                             # een blokje dat knapt, met een staartje
        leg(uit, ruis(0.02, r, 300, 2500) * omhul(0.02, 0.0015), t, 0.3)
        for _ in range(5): leg(uit, ruis(0.004, r, 690, 6800) * omhul(0.004, 0.0003), t + r.exponential(0.03), r.uniform(0.1, 0.6))
    uit = uit * lijn(d, (0, 0), (0.12, 1), (1, 0.8)) + (0.06 * ruis(d, r, 900, 4000, -2) + 0.05 * ruis(d, r, 180, 600, -2)) * (1 + 0.4 * ongelijk_(r, d)) * lijn(d, (0, 0), (0.2, 1), (0.8, 0.8), (1, 0))
    leg(uit, ruisglij(0.8, r, glij(0.8, (0, 350), (0.35, 880), (1, 440)), 0.8) * bol(0.8, 0.4, 0.55), 0, 0.28); return uit
@klank("thee_schenk", "natuur", "thee loopt in een glas, steeds hoger, en tik: het glas staat")
def _(r): return galm(rij(2.0, (giet_(r, 1.5, 326, 625, 1566), 0), (druppel_(1250, 0.06), 1.56, 0.1), (staven(0.3, [(1568, 1, 0.3), (1568 * 2.3, 0.2, 0.12)], 0.003), 1.74, 0.05)), 0.1, 0.4)

# ================================================================== water, doek, verf en papier
@klank("fontein_spuit", "natuur", "de fontein spuit een straal omhoog, en die spettert weer neer")
def _(r):
    uit = np.zeros(n_(1.9)); leg(uit, ruisglij(0.7, r, glij(0.7, (0, 420), (0.6, 1900), (1, 1500)), 0.7) * bol(0.7, 0.5, 0.5), 0, 0.3); leg(uit, giet_(r, 1.4, 313, 700, 420) * lijn(1.4, (0, 0), (0.2, 1), (0.6, 0.75), (1, 0)), 0.3, 1.0)
    for i in range(14): t = 0.55 + 1.1 * r.beta(1.6, 2.2); leg(uit, druppel_(r.uniform(600, 1700), r.uniform(0.04, 0.07)), t, r.uniform(0.05, 0.16))
    return uit
@klank("papier", "ding", "een briefje vouwt open")
def _(r):
    d = 0.67; e = sum(np.exp(-0.5 * ((np.linspace(0, 1, n_(d)) - m) / 0.09) ** 2) for m in (0.14, 0.5, 0.84)); uit = np.zeros(n_(d + 0.05))      # e = drie keer een vouw
    for t in r.uniform(0, d - 0.02, 90): l = r.uniform(0.0015, 0.004); leg(uit, ruis(l, r, 1700, 6000) * omhul(l, 0.0002), t, r.random() ** 2.9 * 3 * (0.15 + e[n_(t)]))
    leg(uit, ruis(d, r, 1200, 11000) * e * np.clip(1 + 1.1 * ongelijk_(r, d, 220), 0, 3), 0, 0.23); return uit * lijn(d + 0.05, (0, 1), (0.88, 1), (1, 0))
@klank("wapper", "ding", "een laken of een rij sokken wappert in de wind: wup, wup")
def _(r):
    d = 1.6; e = np.zeros(n_(d)); t = 0.02                              # e = hoe hard de wind het doek bolt; geen slagen, want losse klappen klinken als schoten
    while t < d - 0.3: l = 0.243 * r.uniform(0.7, 1.4); leg(e, bol(l, 0.47, 0.53), t, r.uniform(0.35, 1) * (1 - 0.3 * t)); t += 0.153 * np.exp(0.29 * r.normal())
    e = np.minimum(e, 1.2); ritselt = np.clip(1 + 0.58 * ongelijk_(r, d, 300), 0, 3)
    doek = ruisglij(d, r, 600 * 1.09 ** np.clip(e, 0, 1), 1.25) * (0.035 + e ** 1.3) + 0.6 * ruis(d, r, 90, 260, -2) * e ** 2 + 0.75 * ruis(d, r, 2000, 9000, -2) * e ** 2 * ritselt
    return doek * lijn(d, (0, 0), (0.05, 1), (0.8, 0.9), (1, 0)) + 0.2 * ruisglij(d, r, glij(d, (0, 380), (0.4, 800), (1, 420)), 0.8) * bol(d, 0.35, 0.5)
@klank("blub", "grap", "een pot verf: blub, blub, spat")
def _(r):
    def b_(h, d=0.15): return toon(glij(d, (0, h), (0.5, h * 1.45), (1, h * 2.1)), (1, 0.35, 0.12)) * bol(d, 0.22, 0.4)
    return rij(0.75, (b_(190), 0, 0.8), (b_(240), 0.2, 0.9), (b_(330, 0.12), 0.37, 1.0), (ruis(0.08, r, 350, 2400, -2) * omhul(0.08, 0.004), 0.47, 0.7), (druppel_(720, 0.06), 0.56, 0.4), (druppel_(980, 0.05), 0.64, 0.25))
@klank("kwast_streek", "ding", "een streek met een natte kwast", keer=2)
def _(r, i):
    d = 0.42; van, tot = ((900, 1900), (1700, 950))[i]
    return ruisglij(d, r, glij(d, van, tot), 0.6) * bol(d, 0.3, 0.5) * (0.84 + 0.16 * np.sin(2 * np.pi * 43 * tijd_(d))) + rij(d, (water_(r, 0.4, (0, 0.4, 1)), 0, 0.25))

# ================================================================== deuren en luiken
@klank("deur_schuur", "ding", "de deur van Baba schuurt over de stoep en gaat naar buiten open")
def _(r):
    d = 0.85; w = ongelijk_(r, d); schuurt = ruis(d, r, 180, 2300, -3.5) * (0.88 + 0.12 * np.sin(2 * np.pi * 11 * tijd_(d) + 1.5 * w)) + 0.9 * ruis(d, r, 1200, 4500) * (0.6 + 0.4 * np.clip(w, -1, 1))
    return galm(rij(1.4, (klink_(r, 800), 0, 0.25), (schuurt * bol(d, 0.2, 0.3), 0.08, 1.0), (kreun_(r, 0.68, 46, 74), 0.15, 0.7), (plank_(r, 130, 42, 0.3), 0.97, 0.2)), 0.1, 0.45)
@klank("luik_open", "ding", "een houten luik gaat open: het haakje, het scharnier, en het ligt")
def _(r): return galm(rij(1.15, (klink_(r, 900, 0.05), 0, 0.3), (kreun_(r, 0.6, 38, 63), 0.06, 0.6), (ruisglij(0.6, r, glij(0.6, 500, 1100, 600), 0.6) * bol(0.6, 0.4, 0.5), 0.08, 0.4), (plank_(r, 170, 50, 0.28), 0.7, 0.3), (plank_(r, 195, 60, 0.2), 0.82, 0.1)), 0.1, 0.4)
@klank("luik_dicht", "ding", "een houten luik valt zacht dicht")
def _(r): return galm(rij(0.65, (ruisglij(0.2, r, glij(0.2, 900, 420), 0.6) * bol(0.2, 0.5, 0.4), 0, 0.5), (plank_(r, 125, 34, 0.35), 0.15, 0.9), (klink_(r, 900, 0.05), 0.26, 0.25)), 0.1, 0.4)
@klank("kast_open", "ding", "de verfkast vliegt open: klik, zwiep, en de potten rinkelen even mee")
def _(r):
    uit = rij(0.95, (klink_(r, 1000, 0.05), 0, 0.4), (ruisglij(0.2, r, glij(0.2, 500, 1700), 0.6) * bol(0.2, 0.5, 0.4), 0.02, 0.8), (plank_(r, 170, 46, 0.25), 0.2, 0.75), (plank_(r, 185, 55, 0.2), 0.33, 0.3))
    for i in range(6): leg(uit, blik_((980, 1240, 1500)[i % 3], 0.07, 3 + i % 3), 0.24 + 0.06 * i + r.uniform(0, 0.02), 0.12 * (1 - 0.13 * i))
    return galm(uit, 0.1, 0.4)
@klank("poort_toe", "ding", "de poort gaat zacht dicht, voor de nacht")
def _(r): return galm(rij(1.9, (kreun_(r, 0.95, 62, 40), 0, 0.5), (ruis(1.05, r, 130, 800, -3) * bol(1.05, 0.5, 0.3), 0, 0.7), (plank_(r, 95, 30) * lijn(0.4, (0, 0), (0.03, 1), (1, 1)), 0.93, 0.36), (klink_(r, 700), 1.12, 0.12)), 0.15, 0.7)

# ================================================================== wie er wonen
@klank("roets", "grap", "van de leuning af: roetsj, en plof")
def _(r):
    d = 0.8; vaart = lijn(d, (0, 0), (0.12, 0.6), (0.85, 1), (1, 0))
    return rij(1.1, (ruisglij(d, r, glij(d, (0, 2300), (0.6, 1300), (1, 600)), 0.5) * vaart, 0, 0.8), (toon(glij(d, (0, hz(B5)), (0.15, hz(A5)), (1, hz(G4))) * (1 + 0.01 * np.sin(2 * np.pi * 9 * tijd_(d))), (1, 0.2, 0.05)) * vaart, 0, 0.28), (F.LIJST["plof"][3](r), 0.8, 0.6))
@klank("slurf", "dier", "de slurf van Nabil: snuf, en een klein toetje")
def _(r):
    t = tijd_(0.137); snuf = ruisglij(0.137, r, glij(0.137, 670, 980), 0.34) * bol(0.137, 0.3, 0.4) * (1 - 0.38 * (0.5 + 0.5 * np.sin(2 * np.pi * 38 * t)))
    d = 0.42; t = tijd_(d); f = glij(d, (0, 367), (0.2, 504), (0.7, 495), (1, 312)); toet = sum(np.sin(k * 2 * np.pi * np.cumsum(f) / HZ + 0.2 * k * k) * k ** -1.06 for k in range(1, 16)) * (1 - 0.6 * (0.5 + 0.5 * np.sin(2 * np.pi * 33 * t))) + ruisglij(d, r, f * 3, 0.7)      # zijn lippen trillen mee
    return galm(rij(0.95, (snuf, 0, 0.7), (snuf[::-1], 0.2, 0.5), (filter_(toet, 'low', 1450) * bol(d, 0.15, 0.4) * 0.3, 0.38, 0.27)), 0.12, 0.5)
@klank("hap", "grap", "Nabil eet een hele tros bananen in een hap: hap, smak, smak, smak, en slik")
def _(r):
    uit = np.zeros(n_(1.6)); d = 0.135; leg(uit, ruisglij(0.13, r, glij(0.13, 500, 1500), 0.7) * bol(0.13, 0.5, 0.4), 0, 0.6)
    for i in range(4):
        t = 0.14 + 0.27 * i * (1 + 0.05 * r.normal()); leg(uit, ruis(d, r, 500, 3600, -1.8) * bol(d, 0.2, 0.7) * (0.75 + 0.25 * np.sin(2 * np.pi * r.uniform(28, 48) * tijd_(d))), t, 0.8 - 0.1 * i)
        for _ in range(20): leg(uit, tikje(r, 0.004, 500, 5000), t + d * r.random() ** 1.3, r.uniform(0.1, 0.7) * (1 - 0.15 * i))
        for _ in range(3): leg(uit, druppel_(r.uniform(350, 1100), r.uniform(0.02, 0.05), 1.6), t + d * r.uniform(0.2, 1), r.uniform(0.1, 0.4))
    leg(uit, toon(glij(0.15, (0, 320), (0.45, 190), (1, 380)), (1, 0.4, 0.15)) * bol(0.15, 0.25, 0.4), 1.27, 0.4); return uit
@klank("slok", "grap", "een slokje hete thee: slurp, en slik")
def _(r):
    d = 0.42; t = tijd_(d); f = 52 * (1 + 0.35 * ongelijk_(r, d, 1100))      # lucht en thee door getuite lippen: het borrelt een keer of vijftig per tel, en nooit gelijk
    slurp = ruisglij(d, r, glij(d, (0, 820), (0.7, 1750), (1, 2250)), 0.75) * (0.3 + 0.7 * (0.5 + 0.5 * np.sin(2 * np.pi * np.cumsum(f) / HZ)) ** 2) * bol(d, 0.72, 0.18)
    uit = np.zeros(n_(0.7)); leg(uit, slurp / np.std(slurp) * 0.1, 0, 1)
    for _ in range(7): leg(uit, druppel_(r.uniform(700, 1700), r.uniform(0.018, 0.035), 1.4), d * r.uniform(0.25, 0.95), r.uniform(0.05, 0.16))
    leg(uit, toon(glij(0.12, (0, 300), (0.45, 185), (1, 360)), (1, 0.4, 0.15)) * bol(0.12, 0.25, 0.4), 0.5, 0.2); return uit
@klank("gaap", "dier", "een klein poesje gaapt")
def _(r):
    d = 1.3; x = stem(glij(d, (0, 386), (0.34, 480), (1, 282)), [(0, (380, 1000, 2500)), (0.34, (890, 1070, 2700)), (0.75, (670, 960, 2600)), (1, (360, 780, 2400))], schor=0.02, r=r, tril=0.012, val=-6.1) * bol(d, 0.3, 0.5)
    return rij(1.6, (ruisglij(0.35, r, glij(0.35, 800, 1500), 0.5) * bol(0.35, 0.5, 0.4), 0, 0.4), (x / np.std(x) * 0.1, 0.18), (ruisglij(0.5, r, glij(0.5, 1200, 600), 0.6) * bol(0.5, 0.3, 0.6), 1.05, 0.3))
@klank("snurk", "dier", "iemand snurkt: grrr naar binnen, fieuw naar buiten")
def _(r):
    d = 1.06; e = 0.92; t = tijd_(d); p = 2 * np.pi * np.cumsum(73 * (1 + 0.27 * ongelijk_(r, d, 1500)) * lijn(d, (0, 0.8), (0.6, 1.1), (1, 1))) / HZ      # de keel klappert, zo'n zeventig keer per tel en nooit gelijk
    lucht = ruis(d, r, 80, 5000, -4.8) * (0.14 + 0.86 * (0.5 + 0.5 * np.cos(p)) ** 3) + 0.005 * sum(np.sin(k * p) / k for k in range(1, 24))
    neus = (0.2 * lucht + sum(filter_(lucht, 'band', [h / 1.13, h * 1.13], 1) * s for h, s in ((590, 1), (1416, 1.18), (3740, 0.56)))) * bol(d, 0.52, 0.25)
    return rij(2.1, (neus / np.std(neus) * 0.1, 0), (0.12 * ruisglij(e, r, glij(e, 2350, 1180), 0.7) * bol(e, 0.2, 0.7) + 0.043 * toon(glij(e, (0, 492), (0.3, 640), (1, 394)), (1, 0.08)) * bol(e, 0.3, 0.6), d + 0.09))

# ================================================================== licht en geroep
@klank("roepbord_dreun", "deun", "het roepbord dreunt over het plein, twee keer, en het plein geeft antwoord")
def _(r):
    uit = np.zeros(n_(3.0)); stoot = np.zeros(n_(1.3))
    for t, s, noten in ((0, 0.9, (G3, D4, G4)), (0.45, 1.0, (G3, D4, G4, B4))): leg(stoot, plank_(r, 98, 22), t, 0.55 * s); [leg(stoot, ocarina(m, 0.42, 0.34 * s, r), t + 0.01) for m in noten]
    for i, (t, s) in enumerate(((0, 1.0), (0.66, 0.36), (1.28, 0.16), (1.8, 0.07))): leg(uit, filter_(stoot, 'low', 3000 / (1 + 0.9 * i), 1), t, s)
    return galm(uit, 0.3, 1.2, 2200)
@klank("lantaarn", "licht", "een lantaarn gaat aan: tik, een vlammetje, en een warme gloed")
def _(r):
    uit = rij(1.4, (klink_(r, 1100, 0.04), 0, 0.1), (ruisglij(0.39, r, glij(0.39, (0, 170), (0.35, 414), (1, 207)), 0.8) * bol(0.39, 0.35, 0.6), 0.08, 0.45))
    for m, v in ((G4, 0.054), (D5, 0.03)): leg(uit, (toon(np.full(n_(1.0), hz(m)), (1, 0.25, 0.08)) + 0.7 * toon(np.full(n_(1.0), hz(m) * 1.003), (1, 0.28))) * bol(1.0, 0.4, 0.6), 0.1, v)
    for i, m in enumerate((D6, E6)): leg(uit, bel_(hz(m), 0.4), 0.27 + 0.1 * i, 0.03)
    return galm(uit, 0.25, 0.8)
@klank("lichtjes_sliert", "licht", "een sliert lichtjes komt uit de toren en strijkt neer op de daken, elk op zijn eigen plek")
def _(r):
    uit = np.zeros(n_(3.0)); trap = [G4, B4, D5, E5, G5, A5, B5, D6, E6, G6]
    for i in range(46): u = i / 46; leg(uit, bel_(hz(trap[int(np.clip(round(8.5 - 6.5 * u + r.normal(0, 0.8)), 0, 9))]), 0.34), 0.05 + 1.75 * u + r.uniform(0, 0.03), 0.34 * r.uniform(0.35, 1) * (0.5 + 0.5 * np.sin(np.pi * min(1, u * 1.4 + 0.15))))
    for i, m in enumerate((D5, G5, B4, E5, D5, G4)): leg(uit, klokspel(m, 1, 0.34, r), 1.55 + 0.2 * i + r.uniform(0, 0.05), 1 - 0.09 * i)
    leg(uit, ruisglij(2.0, r, glij(2.0, (0, 1700), (0.5, 1100), (1, 500)), 0.6) * bol(2.0, 0.35, 0.6), 0, 0.32); leg_deken(uit, r, 0.12, (0.9, 2.0, (G3, D4, B4))); return galm(uit, 0.28, 1.0)
