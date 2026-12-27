# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles in het hutje van de beer staat, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding de grond raakt.
## Verschuif je hier iets, kijk dan ook spel/plekken/beerhut/beerhut.json na (test_beerhut.gd vergelijkt ze).
##
## Van achter naar voren. Op een staande tablet zie je rij 84 tot 316, op een telefoon rij 0 tot 324:
##   0 tot 82      het dak van riet, van binnen
##   86 tot 128    het raampje, en de knoflook ernaast
##   114 tot 160   het bord, op de hoge achterkant van het bed: boven de beer, ook als hij ligt
##   176 tot 252   het bed, van de ene kant tot bijna de andere, met rechts de deur
##   196 tot 292   de beer, op de vloer, met zijn rug tegen het bed
##   216 tot 304   het tafeltje met het ijsje, links vooraan
##   254 tot 316   hier staan jij en Stip

const GROND := 246                     ## op deze rij houdt de wand op
const NUL := Vector2i(135, 262)        ## de pixel van voxel (0, 0, 0)
const BED := Rect2i(0, 128, 212, 124)  ## met zijn palen en poten
const BEDVOET := Vector2i(106, 252)
const BORD := Rect2i(57, 114, 86, 46)
const HOUT := Rect2i(63, 119, 74, 36)  ## het lege hout daarin
const DEKEN := 206                     ## zo hoog ligt de deken
const UILEN := [Vector2i(28, 210), Vector2i(62, 210), Vector2i(186, 210)]      ## naast de beer, niet achter hem
const RAAM := Rect2i(155, 90, 46, 34)  ## de opening
const RAAMVOET := Vector2i(178, 128)
const KNOFLOOK := Vector2i(229, 87)    ## de spijker
const DEUR := Rect2i(222, 142, 42, 104)
const BOEI := Vector2i(33, 106)        ## het midden van de reddingsboei
const BEER := Vector2i(118, 292)
const BEER_BED := Vector2i(166, 212)
const BEER_OVEREIND := Vector2i(172, 214)
const NEUS := Vector2(120, 224)        ## daar valt de streep zon
const TAFEL := Rect2i(2, 272, 80, 32)
const IJS := Vector2i(35, 272)         ## het bakje op het tafeltje
const SLOFFEN := Vector2i(214, 263)
## Thaa is een bakje met drie bollen ijs, of drie bollen knoflook: dat kiest de eigenaar nog. Zet hier "knoflook", bak opnieuw, en het is overal anders.
const BOLLEN := "ijs"
