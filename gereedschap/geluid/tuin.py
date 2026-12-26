# SPDX-License-Identifier: GPL-3.0-or-later
"""Wat er in verhaal 2 bij komt: op de heuvel, in de tuin en bij het tuinhuis. Een recept werkt zoals in effecten.py; de noten en instrumenten komen uit stad.py en huis.py.

De vier nieuwe letters hebben ook een eigen toon in de ladder van het liedje van de stad (g a b d e). In de volgorde taa jaa waaw daal (lang, kort, kort, lang) zijn ze het tweede stukje:

    taa a5   jaa b5   waaw a4   daal g4          (LETTER)          na   alif b4   baa d5   noen e5   raa g5

Het eerste stukje klimt en blijft open, dit komt weer thuis: op de g. Daarom klinkt daar (huis: daal alif raa, g b g) als thuiskomen, en toet (taa waaw taa) als een hoorn.
"""
from klank import *
from effecten import klank, bel_, hout_, tikje, druppel_
import effecten as F
from stad import hz, letter_, tijd, plank_, klink_, kreun_, water_, harp, klokspel, ocarina, G3, D4, E4, G4, A4, B4, D5, E5, G5, A5, B5, D6, E6, G6
from huis import tijd_, ongelijk_, blik_, giet_

LETTER = {'taa': A5, 'waaw': A4, 'daal': G4, 'jaa': B5}
LIEDJE = [(A5, 1), (B5, 0.5), (A4, 0.5), (G4, 2)]                    # taa jaa waaw daal

def glas_(h, d=0.7, q=0.184):
    """Een theeglas waar iets tegenaan tikt: boventonen die niet bij elkaar passen, een tikje, en meteen weer weg. (Klinkt het langer na, dan is het een belletje.)"""
    r = toeval('glas%d' % h); return staven(d, [(h, 1, q), (h * 1.007, 0.5, q * 0.8), (h * 2.66, 0.8, q * 0.6), (h * 3.14, 0.49, q * 0.4), (h * 4.92, 0.2, q * 0.2)], 0.0008) + rij(d, (tikje(r, 0.004, 2000, 9000), 0, 0.6))

# ================================================================== de letters
@klank("letter_taa", "deun", "de toon van Taa: met twee glaasjes erbij, ting, ting")
def _(r): x = letter_(LETTER['taa'], r); leg(x, glas_(hz(G6)), 0.17, 0.16); leg(x, glas_(hz(G6 + 4)), 0.33, 0.13); return x
@klank("letter_waaw", "deun", "de toon van Waaw: hij zingt oe")
def _(r):
    x = letter_(LETTER['waaw'], r, 1 + 0.004 * np.clip((tijd - 0.2) / 0.2, 0, 1) * np.sin(2 * np.pi * 4.8 * tijd)); d = 0.95; t = tijd_(d)
    oe = stem(glij(d, (0, hz(A4) * 0.94), (0.12, hz(A4)), (0.8, hz(A4)), (1, hz(A4) * 0.97)) * (1 + 0.005 * np.sin(2 * np.pi * 4.8 * t)), [(0, (300, 620, 2200)), (0.4, (340, 760, 2300)), (1, (300, 620, 2200))], val=-10) * bol(d, 0.2, 0.55)
    leg(x, oe / np.abs(oe).max(), 0.05, 0.2); return x
@klank("letter_daal", "deun", "de toon van Daal: twee treden omlaag, en dan komt hij thuis")
def _(r):
    x = np.zeros(n_(1.9))
    for m, t, s in ((D5, 0.0, 0.34), (B4, 0.075, 0.42)): leg(x, snaar(hz(m), 0.4, r, 0.8, 0.99, 0.3) * omhul(0.4, 0.002, 0.3) + 0.35 * toon(np.full(n_(0.4), hz(m))) * omhul(0.4, 0.003, 0.25), t, s); leg(x, hout_(900, 0.012), t, 0.12)
    leg(x, letter_(LETTER['daal'], r, lang=1.2), 0.15); return x
