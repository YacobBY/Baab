# SPDX-License-Identifier: GPL-3.0-or-later
"""De geluiden van de stad: wat Baab zelf heeft en Leesspel niet. Een recept werkt zoals in effecten.py.

Het liedje van de stad staat in G: g a b d e, een gewone vrolijke ladder waarin elke noot bij elke andere past. Elke letter heeft er een eigen toon in:

    alif b4   baa d5   noen e5   raa g5          (LETTER)

Zo na elkaar (lang, kort, kort, lang) is dat het begin van het liedje. In een andere volgorde klinkt het ook, dus elk woord heeft vanzelf een eigen wijsje; en
baabaa (d b d b) is de roep waarmee elk kind zijn papa roept. Alles wat een toon heeft (lichtjes, poort, film) past in dezelfde ladder.
"""
from klank import *
import effecten as F
from effecten import klank, bel_, hout_, tikje

def hz(m): return 440 * 2 ** ((m - 69) / 12)
G2, C3, D3, E3, FIS3, G3, A3, B3, C4, D4, E4, FIS4, G4 = 43, 48, 50, 52, 54, 55, 57, 59, 60, 62, 64, 66, 67
A4, B4, D5, E5, FIS5, G5, A5, B5, D6, E6, G6 = 69, 71, 74, 76, 78, 79, 81, 83, 86, 88, 91
LETTER = {'alif': B4, 'baa': D5, 'noen': E5, 'raa': G5}
LIEDJE = [(B4, 1), (D5, 0.5), (E5, 0.5), (G5, 2)]                    # (noot, tellen)
# Hoe het verder gaat: geluid -> (begin in s, s per tel, noten). keur.py luistert na of ze er ook echt zo in zitten.
WIJS = {'deur_titel': (0.5, 0.13, [(m, 1) for m in LETTER.values()]), 'vondst': (0, 0.15, [(D5, 1), (G5, 1), (B5, 1)]), 'einde': (0, 0.48, LIEDJE[:3] + [(G5, 1.5), (E5, 0.5), (A5, 1), (FIS5, 1), (G5, 3)]),
    'film_nacht': (0.6, 0.62, LIEDJE + [(E5, 1), (D5, 1), (B4, 2), (D5, 1), (B4, 0.5), (E5, 0.5), (G5, 2), (A5, 2)]), 'film_ochtend': (4.0, 0.5, LIEDJE[:3] + [(G5, 1.5), (A5, 0.5), (B5, 3)])}

# ------------------------------------------------------------------ instrumenten: f(noot, s, sterkte, toeval) -> rij
def speeldoos(m, d, v, r):
    """Een stalen tandje dat van een pin springt; het houten kastje bromt een tikje mee."""
    h = hz(m); return (staven(1.9, [(h, 1, 1.7), (h * 2.003, 0.16, 0.9), (h * 6.27, 0.03, 0.12)], 0.002) + rij(1.9, (hout_(330, 0.05, r), 0, 0.05))) * v
def harp(m, d, v, r): return snaar(hz(m), 1.6, r, 0.75, 0.9965, 0.4) * v
def klokspel(m, d, v, r): h = hz(m); return staven(0.9, [(h, 1, 0.9), (h * 2.76, 0.16, 0.35), (h * 5.4, 0.04, 0.12)], 0.002) * v
def bas(m, d, v, r): e = min(1.2, d + 0.15); return toon(np.full(n_(e), hz(m)), (1, 0.55, 0.28, 0.12, 0.05)) * omhul(e, 0.008, 1.5) * v
def deken(m, d, v, r):
    """Een zachte lange toon onder de rest."""
    h = hz(m); x = sum(toon(np.full(n_(d), h * s), (1, 0.3, 0.14, 0.05), f) for s, f in ((1.0012, 0.0), (0.9988, 1.1)))
    return x * 0.5 * bol(d, min(0.45, 0.35 / d), min(0.5, 0.8 / d)) * v
