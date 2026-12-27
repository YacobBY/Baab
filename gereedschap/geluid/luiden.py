# SPDX-License-Identifier: GPL-3.0-or-later
"""De bel op de berg van verhaal 5 (docs/VERHAAL-5.md, "Zo gaat luiden"): kort, lang, en van ver. Een recept werkt zoals in effecten.py.

De stem zegt "dja" of "djaaa" eroverheen: de bel zet dus zacht in, en zit eronder (rond 400 Hz en boven 2 kHz), niet waar je de a hoort."""
from klank import *
from effecten import klank
from effecten import hout_

BEL = ((0.5, 0.5, 1.5), (1.0, 1.0, 1.0), (1.19, 0.55, 0.8), (1.5, 0.35, 0.6), (2.0, 0.6, 0.55), (2.67, 0.22, 0.3), (4.1, 0.14, 0.14))      # zo klinkt een gegoten bel: een brom, de slag, een kleine terts
def bel_(f, d, lang):
    x = staven(d, [(f * k, a, q * lang) for k, a, q in BEL], 0.002)
    t = np.arange(len(x)) / HZ
    return x * (1 + 0.12 * np.sin(2 * np.pi * 5.2 * t) * np.minimum(1, t / 0.4))      # hij zweeft een beetje

@klank("bel_kort", "ding", "de bel, een keer, en dan houdt iemand hem vast: djing")
def _(r): return galm(rij(0.75, (bel_(415.3, 0.6, 0.55), 0, 1.0), (hout_(900, 0.03, r), 0, 0.25)), 0.16, 0.5)
@klank("bel_lang", "ding", "de bel, vol, en hij blijft hangen: djinggg")
def _(r): return galm(rij(2.3, (bel_(415.3, 2.1, 2.3), 0, 1.0), (bel_(415.3, 1.4, 1.6), 0.5, 0.45), (hout_(900, 0.03, r), 0, 0.25)), 0.25, 1.0)
@klank("echo_kort", "ding", "de berg luidt hem na, kort en van ver")
def _(r): return galm(filter_(bel_(415.3, 0.5, 0.5), 'low', 1700, 2), 0.7, 1.4)
@klank("echo_lang", "ding", "de berg luidt hem na, lang en van ver")
def _(r): return galm(filter_(bel_(415.3, 1.6, 1.9), 'low', 1700, 2), 0.7, 1.8)
@klank("touw_trek", "ding", "een dik touw loopt over een balk: krrk")
def _(r):
    d = 0.3; x = np.zeros(n_(d))
    for k in range(9): leg(x, hout_(r.uniform(260, 420), 0.04, r) * r.uniform(0.4, 1), 0.02 + 0.026 * k, 0.5)
    return x + 0.35 * ruis(d, r, 300, 1800, -3) * bol(d, 0.2, 0.5)
@klank("touw_klik", "ding", "het touw klikt vast: klik, en Alif springt erbij")
def _(r): return rij(0.3, (hout_(1250, 0.05, r), 0, 1.0), (staven(0.25, ((1245, 0.6, 0.14), (1866, 0.4, 0.1))), 0.03, 0.6))
@klank("duif", "ding", "een duif klappert op: frr", 2)
def _(r):
    d = 0.42; x = np.zeros(n_(d))
    for k in range(6): leg(x, ruis(0.05, r, 500, 3800, -3) * bol(0.05, 0.3, 0.6), 0.02 + 0.058 * k, 1.0 - k * 0.12)
    return x
@klank("duiven_op", "ding", "alle duiven tegelijk door de bel heen")
def _(r):
    d = 1.7; x = np.zeros(n_(d))
    for k in range(44): leg(x, ruis(0.05, r, 450, 4200, -3) * bol(0.05, 0.3, 0.6), r.uniform(0, 1) ** 1.3 * 1.55, r.uniform(0.3, 1.0))
    return x