@klank("letter_jaa", "deun", "de toon van Jaa: hij wipt op en neer, als een jojo")
def _(r):
    wip = sum(np.exp(-0.5 * ((tijd - m) / 0.052) ** 2) * s for m, s in ((0.32, 1.7), (0.55, 0.9), (0.73, 0.45)))      # drie keer omlaag en weer terug, steeds minder ver
    return letter_(LETTER['jaa'], r, 2 ** (-wip / 12), tik=((0.32, 0.12), (0.55, 0.07)))

# ================================================================== het raam van de kas
@klank("veeg", "natuur", "een vinger veegt over nat glas", keer=3)
def _(r, i):
    d = (0.34, 0.42, 0.3)[i]; van, tot = ((620, 1050), (980, 640), (760, 1240))[i]
    nat = ruisglij(d, r, glij(d, van * 1.5, tot * 1.6), 0.55) * bol(d, 0.3, 0.45)
    stroef = np.clip(1 + 0.5 * ongelijk_(r, d, 500), 0.2, 2)              # de vinger glijdt en blijft haken: een zacht piepje dat komt en gaat
    piep = toon(glij(d, (0, van), (0.5, (van + tot) / 2 * 1.06), (1, tot)) * (1 + 0.012 * ongelijk_(r, d, 300)), (1, 0.3, 0.12)) * bol(d, 0.35, 0.4) * stroef
    return rij(d + 0.12, (nat, 0, 1.0), (piep, 0, 0.07), (water_(r, d, (0, d, 1)), 0, 0.5), (druppel_(r.uniform(900, 1400), 0.05), d - 0.02, 0.1))
@klank("druppel", "natuur", "een druppel valt: plik", keer=2)
def _(r, i): return galm(rij(0.3, (druppel_((930, 1180)[i], 0.07, 1.7), 0, 1.0), (druppel_((1500, 1750)[i], 0.035), 0.07, 0.22)), 0.18, 0.5)

# ================================================================== de neus van Stip
@klank("nies", "dier", "een klein beestje niest: ha, tsjie")
def _(r):
    """Kort, en alles los van elkaar: ademt hij lang in, of loopt de ts over in de stem, dan is het een zucht. De getallen zijn gezocht (LEESMIJ.md)."""
    uit = np.zeros(n_(1.9)); een = lambda x: x / (np.abs(x).max() + 1e-9); d = 0.2577
    leg(uit, een(stem(glij(d, 557.4, 730.4), [(0, (760, 1450, 2800)), (1, (900, 1700, 3000))], schor=1.147, r=r, val=-10) * bol(d, 0.55, 0.25)), 0, 0.504)      # ha: hees, en omhoog
    t = 0.343; leg(uit, een(ruis(0.1686, r, 1689, 8713, 0) * omhul(0.1686, 0.0135, 0.746)), t, 1.379); leg(uit, een(ruis(0.05, r, 250, 3000) * omhul(0.05, 0.003)), t, 0.297)      # dan even niets, en ts!
    leg(uit, een(stem(glij(0.1, (0, 548.9), (0.22, 720.2), (1, 192.1)), [(0, (566, 2115, 3615)), (1, (481, 1797, 3415))], schor=0.967, r=r, val=-8) * bol(0.1, 0.07, 0.65)), t + 0.12, 0.582)      # jie: maar een tiende tel
    leg(uit, een(ruis(0.1357, r, 1395, 6138, -3) * omhul(0.1357, 0.012, 0.176)), t + 0.15, 0.412); return uit