def ocarina(m, d, v, r):
    e = d + 0.09; t = np.arange(n_(e)) / HZ; h = hz(m)
    f = h * (1 + 0.006 * np.clip((t - 0.22) / 0.3, 0, 1) * np.sin(2 * np.pi * 5.2 * t)) * (1 - 0.018 * np.exp(-t / 0.018))
    s = np.sin(np.minimum(1, t / 0.045) * np.pi / 2) * np.sin(np.clip((e - t) / 0.09, 0, 1) * np.pi / 2) * (0.88 + 0.12 * np.exp(-t / 0.25))
    return (toon(f, (1, 0.12, 0.09, 0.02)) + 0.14 * ruisglij(e, r, np.full(n_(e), h * 2), 0.5)) * s * v

def wijs(uit, instrument, v, r, bij, tel, noten):
    """Zet een wijsje in `uit`, vanaf `bij` s; noten = [(noot, tellen), ...]"""
    for m, l in noten: leg(uit, instrument(m, l * tel, v * r.uniform(0.94, 1.03), r), bij); bij += l * tel
def leg_deken(uit, r, v, *stukken):
    """stukken = [(begin, duur, (noten)), ...]"""
    for t, l, noten in stukken:
        for m in noten: leg(uit, deken(m, l, v, r), t)
def tokkel(uit, r, bij, noten, v, stap=0.03):
    for i, m in enumerate(noten): leg(uit, harp(m, 1, v, r), bij + stap * i)
def klokjes(uit, noten, bij, stap, v, lang=0.32, groei=1.0):
    """Kleine klokjes na elkaar; v = een sterkte, of een rij; groei: elke stap zoveel keer langer."""
    for m, s in zip(noten, np.broadcast_to(v, len(noten))): leg(uit, bel_(hz(m), lang), bij, s); bij += stap; stap *= groei
def hm_(r, d, noten, mond, vals=0.0, tril=0.006):
    """Neurien met de mond dicht: hm, hm-hm. noten = [(begin, duur, noot[, noot aan het eind]), ...]. Voor elke hm een zuchtje door de neus; de toon staat nooit helemaal stil."""
    uit = np.zeros(n_(d))
    for t0, l, m, *eind in noten:
        n = n_(l); t = np.arange(n) / HZ; m += vals; w = uniform_filter1d(uniform_filter1d(r.normal(size=n), 3000), 3000)
        f = glij(l, (0, hz(m - 0.8)), (min(0.3, 0.06 / l), hz(m)), (0.6 if eind else 0.75, hz(m)), (1, hz(eind[0] + vals if eind else m - 0.5))) * (1 + 0.004 * w / (np.std(w) + 1e-9))
        x = stem(f, [(0, mond), (1, mond)], tril=tril, hz=r.uniform(4.5, 5.6), val=-12)
        leg(uit, x * np.sin(np.clip(np.minimum(t / 0.045, (l - t) / 0.12), 0, 1) * np.pi / 2) ** 2 * (1 - 0.35 * t / l), t0); leg(uit, ruisglij(0.09, r, glij(0.09, 900, 1500), 0.7) * bol(0.09, 0.4, 0.5), t0 - 0.05, 0.07)
    return filter_(uit, 'low', 1100, 1)

# ================================================================== de letters
def letter_(m, r, f=1.0, land=0.0, tik=(), lang=1.0):
    """Een houten staafje en een snaar samen: warm en kort. f: hoe de toon beweegt (kromme, 1 = recht); land: zo lang glijdt hij alleen, dan pas komen hout en snaar; tik: [(s, sterkte)] stuitertjes erna."""
    d = 1.05 * lang; h = hz(m); x = 0.8 * toon(np.ones(n_(d)) * f * h) * omhul(d, 0.004, 1.5 * lang, land)
    leg(x, toon(np.full(n_(d - land), h), (0, 0.24, 0.09)) * omhul(d - land, 0.003, 0.6) + 0.14 * toon(np.full(n_(d - land), h * 3.93)) * omhul(d - land, 0.002, 0.13) + 0.16 * toon(np.full(n_(d - land), h / 2), (1, 0.3)) * omhul(d - land, 0.01, 0.9), land, 0.8)
    leg(x, snaar(h, d, r, 0.85, 0.994, 0.35), land, 0.5)
    for t, s in ((land, 0.15), *tik): leg(x, tikje(r, 0.012, 400, 2500) + 0.6 * hout_(1000, 0.012), t, s)
    return galm(x, 0.15, 0.6)
