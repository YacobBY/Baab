# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 7: de tonen van de vier dikke letters, en van Jaa zonder lichtjes. Een recept werkt zoals in effecten.py. De geluidjes van de plekken en de spelletjes staan in hun eigen bestand.

Dik is laag, en dit zijn de laatste vier van het liedje van de stad. Verhaal 6 eindigde op de d. Van daar is het een trapje af naar huis:

    saad c3   taa_dik b2   dhaa_dik a2   daad g2          (LETTER)          na   qaaf c4   ajn fis3   ghajn e3   haa_dik d3

d, c, b, a, g: zo hoort iedereen dat het bij Daad af is, en dat er iets mist zolang het bij de d of de e stopt. Boven Daad klinkt een klein belletje op de g van Raa: zijn lichtje.
Zo laag geeft een telefoon niets: het octaaf en de twee daarboven klinken daarom harder mee dan bij de letters uit de keel.
"""
from klank import *
from effecten import klank
from stad import letter_, tikje, hout_, klokspel, hz, D3, G2, G5

C3, B2, A2 = 48, 47, 45
LETTER = {'saad': C3, 'taa_dik': B2, 'dhaa_dik': A2, 'daad': G2}
LIEDJE = [(C3, 1), (B2, 0.5), (A2, 0.5), (G2, 2)]                    # saad taa_dik dhaa_dik daad

def _dik(m, r, **kw):
    x = letter_(m, r, **kw); d = len(x) / HZ - 0.02
    leg(x, toon(np.full(n_(d), hz(m + 12)), (1, 0.7, 0.45, 0.2)) * omhul(d, 0.005, 0.9), 0.0, 0.45); return x

@klank("letter_saad", "deun", "de toon van Saad: langzaam, met een sliert van een slak erachteraan")
def _(r):
    x = _dik(LETTER['saad'], r, lang=1.2); d = 0.8
    leg(x, ruis(d, r, 900, 3600, -5) * lijn(d, (0, 0), (0.3, 1), (0.6, 0.7), (1, 0)), 0.12, 0.13); return x
@klank("letter_taa_dik", "deun", "de toon van de dikke Taa: tok, op een trommel")
def _(r):
    x = _dik(LETTER['taa_dik'], r); d = 0.32
    leg(x, toon(np.full(n_(d), hz(LETTER['taa_dik'] + 12)) * lijn(d, (0, 1.5), (0.05, 1), (d, 0.96)), (1, 0.4, 0.2)) * omhul(d, 0.002, 0.16), 0.0, 0.5)
    leg(x, tikje(r, 0.014, 300, 1500), 0.0, 0.5); leg(x, hout_(240, 0.03), 0.0, 0.5); return x
@klank("letter_dhaa_dik", "deun", "de toon van Zaa: een dikke hommel die meezoemt")
def _(r):
    x = _dik(LETTER['dhaa_dik'], r, lang=1.15); d = 0.85; t = np.arange(n_(d)) / HZ
    leg(x, toon(hz(LETTER['dhaa_dik'] + 12) * (1 + 0.012 * np.sin(2 * np.pi * 6.5 * t)), (0.5, 0.7, 0.6, 0.5, 0.35, 0.25, 0.15)) * lijn(d, (0, 0), (0.12, 1), (0.6, 0.8), (d, 0)), 0.04, 0.22); return x
@klank("letter_daad", "deun", "de toon van Daad: de laatste van het liedje, met zijn lichtje erboven")
def _(r):
    x = _dik(LETTER['daad'], r, lang=1.35); leg(x, klokspel(G5, 1, 0.42, r)[:len(x) - n_(0.12)], 0.12); return x
@klank("letter_jaa_kaal", "deun", "de toon van Jaa zonder lichtjes: die van Jaa, slaperig, een octaaf lager")
def _(r):
    from tuin import LETTER as TWEEDE
    return 0.7 * letter_(TWEEDE['jaa'] - 12, r, lang=1.1)