# ================================================================== de tuin
@klank("groeit", "grap", "een plant groeit: hij rekt zich uit, blaadjes klappen open, en hij staat")
def _(r):
    d = 1.7; uit = np.zeros(n_(2.1)); rek = toon(glij(d, (0, hz(G3)), (0.85, hz(G4)), (1, hz(G4))) * (1 + 0.006 * ongelijk_(r, d, 900)), (1, 0.5, 0.3, 0.14, 0.06))
    leg(uit, filter_(rek, 'low', 1300) * bol(d, 0.3, 0.25), 0, 0.12); leg(uit, kreun_(r, d, 24, 40, 66) * bol(d, 0.3, 0.3), 0, 0.34)      # een steel die langer wordt kraakt een beetje
    for i, m in enumerate((G4, B4, D5, G5, B5)):             # op elke tel klapt er een blad open
        t = 0.28 + 0.29 * i; leg(uit, harp(m, 1, 0.5, r)[:n_(0.7)] * omhul(0.7, 0.002, 0.9), t, 0.6); leg(uit, ruisglij(0.13, r, glij(0.13, 900, 2600), 0.6) * bol(0.13, 0.25, 0.6), t - 0.03, 0.7)
        for _ in range(5): l = r.uniform(0.008, 0.03); leg(uit, ruis(l, r, 1200, 6000, -2) * omhul(l, l * 0.2), t + r.uniform(0, 0.12), r.uniform(0.2, 0.7))
    leg(uit, ruisglij(0.4, r, glij(0.4, 2400, 1500), 0.7) * bol(0.4, 0.2, 0.7), 1.55, 0.4); return galm(uit, 0.12, 0.5)
@klank("gieten", "natuur", "een gieter sproeit water over de aarde")
def _(r):
    d = 1.9; uit = 0.236 * water_(r, d, (0, d, 1)) + 0.013 * ruis(d, r, 2230, 8000, -0.8) * (1 + 0.25 * ongelijk_(r, d, 900)); x = np.zeros(n_(d))
    for t in r.uniform(0.02, d - 0.05, int(200 * d)): f = np.exp(r.uniform(np.log(974), np.log(6500))); l = r.uniform(0.004, 0.018); leg(x, toon(glij(l, f, f * 1.15), (1, 0.1)) * omhul(l, 0.0006), t, r.random() ** 2)      # elk straaltje valt in losse druppels uiteen
    uit = (uit + 0.01 * x / np.std(x)) * lijn(d, (0, 0), (0.08, 1), (0.8, 0.9), (1, 0)); return rij(d + 0.35, (uit, 0), (druppel_(700, 0.06), d + 0.02, 0.02), (druppel_(980, 0.05), d + 0.2, 0.014))
@klank("splasj", "natuur", "een hele gieter water in een keer: splasj, en het druipt na")
def _(r):
    uit = np.zeros(n_(1.9)); leg(uit, ruis(1.0, r, 395, 5800, -3.5) * omhul(1.0, 0.014, 1.0), 0.02, 1.2); leg(uit, toon(glij(0.2, 330, 110), (1, 0.25)) * omhul(0.2, 0.006), 0.02, 0.34); leg(uit, water_(r, 1.4, (0, 1.0, 1), (0.35, 0.8, 0.5)), 0.06, 2.5)
    for i in range(12): leg(uit, druppel_(r.uniform(480, 1700), r.uniform(0.03, 0.07)), 0.35 + 1.4 * (i / 12) ** 1.2 + r.uniform(0, 0.06), r.uniform(0.08, 0.33) * (1 - 0.04 * i))
    return uit
@klank("kikker", "dier", "een kikkertje: kwaak, kwaak")
def _(r):
    uit = np.zeros(n_(0.85)); d = 0.3
    for t0, s in ((0, 1), (0.38, 0.88)):
        puls = (0.5 + 0.5 * np.cos(2 * np.pi * np.cumsum(glij(d, (0, 39), (0.5, 49), (1, 42))) / HZ)) ** 5.1      # zijn keel klappert: rrr
        x = stem(glij(d, (0, 145), (0.5, 171), (1, 154)), [(0, (638, 1391, 2700)), (0.45, (911, 1637, 3000)), (1, (683, 1310, 2700))], val=-3.8) * puls * bol(d, 0.15, 0.3); leg(uit, x / np.abs(x).max(), t0, s)
    return galm(uit, 0.12, 0.4)