tijd = np.arange(n_(1.05)) / HZ
@klank("letter_alif", "deun", "de toon van Alif: recht en lang")
def _(r): return letter_(LETTER['alif'], r, lang=1.25)
@klank("letter_baa", "deun", "de toon van Baa: hij stuitert na")
def _(r): return letter_(LETTER['baa'], r, tik=((0.17, 0.3), (0.29, 0.18), (0.37, 0.1)))
@klank("letter_noen", "deun", "de toon van Noen: hij neuriet mee")
def _(r): x = letter_(LETTER['noen'], r, 1 + 0.005 * np.clip((tijd - 0.12) / 0.2, 0, 1) * np.sin(2 * np.pi * 5.2 * tijd)); leg(x, hm_(r, 1.0, [(0.08, 0.8, E4)], (330, 1000, 2300)), 0, 0.17); return x
@klank("letter_raa", "deun", "de toon van Raa: roetsj, erin geglijd")
def _(r): return letter_(LETTER['raa'], r, 2 ** (4 / 12 * np.clip(1 - tijd / 0.11, 0, 1) ** 1.6), 0.1)

# Drie letters door elkaar (laag, midden, hoog); de laatste vraagt iets: hm?
BROM = [[[(0.3, 0.55, A3), (1.0, 0.3, G3), (1.4, 0.75, G3)], [(0.0, 0.28, B3), (0.36, 0.28, B3), (0.75, 0.5, D4), (1.6, 0.4, B3)], [(0.15, 0.3, D4), (0.55, 0.3, E4), (1.05, 0.55, D4), (1.75, 0.5, D4, E4)]],
    [[(0.0, 0.8, G3), (1.0, 0.3, A3), (1.4, 0.7, G3)], [(0.45, 0.25, D4), (0.8, 0.25, D4), (1.15, 0.6, D4), (1.85, 0.35, B3)], [(0.2, 0.25, E4), (0.65, 0.5, B3), (1.3, 0.25, B3), (1.65, 0.5, D4, E4)]],
    [[(0.05, 0.42, G3), (0.55, 0.3, G3), (1.0, 0.75, A3)], [(0.3, 0.3, B3), (0.7, 0.3, D4), (1.1, 0.3, B3), (1.5, 0.5, B3)], [(0.5, 0.25, E4), (0.85, 0.25, E4), (1.25, 0.25, D4), (1.75, 0.5, E4, G4)]]]
@klank("brom", "slaap", "slapende letters: drie die door elkaar neurien, en niet weten wie ze zijn", keer=3)
def _(r, i): return galm(sum(s * hm_(r, 2.35, groep, mond, vals, tril) for groep, s, mond, vals, tril in zip(BROM[i], (1, 0.85, 0.7), ((300, 900, 2100), (330, 1000, 2300), (360, 1150, 2600)), (0.0, 0.15, -0.12), (0.004, 0.006, 0.009))), 0.12, 0.5)

def roep_(r, *keren):
    """De meeuw roept: aaa! keren = (duur, sterkte), ..."""
    uit = np.zeros(n_(sum(d + 0.07 for d, _ in keren))); t = 0.0
    for d, s in keren:
        h = 940 * r.uniform(0.96, 1.05); x = stem(glij(d, (0, h * 0.8), (0.22, h * 1.15), (0.6, h), (1, h * 0.78)), [(0, (1287, 1832, 2794)), (1, (1210, 1722, 2626))], schor=0.02, r=r, tril=0.025, hz=9, val=-4.4, breed=0.9) * bol(d, 0.12, 0.4)
        leg(uit, x / np.abs(x).max(), t, s); t += d + 0.07
    return uit
