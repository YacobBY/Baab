# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles op de steiger staat, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding de grond raakt.
## Verschuif je hier iets, kijk dan ook spel/plekken/steiger/steiger.json na (test_steiger.gd vergelijkt ze).
##
## Van achter naar voren. Op een staande tablet zie je rij 84 tot 316, op een telefoon rij 0 tot 324:
##   0 tot 126     de lucht, met nevel boven de zee; rechts van het midden de toren op zijn rots
##   74 tot 262    de boot met haar zeil: op een blok, of iets lager in het water. De boeg is links
##   92 tot 158    hier staat Qamar op de paal; eronder het bordje. Links, want de mast staat in het midden
##   92 tot 250    rechts de open deur van de zeepoort, met de haak; ervoor een ton
##   208 tot 266   links, onder het bordje van de paal: hier komt Qamar terecht
##   229 tot 300   Nabil achter zijn tafeltje, rechts. In hoofdstukje 28 staat hij daar zonder tafeltje
##   246 tot 308   de grote kist (28), voor de boot
##   262 tot 316   de rij vooraan: de mand, de honingpot met zijn kaartje, Stip en jij, de schelpen

const EINDER := 126                    ## de rij waar de zee ophoudt
const RAND := 250                      ## hier begint de steiger
const NUL := Vector2i(135, 262)        ## de pixel van voxel (0, 0, 0)
const TOREN := Vector2i(193, 131)
const DEUR := Rect2i(214, 92, 56, 158)
const HAAK := Vector2i(241, 116)       ## het midden van de haak op de deur
const TON := Vector2i(233, 252)        ## de toeter staat erop
const TONHOOG := 46
const PAAL := Vector2i(31, 258)
const PLANKJE := 158                   ## de bovenkant: hier staat Qamar
const PAALBORD := Rect2i(7, 163, 48, 30)
const NESTKAART := Rect2i(29, 204, 28, 20)
const BLOK := Vector2i(130, 262)
const KIEL := Vector2i(130, 252)       ## midden onder de kiel van de boot: op het blok ...
const DRIJFT := Vector2i(126, 256)     ## ... en in het water, vier naar links en vier lager
const BOOTVOET := Vector2i(130, 256)   ## zo diep staat hij, op het blok en in het water
const TAFEL := Rect2i(198, 264, 71, 36)
const LIJST := Vector2i(226, 267)
const POT := Vector2i(87, 297)         ## het krukje met de honingpot
const POTKAART := Rect2i(64, 268, 46, 27)
const MAND := Vector2i(31, 316)
const MAND28 := Vector2i(239, 317)     ## in hoofdstukje 28 staat de mand bij Nabil
const MANDHOUT := Rect2i(-23, -31, 46, 27)      ## het lege hout, vanaf het voetpunt van de mand
const SCHELPEN := Vector2i(246, 316)
const KISTDOEK := Vector2i(173, 263)   ## in 27: achter het tafeltje, onder een doek
const KIST := Vector2i(158, 308)
const KISTHOUT := Rect2i(128, 271, 60, 32)
const LIJN := Vector2i(158, 299)       ## de lijn van krijt om de kist
const SLEUTELHOUT := Rect2i(215, 153, 52, 30)
const PETHOUT := Rect2i(203, 193, 38, 33)
const TOUW := Vector2i(98, 310)
const DANA := Vector2i(190, 194)       ## verder weg, tussen het zeil en de deur: overal elders staat er iets voor
