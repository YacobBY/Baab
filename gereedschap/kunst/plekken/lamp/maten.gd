# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles in de lamp van de toren staat, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding staat.
## Verschuif je hier iets, kijk dan ook spel/plekken/lamp/lamp.json na (test_lamp.gd vergelijkt ze).
##
## Van boven naar beneden. Op een staande tablet zie je rij 84 tot 316, op een telefoon rij 0 tot 324:
##   0 tot 126     de lucht. Rechts de berg, tot rij 84
##   126 tot 168   de overkant: van links naar rechts het strand, de poort van de kade, het plein, de grote trap, de markt, de heuvel met de tuin, de brug, de berg
##   168 tot 234   het water, met links de haven
##   234 tot 252   de lage muur onder het glas; daaronder de vloer
const NUL := Vector2i(135, 262)        ## de pixel van voxel (0, 0, 0)
const EINDER := 126
const WAL := 167                       ## waar de stad het water raakt
const HAVEN := Rect2i(42, 168, 82, 20)

const LAMP := Vector2i(135, 262)
const LENS := Vector2(135, 143)        ## het hart: hier brandt de vlam
const LENSHALF := Vector2(29, 39)
const WIEL := Vector2(135, 0)
const STRAAL := 66.0                   ## het wiel is een trommel, een beetje van boven gezien
const RUIT := [186.0, 214.0]           ## de boven- en onderkant van een ruitje, helemaal opzij; vooraan BOLT lager
const BOLT := 8.0
const RUITJES := 28
const KAN := Vector2i(88, 268)
const LEUNING := Vector2i(234, 302)
const NEST := Vector2i(206, 31)

## De vensterbank en de ring bovenin lopen rond: de zijkanten zijn dichterbij.
static func boog(x: float) -> float: return 1.0 - sqrt(1.0 - pow((x - 134.5) / 172.0, 2.0))
static func bank(x: float) -> float: return 232.0 + 42.0 * boog(x)
static func plint(x: float) -> float: return 249.0 + 52.0 * boog(x)
static func ring(x: float) -> float: return 33.0 - 40.0 * boog(x)
const SPIJLEN := [14, 89, 181, 256]