@klank("krijs", "dier", "de meeuw op de paal, vlakbij: aaa! aa! aa!")
def _(r): return galm(roep_(r, (0.45, 1), (0.25, 0.88), (0.22, 0.76)), 0.2, 0.7)
@klank("meeuw", "ver", "dezelfde meeuw, ver weg boven zee", keer=2)
def _(r, i): return filter_(galm(roep_(r, *(((0.45, 1), (0.25, 0.88), (0.22, 0.76)), ((0.3, 0.8), (0.3, 1), (0.28, 0.9), (0.24, 0.7)))[i]), 0.5, 1.0, 2500), 'low', 3500, 1)

# ================================================================== de lichtjes: kleine klokjes, en wat lucht
@klank("lichtje_vlieg", "licht", "een lichtje schiet van de toren door de lucht")
def _(r):
    d = 0.72; uit = np.zeros(n_(0.95)); leg(uit, ruisglij(d, r, glij(d, (0, 700), (0.45, 2000), (1, 1300)), 0.5) * bol(d, 0.3, 0.5), 0, 0.55)
    klokjes(uit, (D5, G5, A5, B5, D6, E6, G6, E6, D6, B5, A5), 0.03, 0.05, 0.27 + 0.18 * np.sin(np.pi * np.arange(1, 12) / 12)); return galm(uit, 0.22, 0.6)
@klank("lichtje_land", "licht", "een lichtje landt in een puntje: helder, klein en blij")
def _(r): return galm(rij(0.6, (toon(glij(0.06, 390, 620), (1, 0.2)) * omhul(0.06, 0.003, 0.08), 0, 0.5), *[(klokspel(m, 0.5, v, r)[:n_(0.5)], t) for m, v, t in ((D6, 0.8, 0.015), (G6, 0.7, 0.095), (G5, 0.35, 0.095))]), 0.2, 0.6)
@klank("lichtje_op", "licht", "een lichtje zweeft weer weg: het zoekt nog. Een vraag, en niet iets dat mis is")
def _(r):
    uit = np.zeros(n_(1.2)); klokjes(uit, (G5, A5, B5, D6, E6), 0.02, 0.07, (0.4, 0.36, 0.33, 0.29, 0.26), 0.4, 1.25); leg(uit, ruisglij(1.0, r, glij(1.0, 700, 1900), 0.5) * bol(1.0, 0.45, 0.5), 0, 0.35); return galm(uit, 0.28, 0.8)

# ================================================================== de poort en de titeldeur
def plank_(r, laag=100, demp=28, d=0.4):
    """Een zware plank die ergens tegenaan komt: tonen die niet bij elkaar passen en snel uitsterven, en veel doffe klap. (Zuivere tonen klinken als een trommel.)"""
    t = np.arange(n_(d)) / HZ; x = sum(np.sin(2 * np.pi * h * t + r.uniform(0, 6)) * np.exp(-t * demp * (h / 200) ** 0.7) * (laag / h) ** 0.5 * r.uniform(0.6, 1) for h in laag * np.cumprod(np.r_[1, r.uniform(1.18, 1.75, 7)]))
    return (x / np.abs(x).max() + 3.9 * ruis(d, r, 120, 1500, -3) * np.exp(-t * demp * 1.5)) * np.minimum(1, t / 0.0015)
