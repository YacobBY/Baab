# SPDX-License-Identifier: GPL-3.0-or-later
"""Verhaal 6: de tonen van de vier letters uit de keel, en van het losse vogeltje. Een recept werkt zoals in effecten.py. De geluidjes van de plekken en de spelletjes staan in hun eigen bestand.

Achter in de keel is het laag: deze vier zijn de kelder van de ladder. In de volgorde qaaf ajn ghajn haa_dik, zoals hun bootjes 's nachts op zee liggen, zijn ze het zesde stukje:

    qaaf c4   ajn fis3   ghajn e3   haa_dik d3          (LETTER)          na   chaa c5   djiem c6   dhaal fis5   faa fis4

Het loopt trap af, naar de d: van daar is het nog een stap omhoog naar de g, en dat is thuis. Verhaal 7 mag die zetten, helemaal bovenin (fis6, a6 en b6 zijn nog vrij).
Het losse vogeltje is geen letter en krijgt dus geen eigen trede: het hikt op die van Alif.
"""
from klank import *
from effecten import klank
from stad import letter_, tikje, hout_, hz, C4, FIS3, E3, D3

LETTER = {'qaaf': C4, 'ajn': FIS3, 'ghajn': E3, 'haa_dik': D3}
LIEDJE = [(C4, 1), (FIS3, 0.5), (E3, 0.5), (D3, 2)]                  # qaaf ajn ghajn haa_dik

def _laag(m, r, **kw):
    """een lage toon met zijn octaaf en de kwint daarboven zacht mee: anders is er op een telefoon niets van te horen"""
    x = letter_(m, r, **kw); d = len(x) / HZ - 0.02
    leg(x, toon(np.full(n_(d), hz(m + 12)), (1, 0.55, 0.3)) * omhul(d, 0.005, 0.8), 0.0, 0.26); return x

@klank("letter_haa_dik", "deun", "de toon van de diepe Haa: een warme zucht op koud koper")
def _(r):
    x = _laag(LETTER['haa_dik'], r, lang=1.15); d = 0.85
    leg(x, ruis(d, r, 500, 3200, -4) * lijn(d, (0, 0), (0.22, 1), (0.55, 0.75), (1, 0)), 0.07, 0.17); return x
@klank("letter_qaaf", "deun", "de toon van Qaaf: een ooievaar die twee keer klept")
def _(r):
    x = _laag(LETTER['qaaf'], r)
    for t, s in ((0.30, 0.42), (0.40, 0.34), (0.56, 0.24), (0.66, 0.18)): leg(x, tikje(r, 0.012, 600, 2600) + 0.8 * hout_(760, 0.012), t, s)
    return x
@klank("letter_ajn", "deun", "de toon van Ajn: hij knijpt even, als een knipoog")
def _(r):
    x = _laag(LETTER['ajn'], r); t = np.arange(len(x)) / HZ
    return x * (1 - 0.86 * np.exp(-((t - 0.36) / 0.035) ** 2))
@klank("letter_ghajn", "deun", "de toon van Ghajn: gorgelen, met belletjes")
def _(r):
    x = _laag(LETTER['ghajn'], r, lang=1.1); d = 0.7; t = np.arange(n_(d)) / HZ
    leg(x, ruis(d, r, 350, 1900, -3) * lijn(d, (0, 0), (0.2, 1), (0.7, 0.8), (1, 0)) * (0.5 + 0.5 * np.sin(2 * np.pi * (17 + 5 * t) * t)) ** 2, 0.1, 0.24); return x
@klank("letter_hamza", "deun", "de toon van het losse vogeltje: die van Alif, twee keer kort afgeknipt, als een hik")
def _(r):
    from stad import LETTER as EERSTE
    x = np.zeros(n_(0.75))
    for t, m, d, s in ((0.0, EERSTE['alif'], 0.13, 0.9), (0.2, EERSTE['alif'] + 12, 0.2, 0.75)):      # hik, en stilte: de klank stopt in de keel
        y = letter_(m, r)[:n_(d)]; leg(x, y * lijn(d, (0, 1), (d - 0.025, 1), (d, 0)), t, s)
    return x