@klank("glijdt", "grap", "een heel klein wormpje glijdt naar beneden: wiie, en hup")
def _(r):
    d = 0.95; f = glij(d, (0, 1180), (0.12, 1260), (0.82, 560), (1, 700)); t = tijd_(d)                       # een fluitje dat zakt, en onderaan even opveert
    fluit = toon(f * (1 + 0.012 * np.sin(2 * np.pi * 7.5 * t)), (1, 0.16, 0.05)) * bol(d, 0.12, 0.2); uit = rij(d + 0.1, (fluit, 0, 0.5), (ruisglij(d, r, f * 1.5, 0.35) * bol(d, 0.15, 0.25), 0, 0.3))
    for i in range(6): leg(uit, ruis(0.02, r, 1500, 6000, -2) * omhul(0.02, 0.003), 0.12 + 0.13 * i + r.uniform(0, 0.03), 0.16)      # onderweg komt het langs een paar blaadjes
    return galm(uit, 0.1, 0.4)
@klank("kruipt", "knop", "het zet een stapje: pip")
def _(r): return rij(0.09, (toon(glij(0.05, 700, 980), (1, 0.15)) * omhul(0.05, 0.006, 0.07), 0, 1.0), (tikje(r, 0.008, 1200, 5000), 0, 0.12))

# ================================================================== Dana, de dolfijn
@klank("dolfijn_kek", "dier", "een dolfijn lacht: kek kek, kek kek kek")
def _(r):
    """Zoals dolfijnen boven water kletsen: korte, scherpe kekjes die elk even omhoog schieten, en achteraan een fluitje. Lager dan echt, want een telefoon maakt van een hoge piep iets schels."""
    uit = np.zeros(n_(1.25))
    for i, t in enumerate((0, 0.105, 0.33, 0.43, 0.53)):
        d = 0.078; h = (760, 860, 820, 900, 980)[i]
        kek = stem(glij(d, (0, h * 0.8), (0.35, h * 1.25), (1, h * 0.9)), [(0, (1250, 2300, 3600)), (0.4, (1500, 2700, 4000)), (1, (1200, 2200, 3500))], schor=0.5, r=r, val=-6)
        leg(uit, kek / np.abs(kek).max() * omhul(d, 0.004, 0.13), t, (0.8, 1.0, 0.75, 0.85, 1.0)[i]); leg(uit, tikje(r, 0.006, 1500, 6000), t, 0.25)
    leg(uit, toon(glij(0.24, (0, 1150), (0.5, 1750), (1, 1500)), (1, 0.18)) * bol(0.24, 0.2, 0.6), 0.64, 0.24)
    return galm(uit, 0.14, 0.45)
@klank("plons_groot", "natuur", "een dolfijn valt terug in zee: plons, en het spettert na")
def _(r):
    uit = np.zeros(n_(1.5)); leg(uit, toon(glij(0.26, 260, 70), (1, 0.3)) * omhul(0.26, 0.005), 0, 0.9)
    leg(uit, ruis(0.9, r, 260, 4800, -3.5) * omhul(0.9, 0.018, 0.75), 0.02, 1.1); leg(uit, water_(r, 0.8, (0, 0.7, 1)), 0.15, 0.4)
    for i in range(14): leg(uit, druppel_(r.uniform(420, 1300), r.uniform(0.04, 0.08)), 0.25 + 0.95 * r.random() ** 1.3, r.uniform(0.08, 0.32))
    return uit