def klink_(r, h=800, d=0.07): return ruis(d, r, h, h * 4) * omhul(d, 0.0006, d * 0.7) + 0.35 * staven(d, [(h * 1.3, 1, d * 0.6), (h * 2.17, 0.6, d * 0.4)])
def kreun_(r, d, *tempo):
    """Hout dat kreunt: een stroeve reeks tikjes door de galm van een plank. tempo: tikjes per seconde."""
    n = n_(d); w = uniform_filter1d(uniform_filter1d(r.normal(size=n), 900), 900); puls = np.diff(np.floor(np.cumsum(glij(d, *tempo) * np.exp(0.16 * w / np.std(w))) / HZ), prepend=0) * r.uniform(0.5, 1, n)
    y = sum(filter_(puls, 'band', [b * 0.94, b * 1.06], 1) * s for b, s in ((560, 0.7), (900, 0.8), (1500, 0.6), (2500, 0.22))); return y / np.abs(y).max() * bol(d, 0.15, 0.3)

@klank("poort_open", "deun", "de zware poort: de klink, hout dat kreunt, open, en een warm akkoord")
def _(r):
    uit = np.zeros(n_(3.1)); leg(uit, klink_(r), 0, 0.5); leg(uit, plank_(r, 130, 45), 0.04, 0.5); leg(uit, kreun_(r, 1.0, 40, 54, 74), 0.2, 0.8); leg(uit, ruis(1.0, r, 120, 700, -3) * bol(1.0, 0.4, 0.4), 0.2, 0.3); leg(uit, plank_(r, 85), 1.22, 1.0)
    noten = (G3, D4, G4, B4, D5, G5); tokkel(uit, r, 1.32, noten, 0.44, 0.055); leg_deken(uit, r, 0.14, *[(1.32 + 0.055 * i, 1.7, (m,)) for i, m in enumerate(noten)]); leg(uit, klokspel(G6, 1, 0.14, r), 1.65); return galm(uit, 0.15, 0.7)
@klank("poort_dicht", "ding", "aan de dichte poort rammelen: hij geeft niet mee")
def _(r):
    uit = np.zeros(n_(0.8))
    for t, s in ((0, 0.7), (0.09, 0.9), (0.17, 0.7), (0.27, 1.0), (0.42, 0.5)): leg(uit, plank_(r, r.uniform(115, 135), 48, 0.25), t, s); leg(uit, klink_(r, r.uniform(700, 1000)), t + 0.015, 0.25 * s); leg(uit, klink_(r, r.uniform(1000, 1300), 0.05), t + 0.06, 0.18 * s)
    return galm(uit, 0.1, 0.4)
@klank("deur_titel", "deun", "de deur van het beginscherm gaat open en het licht komt naar buiten: de vier tonen van de letters")
def _(r):
    uit = np.zeros(n_(2.9)); leg(uit, klink_(r, 900), 0, 0.3); leg(uit, plank_(r, 150, 50, 0.2), 0.03, 0.35); leg(uit, kreun_(r, 0.45, 60, 92), 0.1, 0.28); leg(uit, ruisglij(1.5, r, glij(1.5, 500, 1900, 1200), 0.6) * bol(1.5, 0.5, 0.45), 0.25, 0.22)
    tokkel(uit, r, 0.5, LETTER.values(), 0.8, 0.13); [leg(uit, klokspel(m + 12, 1, 0.22, r), 0.5 + 0.13 * i) for i, m in enumerate(LETTER.values())]
    leg_deken(uit, r, 0.2, (0.7, 1.9, (G3, D4, G4, B4))); klokjes(uit, r.choice((G5, A5, B5, D6, E6), 9), 1.0, 0.09, np.linspace(0.09, 0.03, 9), 0.35); return galm(uit, 0.25, 0.9)

