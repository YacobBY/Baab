# SPDX-License-Identifier: GPL-3.0-or-later
"""De korte geluidjes die Baab van Leesspel leent; de recepten zijn niet veranderd. Wat Baab zelf erbij maakte staat in stad.py.
Een recept is een functie die een toeval krijgt en een rij teruggeeft:

    @klank("plop", "grap", "een bel die knapt")                  -> spel/geluid/plop.ogg
    @klank("stap_hout", "stap", "stap op hout", keer=2)          -> stap_hout_1.ogg en _2; het spel kiest er steeds een andere

Soort bepaalt hoe hard het wordt (LUIDHEID, in LUFS over de luidste 0,12 s). Een stem is ongeveer -20: alles hier blijft daaronder.
Niets is schel: in 2,5 tot 6 kHz, waar een oor het gevoeligst is, komt geen geluidje boven SCHERP (`tem`).
"""
from klank import *

LUIDHEID = {"knop": -30.0, "grap": -23.0, "dier": -23.0, "ding": -24.0, "natuur": -25.0, "stap": -31.0, "deun": -23.0, "ver": -29.0,
    "licht": -25.0, "slaap": -24.5, "film": -22.5}
SCHERP = {False: -28.0, True: -30.5}          # LUFS in 2,5 tot 6 kHz; strenger voor een toon (True) dan voor geruis
LIJST = {}          # naam -> (soort, uitleg, keer, functie)
ZAAD = {"glinster": 1242319262}      # hij heette eerst anders; met dit getal blijft hij precies zoals hij in het spel zit

def klank(naam, soort, uitleg, keer=1):
    def zet(f):
        assert naam not in LIJST, naam
        LIJST[naam] = (soort, uitleg, keer, f)
        return f
    return zet

def maak(naam, i=0):
    soort, _, keer, f = LIJST[naam]
    x = f(*(np.random.default_rng(ZAAD[naam]) if naam in ZAAD else toeval("%s_%d" % (naam, i)), i)[:f.__code__.co_argcount])      # een recept met (r, i) weet ook de hoeveelste het is
    x = filter_(x, 'high', 45)
    a = np.abs(x); stil = np.nonzero(a > a.max() * 10 ** (-52 / 20))[0]
    x = x[0 if soort == 'film' else max(0, stil[0] - n_(0.002)):stil[-1] + n_(0.004)]      # geen stilte ervoor of erna; bij de film telt de tijd vanaf het begin
    m = min(len(x), n_(0.012)); x[-m:] *= np.linspace(1, 0, m)
    m = min(len(x), n_(0.0015)); x[:m] *= np.linspace(0, 1, m)
    return tem(op_sterkte(x, LUIDHEID[soort], top=0.2 if soort == 'ver' else 0.45))      # een heel kort tikje blijft zo klein

def scherpte(x, toon_als=12):
    """(LUFS in 2,5 tot 6 kHz, is het daar een toon?)"""
    b = filter_(x, 'band', [2500, 6000], 4); f, p = signal.welch(b, HZ, nperseg=min(len(b), 4096)); m = (f > 2500) & (f < 6000)
    return luid_kort(b), bool(p[m].max() > toon_als * p[m].mean())

def te_schel(x):
    l, toon_ = scherpte(x, 8); return l - SCHERP[toon_] + 0.3             # iets strenger dan keur.py: het inpakken verandert nog wat

def tem(x):
    """Haalt het schelle deel terug tot SCHERP; is het geluid niets anders dan schel, dan wordt het in zijn geheel zachter."""
    for _ in range(6):
        te = te_schel(x)
        if te <= 0.3: break
        x = x - (1 - 10 ** (-min(te, 6) / 20)) * signal.sosfiltfilt(signal.butter(1, [2500, 6000], 'band', fs=HZ, output='sos'), x)
    return x * 10 ** (min(0, -te_schel(x)) / 20)

