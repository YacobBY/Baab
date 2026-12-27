# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles in het trapgat staat, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding staat. Een tekening, en twee keer gebruikt: onderin (hoofdstukje 31) en halverwege (32).
## Verschuif je hier iets, kijk dan ook spel/plekken/trapgat/trapgat.json na (test_trapgat_plek.gd vergelijkt ze).
##
## Van boven naar beneden. Op een staande tablet zie je rij 76 tot 308, op een telefoon rij 0 tot 324:
##   0 tot 112     de trap van onderen, die om het donkere gat heen omhoog draait (het gat zelf: rij 60 tot 108)
##   89 tot 135    de borden: links de zomer, rechts het raam
##   150 tot 186   Sabir op zijn richel, en daarnaast het glas
##   136 tot 218   het raam. Links de deur van de zomer (140 tot 247), of het luikje (186 tot 247) met zijn bord
##   179 tot 268   de trommel op zijn krukje
##   240 tot 360   de vloer; links gaan de treden omhoog, rechts omlaag

const NUL := Vector2i(135, 262)              ## de pixel van voxel (0, 0, 0)
const OOG := 180.0                           ## op deze rij lopen de stenen recht: daarboven hangen ze door, daaronder staan ze bol
const GAT := Vector2(135, 84)
const GATR := Vector2(54, 24)
const HOEK := Vector2i(118, 168)             ## de hoek van de richel: hier hangt Sabir overheen
const RICHEL := 182                          ## tot hier loopt hij door
const SABIRBORD := Rect2i(124, 179, 58, 34)
const GLAS := Vector2i(165, 168)
const RAAM := Rect2i(188, 136, 62, 82)       ## de opening
const RAAMBORD := Rect2i(181, 89, 76, 41)
const RAAMHOUT := Rect2i(185, 93, 68, 33)
const PLAS := Vector2i(206, 250)
const DEUR := Rect2i(8, 140, 74, 107)        ## de deur van de zomer
const ZOMERBORD := Rect2i(9, 100, 72, 35)
const ZOMERHOUT := Rect2i(13, 104, 64, 27)
const LUIK := Rect2i(14, 187, 58, 60)
const LUIKBORD := Rect2i(17, 142, 52, 39)
const LUIKHOUT := Rect2i(21, 146, 44, 31)
const KRUK := Vector2i(137, 228)             ## de bovenkant van het krukje: hier staat de trommel
const KRUKVOET := 268
const TROMMELBORD := Rect2i(113, 235, 48, 31)
const TROMMELHOUT := Rect2i(116, 238, 42, 25)
const PLANK := Vector2i(93, 250)
const OP := Rect2i(0, 254, 52, 64)           ## de treden omhoog
const AF := Rect2i(230, 272, 40, 50)         ## en omlaag

## Waar de vloer begint: aan de zijkanten lager, want daar is de muur dichterbij.
static func vloer(x: float) -> float: return OOG + 60.0 * bol(x)
## Waar de muur ophoudt en de trap boven je hoofd begint.
static func plafond(x: float) -> float: return 116.0 - 26.0 * pow((x - 135.0) / 150.0, 2.0)
static func bol(x: float) -> float: return 1.0 + 0.35 * pow((x - 135.0) / 150.0, 2.0)