# ================================================================== de bootjes
def water_(r, d, *klotsen):
    """Water is een massa kleine luchtbellen: elke bel een kort tikje met een eigen toon dat iets stijgt en meteen uitsterft. klotsen = [(begin, duur, sterkte), ...]"""
    uit = np.zeros(n_(d) + n_(1.0))
    for t0, l, s in klotsen:
        b = np.zeros(n_(l) + n_(0.1))
        for t in r.uniform(0, l - 0.02, int(650 * l)):
            f = np.exp(r.uniform(np.log(330), np.log(3600))); q = 0.13 * f + 0.0072 * f ** 1.5; u = np.arange(n_(min(0.09, 5 / q))) / HZ
            leg(b, np.sin(2 * np.pi * f * u * (1 + 0.04 * q * u)) * np.exp(-q * u) * np.minimum(1, u / 0.0006), t, (330 / f) ** 0.35 * r.random() ** 2.8)
        leg(uit, b[:n_(l)] / np.std(b) * 0.1 * lijn(l, (0, 0), (0.2, 1), (0.5, 0.6), (1, 0)), t0, s)
    return uit[:n_(d)]
def romp_(r, d): return water_(r, d, *[(max(0, t + r.uniform(-0.08, 0.08)), r.uniform(0.7, 0.95), r.uniform(0.65, 1)) for t in np.arange(0, d - 0.7, 0.52)])
@klank("bootje_vaart", "natuur", "een zeilbootje vaart binnen: water klotst langs de romp")
def _(r): d = 2.3; return (romp_(r, d) + 0.05 * zee_(r, d, (0, 1.2, 1), (0.8, 1.3, 1))) * lijn(d, (0, 0.5), (0.2, 1), (0.75, 1), (1, 0))
@klank("bootje_aan", "ding", "het bootje legt aan: bonk tegen de kade, water, en het touw dat rekt")
def _(r):
    uit = np.zeros(n_(1.35)); leg(uit, plank_(r, 95, 24), 0.03, 1.0); leg(uit, plank_(r, 110, 30), 0.36, 0.4); leg(uit, water_(r, 1.2, (0, 0.7, 1), (0.4, 0.8, 0.7)), 0); leg(uit, F.LIJST["touw"][3](r), 0.55, 1.2); return uit
@klank("doek", "ding", "het doek gaat van de lading: hup")
def _(r):
    uit = np.zeros(n_(0.8)); leg(uit, ruisglij(0.5, r, glij(0.5, (0, 420), (0.55, 1500), (1, 700)), 0.7) * bol(0.5, 0.45, 0.4), 0, 0.8)
    for i in range(4): leg(uit, ruis(0.09, r, 160, 1900, -2) * omhul(0.09, 0.012), 0.12 + 0.085 * i + r.uniform(0, 0.015), 0.9 - 0.15 * i)
    leg(uit, ruis(0.16, r, 180, 1300, -2) * omhul(0.16, 0.01), 0.55, 0.5); return uit

# ================================================================== de film van het begin, zonder woorden
FILM = {'film_nacht': 0.0, 'film_uit': 9.2, 'film_vlucht': 12.8, 'film_ochtend': 19.0}          # dan begint elk stuk, in s; samen 28,5 s. Wat er binnen een stuk gebeurt staat in LEESMIJ.md
def zee_(r, d, *golven):
    """De zee, zacht. golven = [(begin, duur, sterkte), ...]"""
    uit = 0.25 * ruis(d, r, 220, 1000, -3)
    for t, l, s in golven: leg(uit, ruisglij(l, r, glij(l, (0, 380), (0.45, 1000), (0.58, 1250), (1, 600)), 0.9) * bol(l, 0.5, 0.5), t, s)
    return uit
def loopt_leeg(x, s=0.35):
    """Een speeldoos die afloopt: steeds trager, en dus ook steeds lager, tot `s` van zijn vaart."""
    n = len(x); return np.interp(np.cumsum(np.interp(np.linspace(0, 1, n), (0, 0.2, 1), (1, 1, s))), np.arange(n), x)
def fladder_(r, d, tempo, hoog):
    """Kleine vleugels: een rijtje zachte klapjes dat uitdooft."""
    uit = np.zeros(n_(d + 0.1)); t = 0.0; b = 0.6 / tempo
    while t < d: leg(uit, ruis(b, r, 300, hoog, -2) * bol(b, 0.4, 0.5), t, 1 - 0.5 * t / d); t += r.uniform(0.85, 1.15) / tempo
    return uit