# kleine hulpjes
def bel_(hz, d, sterk=1.0): return staven(d, [(hz, sterk, d), (hz * 2.76, 0.35 * sterk, d * 0.45), (hz * 5.4, 0.12 * sterk, d * 0.2)])
def hout_(hz, d=0.12, r=None): return staven(d, [(hz, 1, d), (hz * 2.42, 0.5, d * 0.5), (hz * 4.1, 0.25, d * 0.3)]) + (rij(d, (ruis(0.012, r, 800, 6000) * omhul(0.012, 0.0005), 0, 0.9)) if r is not None else 0)
def tikje(r, d=0.01, laag=1500, hoog=9000): return ruis(d, r, laag, hoog) * omhul(d, 0.0004)
def druppel_(hz, d=0.09, stijg=1.9): return toon(glij(d, (0, hz), (0.25, hz * 1.05), (1, hz * stijg)), (1, 0.12)) * omhul(d, 0.003, d * 1.1)

# ================================================================== knoppen en papier
@klank("tik", "knop", "een knop")
def _(r): return hout_(880, 0.07, r)
@klank("hint", "knop", "Stip heeft een idee")
def _(r): return galm(rij(0.6, (bel_(988, 0.35), 0), (bel_(1319, 0.5), 0.13)), 0.15)
@klank("blad", "knop", "een blad of een bord schuift in beeld")
def _(r): return ruisglij(0.16, r, glij(0.16, 1400, 3400), 0.6) * bol(0.16, 0.35, 0.6)
@klank("tas_in", "ding", "iets valt in de tas")
def _(r): return rij(0.42, (ruisglij(0.16, r, glij(0.16, 900, 2200), 0.6) * bol(0.16, 0.6, 0.3), 0, 0.7), (toon(glij(0.12, 210, 120), (1, 0.3)) * omhul(0.12, 0.003), 0.17, 1.0), (ruis(0.08, r, 200, 2500) * omhul(0.08), 0.17, 0.8), (bel_(1568, 0.2, 0.16), 0.2))
@klank("tinkel", "natuur", "een klokje (dit is de c); het tekenvlak klimt ermee omhoog")
def _(r): return bel_(1046.5, 0.6) + 0.5 * bel_(523.25, 0.6)

# ================================================================== tekenfilmgeluid
@klank("plop", "grap", "een bel die knapt")
def _(r): return toon(glij(0.11, (0, 230), (0.6, 620), (1, 900)), (1, 0.2)) * omhul(0.11, 0.004, 0.16)
@klank("boing", "grap", "een springveer")
def _(r):
    d = 0.75; t = np.arange(n_(d)) / HZ
    f = 190 * (1 + 0.28 * np.exp(-3.2 * t) * np.sin(2 * np.pi * (9 + 9 * t) * t))
    return toon(f, (1, 0.6, 0.35, 0.2, 0.12)) * omhul(d, 0.004, 0.95)
