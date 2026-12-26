# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles op de markt staat, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding de grond raakt.
## Verschuif je hier iets, kijk dan ook spel/plekken/markt/markt.json na (test_markt.gd vergelijkt ze).
##
## Van achter naar voren. Op een staande tablet zie je rij 84 tot 316, op een telefoon rij 0 tot 324:
##   0 tot 78      de lucht, met links de toren en rechts een huis aan het water
##   78 tot 163    het water, voor twee bootjes die wachten en twee die liggen
##   163 tot 200   de rand van de kade, en de strook waar je achter de kramen langs loopt
##   100 tot 262   de twee kramen: bord, zonnescherm, luik, toonbank
##   132 tot 282   de haan op zijn kratten, iets voor de kramen
##   290 tot 318   hier staat iedereen

const EINDER := 78                     ## de rij waar de zee ophoudt
const KADE := 163                      ## hier begint de rand van de kade
const GROND := 262                     ## op deze rij staan de kramen; ook de pixel van voxel (0, 0, 0)
const TOREN := Vector2i(27, 101)
const HUIS := Rect2i(226, 22, 44, 146)
const VIS := Vector2i(45, GROND)       ## de viskraam
const DADEL := Vector2i(225, GROND)    ## de dadelkraam
const HALF := 41                       ## een kraam is twee keer zo breed
const BORD := Rect2i(-29, -162, 58, 36)      ## het bord, vanaf het voetpunt van zijn kraam
const HOUT := Rect2i(-24, -157, 48, 26)      ## het lege hout daarin
const SCHERM := -124                   ## hier zit het zonnescherm vast
const GAT := Rect2i(-32, -114, 64, 60)       ## de opening achter de toonbank
const TOONBANK := -54                  ## de bovenkant van de toonbank
const MOENIER := Vector2i(176, 129)     ## hier zit Moenier: midden op het plankje aan de linkerpaal van de dadelkraam. Zijn staart hangt er links langs omlaag
const DANA := Vector2i(115, 98)         ## hier springt Dana uit het water: onder haar boog, op de waterlijn
const VUUR := Vector2i(27, 276)
const KRATTEN := Vector2i(135, 282)
const HAAN := Vector2i(126, 192)       ## zijn poten, boven op het bovenste krat: links van het midden, dan hangt zijn staart niet voor die van Moenier
const HAANBORD := Vector2i(135, 228)   ## midden onder: het zit voor op dat krat
const MAND := Vector2i(183, 308)       ## helemaal vooraan: zo kan er niemand voor zijn halve bordje staan
const ZAK := Vector2i(251, 290)
const LIG := [Vector2i(92, 160), Vector2i(139, 158)]
