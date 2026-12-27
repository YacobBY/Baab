# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles op zee ligt, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding het water of de grond raakt.
## Verschuif je hier iets, kijk dan ook spel/plekken/zee/zee.json na (test_zee.gd vergelijkt ze).
##
## Links de boot, rechts de rots en de toren: de sleep hangt achter de boot, en leest zo van rechts naar links. Op een staande tablet zie je rij 84 tot 316, op een telefoon rij 0 tot 324:
##   0 tot 128     de lucht; de vlag boven in de lage mast en het nest op de omloop hangen op rij 88 en lager
##   136 tot 186   het zeil met twee woorden
##   156 tot 236   rechts de lage rots met gras en het bord, en erachter de toren op zijn eigen rots
##   224 tot 296   jullie in de boot
##   220 tot 308   de walvis, voor de rots

const EINDER := 128
const NUL := Vector2i(135, 262)        ## de pixel van voxel (0, 0, 0)
const BOOT := Vector2i(84, 296)        ## onder aan de kiel
const WATERLIJN := 284
const TOREN := Vector2i(234, 214)
const TROTS := Vector2i(234, 236)      ## de rots onder de toren: hier raakt hij het water
const ROTS := Vector2i(168, 238)       ## de lage rots
const BORD := Rect2i(143, 154, 56, 42)      ## het bord op de paal
const HOUT := Rect2i(148, 159, 46, 32)
const DEURBORD := Rect2i(-21, -60, 42, 28)      ## boven de deur van de toren, vanaf haar voetpunt
const DEURHOUT := Rect2i(-17, -56, 34, 20)
const RAAM := Vector2i(0, -72)         ## het midden van het onderste raam
const OMLOOP := -83                    ## zo hoog is de omloop waar het nest op ligt
const TRAP := Vector2i(234, 214)       ## boven aan de trap
const TREDEN := 9                      ## zoveel treden, van 5 rijen; de bovenste drie zijn altijd droog
const WALVIS := Vector2i(214, 308)
const HAVEN := Vector2i(41, 128)
const VOET := Vector2i(226, 130)       ## de toren in de verte, met zijn kop in een wolk
const KLEINEBOOT := Vector2i(120, 250)
