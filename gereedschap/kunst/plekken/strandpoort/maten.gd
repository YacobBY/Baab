# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles bij de strandpoort staat, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding de grond raakt.
## Verschuif je hier iets, kijk dan ook spel/plekken/strandpoort/strandpoort.json na (test_strandpoort.gd vergelijkt ze).
##
## Van achter naar voren. Op een staande tablet zie je rij 84 tot 316, op een telefoon rij 0 tot 324:
##   0 tot 106     de lucht, met links de toren
##   106 tot 140   een streep zee boven de muur, en drie parasols die daar op het strand staan
##   100 tot 136   het bord, boven op de poort
##   138 tot 250   de muur, met in het midden de poort; Moenier zit op haar rand
##   198 tot 300   Baba met zijn tafeltje, rechts; Nabil in zijn streepje schaduw, links
##   300 tot 318   hier staan jij en Stip

const EINDER := 106                    ## de rij waar de zee ophoudt
const MUUR := 142                      ## de bovenkant van de muur
const GROND := 250                     ## op deze rij staat de muur
const NUL := Vector2i(135, 262)        ## de pixel van voxel (0, 0, 0)
const TOREN := Vector2i(27, 137)
const HART := 119                      ## het midden van de poort
const HALF := 37                       ## haar opening is twee keer zo breed
const BOOG := 187                      ## hier begint de ronding: het midden van de halve zon
const BLOK := Rect2i(58, 138, 122, 112)      ## de stenen om de poort heen, met de rand erbovenop
const BORD := Rect2i(83, 100, 72, 36)
const HOUT := Rect2i(88, 105, 62, 26)        ## het lege hout daarin
const PARASOLS := [Vector2i(63, 137), Vector2i(211, 137), Vector2i(247, 137)]      ## op het strand, achter de muur
const MOENIER := Vector2i(175, 138)    ## hier zit hij: op de rand van de poort, naast het bord. Zijn staart hangt links van hem omlaag
const NABIL := Vector2i(37, 268)
const SCHADUW := Vector2i(30, 274)     ## het streepje schaduw waar hij in staat, met alles wat erin valt
const BABA := Vector2i(231, 266)
const PARASOL := Vector2i(236, 262)    ## de voet van de paal; het doek zit van rij 158 tot 188
const TAFEL := Rect2i(147, 274, 121, 27)
const PAN := Vector2i(164, 274)        ## het vuurtje op het tafeltje; de steelpan staat erop
const POT := Vector2i(246, 274)
const GLAS := Vector2i(210, 274)       ## het glas naast de theepot, onder haar tuit
const EMMER := Vector2i(170, 315)
const JOUWGLAS := Vector2i(241, 316)   ## een laag krukje vooraan