@klank("film_nacht", "film", "de film, 1: een rustige nacht, en het liedje van de stad als speeldoos")
def _(r):
    d = 9.6; uit = 0.16 * zee_(r, d, (0.0, 5.0, 0.9), (4.4, 5.2, 0.8)) * bol(d, 0.12, 0.2)
    wijs(uit, speeldoos, 0.55, r, *WIJS['film_nacht'])
    leg_deken(uit, r, 0.1, (0.6, 2.8, (G3, B3, D4)), (3.08, 2.8, (E3, G3, B3)), (5.56, 1.3, (G3, B3, D4)), (6.49, 1.8, (G3, C4, E4)), (8.04, 1.5, (FIS3, A3, D4)))
    for t in (2.3, 4.9, 7.1): klokjes(uit, (D6, G6), t, 0.12, (0.05, 0.035), 0.45)                    # een lichtje dat knipoogt
    return galm(uit, 0.28, 1.2)
@klank("film_uit", "film", "de film, 2: de lamp van de toren flakkert, het liedje loopt leeg, en hij is uit")
def _(r):
    uit = np.zeros(n_(4.2)); d = 1.9; t = np.arange(n_(d)) / HZ; aan = np.ones(len(t)); s = 0.0       # aan: hoe hard de vlam brandt
    for a, b, laag in ((0.35, 0.5, 0.25), (0.75, 0.85, 0.35), (0.98, 1.22, 0.1), (1.45, 1.55, 0.3)): aan *= 1 - (1 - laag) * np.clip(np.minimum((t - a) / 0.03, (b + 0.1 - t) / 0.09), 0, 1); leg(uit, klokspel(G5, 1, 0.14, r), b + 0.01)
    leg(uit, sum(deken(m, d, 1, r) for m in (G3, D4, B4)) * aan, 0, 0.3)
    while s < d - 0.15: l = r.uniform(0.05, 0.12); leg(uit, ruis(l, r, 90, 900, -3) * bol(l, 0.3, 0.6) * (1.4 - 0.9 * aan[n_(s)]), s, 0.9 * r.uniform(0.4, 1)); s += r.uniform(0.055, 0.127)
    f = glij(1.25, (0, hz(G3)), (0.2, hz(G3)), (1, hz(G3) / 2.2)); leg(uit, sum(toon(f * q, (1, 0.35, 0.15, 0.06)) * v for q, v in ((1, 1), (1.5, 0.7), (2.5, 0.35))) * lijn(1.25, (0, 0), (0.12, 1), (0.6, 0.6), (1, 0)), 1.75, 0.16)      # hij zakt in
    x = np.zeros(n_(2.2)); wijs(x, speeldoos, 0.7, r, 0, 0.24, [(G5, 1), (E5, 1), (D5, 1), (B4, 1)]); leg(uit, loopt_leeg(x), 1.75)
    leg(uit, ruisglij(0.55, r, glij(0.55, 900, 300), 0.8) * lijn(0.55, (0, 0), (0.15, 1), (1, 0)), 3.0, 0.4); return galm(uit, 0.25, 1.0)
