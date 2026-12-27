# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles in de kamer van de wachter staat, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding staat.
## Verschuif je hier iets, kijk dan ook spel/plekken/wachterskamer/wachterskamer.json na (test_wachterskamer.gd vergelijkt ze).
##
## Van boven naar beneden. Op een staande tablet zie je rij 84 tot 316, op een telefoon rij 0 tot 324:
##   0 tot 84      de ronde kap van de toren
##   96 tot 206    het raam met het rolgordijn, de brillendoos aan zijn haakje, de plank met de snoepdoos, en de reuzenschaduw
##   186 tot 258   het bed, een halve schelp
##   229 tot 308   de trommel op zijn krukje, en rechts het bobbelige kussen; ertussen Stip, jij en de wachter

const NUL := Vector2i(135, 262)        ## de pixel van voxel (0, 0, 0)
const HART := 135
const GROND := 242                     ## in het midden houdt de wand hier op; naar opzij loopt de lijn omlaag, want de kamer is rond
const LAMBRI := 206                    ## vanaf hier planken tegen de wand
const DEUR := Rect2i(-2, 128, 34, 122)

const PLANK := Rect2i(38, 150, 70, 5)
const PLANKBORD := Rect2i(43, 161, 58, 34)
const PLANKHOUT := Rect2i(49, 166, 46, 24)
const SNOEP := Rect2i(38, 112, 56, 38)         ## de snoepdoos op de plank
const SNOEPHOUT := Rect2i(41, 121, 50, 24)
const PLEKJE := Vector2(66, 151)
const LICHTJES := Vector2i(102, 150)           ## daar slapen de lichtjes van Jaa, naast de doos

const HAAK := Vector2i(145, 103)
const DOOS := Rect2i(111, 120, 68, 36)         ## de brillendoos
const DOOSHOUT := Rect2i(114, 125, 62, 26)

const RAAM := Rect2i(186, 98, 78, 98)          ## de opening
const BANK := 196                              ## de bovenkant van de vensterbank ...
const BANKVOOR := 201                          ## ... en vanaf hier zie je zijn voorkant, tot
const BANKVOET := 208
const GORDIJN := Rect2i(183, 98, 84, 47)       ## half omlaag; helemaal omlaag komt hij tot BANK
const GORDIJNHOUT := Rect2i(203, 112, 44, 22)
const SLAK := Vector2i(252, 200)
const ZAFIR := Vector2(225, 197)               ## daar zit hij op
const ZAFIRHOUT := Rect2i(173, 172, 42, 22)     ## het bordje naast hem
const ZAFIRBORD := Rect2i(170, 169, 48, 31)
const MAND := Vector2i(231, 206)               ## midden onder de mand, buiten

const BED := Vector2i(128, 258)
const SCHADUW := Vector2i(100, 138)
const KRUK := Vector2i(40, 308)
const ZITTING := 278                           ## daar staat de trommel op
const KRUKBORD := Rect2i(12, 280, 56, 28)
const KRUKHOUT := Rect2i(17, 282, 46, 24)
const TROMMEL := Vector2i(41, 280)
const BLAD := Vector2i(88, 292)                ## het dienblad met het theeglas
const KUSSEN := Vector2i(230, 307)
const ZITJE := 285                             ## daar zit Baba op het kussen