# ================================================================== het tuinhuis
@klank("klimop_valt", "ding", "de klimop glijdt van het huis: het ritselt naar beneden, en ploft neer")
def _(r):
    d = 1.7; uit = np.zeros(n_(2.4)); e = lijn(d, (0, 0.1), (0.25, 0.4), (0.7, 1), (1, 0.5))
    leg(uit, 0.98 * ruisglij(d, r, glij(d, (0, 3440), (1, 1550)), 0.9) * e * np.clip(1 + 0.8 * ongelijk_(r, d, 300), 0.05, 3), 0.1)
    for i in range(156): t = 0.08 + 1.6 * r.beta(1.8, 1.5); l = r.uniform(0.004, 0.0126); leg(uit, ruis(l, r, r.uniform(700, 2500), 8000, -2) * omhul(l, l * 0.15), t, r.random() ** 2 * 1.6)      # elk blad ritselt apart
    for t in (0.03, 0.42): leg(uit, rij(0.05, (tikje(r, 0.012, 500, 4000), 0), (hout_(r.uniform(500, 1100), 0.04), 0, 0.4)), t, r.uniform(0.3, 0.6))      # een takje dat knapt
    leg(uit, ruis(0.5, r, 110, 1600, -3) * omhul(0.5, 0.03, 0.4), 1.6, 0.8); return uit
@klank("plop_los", "grap", "de tuinman zit klem in het deurtje, trekt, en plop: hij is los")
def _(r):
    d = 0.75; t = tijd_(d); trekt = toon(glij(d, (0, 150), (0.55, 225), (1, 330)) * (1 + 0.03 * np.sin(2 * np.pi * np.cumsum(lijn(d, 9, 22)) / HZ)), (1, 0.7, 0.45, 0.3, 0.2)) * bol(d, 0.3, 0.12) * lijn(d, (0, 0.4), (1, 1))      # rubber dat rekt
    uit = rij(1.35, (filter_(trekt, 'low', 1300), 0, 0.22), (kreun_(r, d, 30, 58), 0, 0.3), (toon(glij(0.17, (0, 150), (0.5, 420), (1, 680)), (1, 0.4, 0.12)) * omhul(0.17, 0.004, 0.22), d + 0.03, 1.2), (F.LIJST["plof"][3](r), d + 0.3, 0.35))
    return galm(uit, 0.1, 0.35)
@klank("jojo", "grap", "een jojo snort naar beneden, en weer omhoog in de hand")
def _(r):
    d = 0.86; u = np.linspace(0, 1, n_(d)); vaart = np.abs(np.sin(np.pi * u)) ** 0.8; f = 185 + 780 * vaart
    snor = toon(f, [1 / j ** 1.4 for j in range(1, 12)]) * (0.9 + 0.1 * np.sin(2 * np.pi * np.cumsum(f / 6.3) / HZ)) * (0.1 + 0.9 * vaart) * bol(d, 0.06, 0.06)
    return rij(d + 0.25, (snor, 0, 0.19), (ruisglij(d, r, 700 + 1700 * vaart, 0.5) * (0.1 + vaart) * bol(d, 0.1, 0.1), 0, 0.34), (hout_(760, 0.07, r), d + 0.01, 0.6))
@klank("klep", "ding", "de klep van de brievenbus: klep, klap, klap")
def _(r):
    slag = lambda s, z: 0.55 * blik_(520, 0.16, z) + 0.7 * plank_(r, 210, 60, 0.16) * s
    return galm(rij(0.7, (kreun_(r, 0.14, 60, 90), 0, 0.12), (slag(1, 21), 0.12, 1.0), (slag(0.8, 21), 0.27, 0.6), (slag(0.6, 21), 0.37, 0.32)), 0.1, 0.35)
@klank("glazen", "natuur", "twee glazen thee tegen elkaar: ting, ting")
def _(r): return galm(rij(1.1, (glas_(hz(G6)), 0, 1.0), (glas_(hz(G6 + 4)), 0.28, 0.85)), 0.09, 0.5)
@klank("vuur_uit", "ding", "water op het vuur: tsss")
def _(r):
    d = 1.5; sis = ruis(d, r, 1850, 11000, 1.6) * lijn(d, (0, 0), (0.05, 1), (0.2, 0.5), (1, 0)) * np.clip(1 + 0.3 * ongelijk_(r, d, 300), 0.2, 2.5); uit = np.zeros(n_(1.7)); leg(uit, sis, 0.04)
    leg(uit, water_(r, 0.5, (0, 0.45, 1)), 0, 0.5); leg(uit, ruis(0.8, r, 150, 700, -3) * bol(0.8, 0.2, 0.7), 0.05, 0.34)
    for t in 0.1 + 1.2 * r.random(30) ** 1.5: leg(uit, ruis(0.005, r, 600, 5000) * omhul(0.005, 0.0004), t, r.uniform(0.2, 1))
    return uit