@klank("zwiep", "grap", "iets zwaait snel voorbij")
def _(r): return ruisglij(0.28, r, glij(0.28, 500, 2600, 900), 0.45) * bol(0.28, 0.5, 0.45)
@klank("poef", "grap", "een wolkje stof")
def _(r): return rij(0.42, (ruis(0.4, r, 120, 1500, -3) * omhul(0.4, 0.012, 0.5), 0, 1.0), (toon(glij(0.12, 170, 70)) * omhul(0.12, 0.004), 0, 0.5))
@klank("plof", "grap", "iets zachts valt neer")
def _(r): return rij(0.3, (toon(glij(0.22, 160, 62), (1, 0.3, 0.1)) * omhul(0.22, 0.003, 0.26), 0, 1.1), (ruis(0.14, r, 250, 2600) * omhul(0.14, 0.002), 0, 1.6))
@klank("glinster", "grap", "glinsters: iets bijzonders gebeurt")
def _(r):
    uit = np.zeros(n_(1.3)); trap = [784, 880, 988, 1175, 1319, 1568, 1760, 1976, 2349]
    for i in range(16): leg(uit, bel_(trap[min(8, max(0, i // 2 + int(r.integers(-1, 2))))], 0.35), 0.05 * i + r.uniform(0, 0.012), 0.35 + 0.65 * r.random())
    return galm(uit, 0.3, 0.9)
@klank("ster", "grap", "een sterretje twinkelt")
def _(r): return galm(rij(0.5, (bel_(1568, 0.3), 0), (bel_(1976, 0.4), 0.07), (bel_(2349, 0.3, 0.5), 0.15)), 0.25)

# ================================================================== deur, hout en touw
@klank("deur", "ding", "een deur gaat krakend open")
def _(r):
    d = 0.85; n = n_(d); t = np.arange(n) / HZ
    tempo = np.interp(t / d, [0, 0.3, 0.7, 1], [34, 62, 88, 46]) * (1 + 0.15 * uniform_filter1d(r.normal(size=n), 2000) / 0.03 * 0.3)
    puls = np.diff(np.floor(np.cumsum(tempo) / HZ), prepend=0) * r.uniform(0.5, 1, n)
    y = sum(filter_(puls, 'band', [f * 0.93, f * 1.07], 1) * g for f, g in ((410, 1), (930, 0.9), (1650, 0.6), (2700, 0.3)))
    y = y / np.abs(y).max() * bol(d, 0.15, 0.3)
    return rij(d + 0.1, (tikje(r, 0.02, 500, 4000), 0, 0.6), (y, 0.05, 1.0))
@klank("klop", "ding", "er klopt iemand")
def _(r): return rij(0.62, *[(staven(0.13, [(330, 1, 0.12), (610, 0.6, 0.07), (1100, 0.3, 0.04)]) + rij(0.13, (tikje(r, 0.01, 500, 3500), 0, 0.7)), t0, s) for t0, s in ((0, 0.8), (0.17, 1), (0.34, 0.9))])
@klank("krak", "ding", "een plank kraakt")
def _(r):
    uit = np.zeros(n_(0.35)); t = 0.0
    for i in range(13): leg(uit, hout_(r.uniform(420, 900), 0.05, r), t, r.uniform(0.3, 1)); t += r.uniform(0.006, 0.045) * (1 - i / 20)
    return uit
@klank("touw", "ding", "een touw dat rekt")
def _(r):
    uit = np.zeros(n_(0.6)); t = 0.0
    while t < 0.5: leg(uit, filter_(ruis(0.03, r, 300, 2200), 'band', [500, 1100], 1) * omhul(0.03, 0.002), t, r.uniform(0.3, 1)); t += r.uniform(0.012, 0.05)
    return uit

# ================================================================== dieren
@klank("giechel", "dier", "een dier giechelt", keer=2)
def _(r):
    uit = np.zeros(n_(0.95)); t = 0.0; h = r.uniform(520, 610)
    for i in range(6): d = 0.085; leg(uit, stem(glij(d, h * 1.12, h * 0.95), [(0, (380, 2100, 3000)), (1, (450, 1900, 2900))], schor=0.25, r=r, val=-8) * bol(d, 0.2, 0.5), t, 0.75 + 0.25 * (i % 2)); t += r.uniform(0.115, 0.14); h *= r.uniform(0.94, 1.03)
    return uit
@klank("hoeven", "dier", "getrippel van pootjes")
def _(r): return rij(0.75, *[(hout_(r.uniform(600, 760), 0.05, r), 0.085 * i + r.uniform(0, 0.01), r.uniform(0.6, 1)) for i in range(8)])

# ================================================================== water en wind
@klank("plons", "natuur", "iets valt in het water")
def _(r):
    uit = np.zeros(n_(0.75)); leg(uit, ruis(0.5, r, 350, 5500, -3) * omhul(0.5, 0.012, 0.42), 0.01, 1.0); leg(uit, toon(glij(0.12, 420, 130), (1, 0.2)) * omhul(0.12, 0.003), 0, 0.8)
    for i in range(9): leg(uit, druppel_(r.uniform(420, 1300), r.uniform(0.04, 0.08)), 0.12 + r.uniform(0, 0.5), r.uniform(0.1, 0.4))
    return uit
@klank("plonsje", "natuur", "een klein plonsje", keer=2)
def _(r): return rij(0.35, (toon(glij(0.07, 700, 260), (1, 0.1)) * omhul(0.07, 0.002), 0, 0.6), (ruis(0.14, r, 900, 7000) * omhul(0.14, 0.004), 0, 0.6), (druppel_(r.uniform(700, 1000)), 0.08, 0.7), (druppel_(r.uniform(900, 1500), 0.05), 0.19, 0.35))
@klank("blaadjes", "natuur", "blaadjes dwarrelen neer")
def _(r):
    uit = np.zeros(n_(1.1))
    for i in range(26): d = r.uniform(0.03, 0.09); leg(uit, ruisglij(d, r, glij(d, r.uniform(2500, 5500), r.uniform(2000, 4500)), 0.5) * bol(d, 0.2, 0.7), 1.0 * r.beta(1.3, 2.2), r.uniform(0.1, 0.8))
    return uit

# ================================================================== stappen
def stap_(r, d, laag, hoog, tik=None, korrel=0, helling=0.0, bas=0.4):
    uit = ruis(d, r, laag, hoog, helling) * bol(d, 0.15, 0.7)
    uit = rij(d + 0.02, (uit, 0, 0.6), (toon(glij(0.07, r.uniform(120, 150), 75)) * omhul(0.07, 0.004), 0, bas))
    for i in range(korrel): leg(uit, tikje(r, 0.01, laag, hoog), d * r.beta(1.5, 2), r.uniform(0.2, 0.9))
    if tik is not None: leg(uit, tik, 0)
    return uit
@klank("stap_hout", "stap", "stap op hout", keer=2)
def _(r): h = r.uniform(175, 215); return stap_(r, 0.05, 300, 2500, tik=staven(0.15, [(h, 1.1, 0.13), (h * 2.1, 0.6, 0.08), (h * 3.9, 0.3, 0.04)]))
@klank("stap_steen", "stap", "stap op steen", keer=2)
def _(r): h = r.uniform(900, 1150); return stap_(r, 0.045, 700, 6500, tik=staven(0.05, [(h, 0.4, 0.03), (h * 1.9, 0.3, 0.02)]), korrel=2)

@klank("klik", "ding", "een klikje van steen of schelp")
def _(r): return (staven(0.09, [(1650, 1, 0.05), (3100, 0.5, 0.03)]) + rij(0.09, (tikje(r, 0.006), 0, 0.5))) * lijn(0.09, (0, 0), (0.04, 1), (1, 1))

@klank("hand_klik", "ding", "twee letters pakken elkaar vast: een zachte klik van hout, en een toontje dat even omhoog gaat")
def _(r): return rij(0.34, (staven(0.12, [(620, 1, 0.05), (1310, 0.5, 0.03), (2480, 0.2, 0.015)]) + rij(0.12, (tikje(r, 0.006), 0, 0.3)), 0, 0.9), (staven(0.26, [(784, 0.5, 0.1), (1568, 0.16, 0.05)]), 0.045, 0.7)) * lijn(0.34, (0, 0), (0.012, 1), (0.8, 1), (1, 0))

@klank("vleugels", "dier", "een vogel fladdert op")
def _(r): return rij(0.8, *[(ruis(0.06, r, 250, 3000, -2) * bol(0.06, 0.4, 0.5), 0.068 * i, 1 - 0.07 * i) for i in range(11)])