@klank("film_vlucht", "film", "de film, 3: alle lichtjes schrikken, stijgen op als een zwerm, en blijven hoog hangen")
def _(r):
    uit = np.zeros(n_(6.6)); trap = [G4, A4, B4, D5, E5, G5, A5, B5, D6, E6, G6]
    for i, m in enumerate((G4, B4, D5, G5)): leg(uit, klokspel(m, 1, 0.5, r), 0.022 * i)               # o!
    for i in range(92): u = (i / 92) ** 0.8; leg(uit, bel_(hz(trap[int(np.clip(round(1 + 7.5 * u + r.normal(0, 0.9)), 0, 10))]), 0.32), 0.12 + 3.6 * u + r.uniform(0, 0.03), 0.32 * r.uniform(0.35, 1))
    for i in range(26): t = 3.4 * (i / 26) ** 1.1 + r.uniform(0, 0.08); leg(uit, fladder_(r, r.uniform(0.25, 0.5), r.uniform(13, 22), 1800 + 500 * t), t, 0.5 * r.uniform(0.4, 1) * (1 - 0.15 * t))
    klokjes(uit, r.choice(trap[6:10], 20), 3.7, 0.127, 0.16 * r.uniform(0.35, 1, 20)); leg(uit, ruisglij(4.2, r, glij(4.2, (0, 420), (0.4, 1000), (0.8, 1700), (1, 1200)), 0.7) * lijn(4.2, (0, 0.2), (0.2, 1), (0.6, 0.7), (1, 0)), 0.05, 0.3)
    leg_deken(uit, r, 0.13, (0.3, 2.6, (G3, D4)), (2.2, 4.0, (E4, G4, B4))); return galm(uit, 0.3, 1.2)
@klank("film_ochtend", "film", "de film, 4: het wordt licht, er vaart een sloep binnen, een meeuw, en het liedje begint opnieuw")
def _(r):
    d = 9.8; uit = 0.2 * zee_(r, d, (0.2, 4.6, 0.8), (4.6, 4.8, 0.9)) * bol(d, 0.15, 0.2); leg(uit, romp_(r, 6.4) * bol(6.4, 0.4, 0.3), 2.2, 0.3)
    leg_deken(uit, r, 0.17, *[(0.1 + 0.35 * i, 5.2 - 0.35 * i, (m,)) for i, m in enumerate((G3, D4, G4, B4))])                        # de zon komt op
    for t, s, keren in ((2.4, 0.8, ((0.45, 1), (0.25, 0.88), (0.22, 0.76))), (7.0, 0.45, ((0.3, 0.8), (0.3, 1), (0.28, 0.9)))): leg(uit, galm(roep_(r, *keren), 0.2, 0.7), t, s)
    wijs(uit, ocarina, 0.34, r, *WIJS['film_ochtend'])
    for t, noten in ((4.0, (G3, B3, D4)), (5.0, (C4, E4, G4)), (5.75, (D3, A3, FIS4)), (6.0, (G3, B3, D4, G4))): tokkel(uit, r, t, noten, 0.3)
    leg(uit, F.LIJST["bootje_aan"][3](r), 8.1, 0.45); return galm(uit, 0.24, 1.0)

@klank("vondst", "deun", "iets gevonden, voor in de tas")
def _(r):
    uit = np.zeros(n_(1.3))
    for t, noten in ((0, (D5,)), (0.15, (G5,)), (0.3, (B5,)), (0.46, (D5, G5, D6))):
        for m in noten: leg(uit, harp(m, 1, 0.8, r)[:n_(0.8)] * omhul(0.8, 0.001, 1.6), t); leg(uit, klokspel(m, 1, 0.3, r)[:n_(0.8)], t)
    return galm(uit, 0.15, 0.6)
@klank("einde", "deun", "het slot van een hoofdstukje: de vier tonen van de letters, en thuis")
def _(r):
    uit = np.zeros(n_(5.2)); bij, tel, noten = WIJS['einde']
    for instrument, v, hoger in ((harp, 0.8, 0), (klokspel, 0.16, 12), (ocarina, 0.26, 0)): wijs(uit, instrument, v, r, bij, tel, [(m + hoger, l) for m, l in noten])
    for t, l, laag, rest in ((0, 2, G2, (B3, D4)), (2, 2, C3, (C4, E4)), (4, 2, D3, (FIS3, A3)), (6, 3.5, G2, (G3, B3, D4, G4))): leg(uit, bas(laag, 2 * tel, 0.5, r), t * tel); tokkel(uit, r, t * tel, rest, 0.4); leg_deken(uit, r, 0.15, (t * tel, l * tel, rest))
    klokjes(uit, (B5, D6, G6), 6 * tel + 0.12, 0.09, 0.12, 0.6); return galm(uit, 0.22, 0.9)