@klank("koe", "ver", "een koe, ver weg in het donker: mmboeoe")
def _(r):
    """Een koe heeft een lange keel: de klanken van haar mond liggen dicht op elkaar, zo'n 450 Hz, en het zijn er veel. Met de drie van een mens is het iemand die zingt."""
    d = 1.5; n = n_(d); t = tijd_(d); u = np.linspace(0, 1, n); f0 = 104
    f = glij(d, (0, f0 * 0.72), (0.23, f0), (0.6, f0 * 1.17), (1, f0 * 0.56)) * (1 + 0.007 * ongelijk_(r, d, 200)) * (1 + 0.012 * np.sin(2 * np.pi * 5.5 * t)); fase = 2 * np.pi * np.cumsum(f) / HZ
    open_ = np.interp(u, [0, 0.14, 0.3, 0.75, 1], [0, 0.1, 1, 0.85, 0.15]); mond = [(2 * j + 1) * 226 * (0.82 + 0.18 * open_) + (49 * open_ if j == 0 else 0) for j in range(9)]; x = np.zeros(n)
    for k in range(1, 48): h = k * f; x += np.sin(k * fase + 0.4 * k * k) * (sum(0.79 ** j / (1 + ((h - c) / (1.03 * (60 + 14 * j))) ** 2) for j, c in enumerate(mond)) + 0.02) * 10 ** ((-4.7 - 0.9 * (1 - open_)) * np.log2(k) / 20)
    x = x * (1 - 0.36 * (0.5 + 0.5 * np.sin(fase / 2))); x = (x / np.std(x) * 0.1 + 0.019 * ruisglij(d, r, np.full(n, 995.0), 1.0) * open_) * bol(d, 0.12, 0.3)
    return filter_(galm(x, 0.23, 0.8, 2200), 'low', 4100, 1)
@klank("eend_kwak", "dier", "Yasmin, de eend: kwak! En de tweede keer: kwak-kwak", keer=2)
def _(r, i):
    """Kort, anders is het een kraai (twee luisterprogramma's horen hier een eend). Een eend heeft een keel als een rietje: een laag gezoem met heel veel boventonen, door een smalle neus. De k is een tikje, en dan valt de toon."""
    def kwak(d, h, s):
        n = n_(d); f = glij(d, (0, h * 0.92), (0.14, h * 1.10), (0.55, h), (1, h * 0.74)) * (1 + 0.02 * ongelijk_(r, d, 160)); fase = 2 * np.pi * np.cumsum(f) / HZ; u = np.linspace(0, 1, n)
        f1 = np.interp(u, [0, 0.2, 0.7, 1], [620, 1300, 1100, 700]); x = np.zeros(n)
        for k in range(1, 26): g = k * f; x += np.sin(k * fase + 0.5 * k * k) * (1 / (1 + ((g - f1) / 170) ** 2) + 0.55 / (1 + ((g - 2.05 * f1) / 260) ** 2) + 0.16 / (1 + ((g - 3250) / 420) ** 2) + 0.03)
        x *= 1 - 0.6 * (0.5 + 0.5 * np.sin(fase / 2)); x = x / np.std(x) * 0.2 + 0.03 * ruisglij(d, r, f1 * 1.6, 0.8)      # om de slag zachter: dat geeft het rauwe
        return rij(d + 0.02, (x * bol(d, 0.09, 0.45), 0.012, s), (ruis(0.02, r, 900, 5000) * omhul(0.02, 0.002), 0, 0.10 * s))
    return galm(rij(0.4, (kwak(0.2, 250, 1.0), 0)) if i == 0 else rij(0.62, (kwak(0.15, 268, 0.85), 0), (kwak(0.2, 250, 1.0), 0.21)), 0.08, 0.35)
