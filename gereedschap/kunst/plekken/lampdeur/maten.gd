# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles bij de deur van de lamp staat, in pixels van het beeld (270 x 360). Een punt is een voetpunt: het midden, waar het ding staat. Twee beelden in een plek (hoofdstukje 34 en 35):
##   de laatste trap, in het donker: de treden lopen van rechts naar links omhoog, net als letters, en de gele streep loopt mee
##   de deur: van koper, met het oudste bord van de stad erboven. Links een muur vol krijt, rechts drie haakjes onder elkaar, en boven het bord een rond raam
## Verschuif je hier iets, kijk dan ook spel/plekken/lampdeur/lampdeur.json na (test_lampdeur_plek.gd vergelijkt ze). Op een staande tablet zie je rij 76 tot 308, op een telefoon rij 0 tot 324.

const NUL := Vector2i(135, 262)              ## de pixel van voxel (0, 0, 0)
# --- de deur
const DEUR := Rect2i(98, 152, 78, 96)
const BORD := Rect2i(98, 112, 78, 39)
const HOUT := Rect2i(103, 117, 68, 29)
const RAAM := Vector2i(137, 95)              ## het midden van het ronde raam ...
const RAAMR := 14.0                          ## ... en hoe groot het glas is
const KRIJT := Rect2i(3, 90, 88, 156)        ## het gladde stuk muur waar de wachter op schrijft
const HOEK := Vector2i(161, 204)             ## de hoek van het richeltje aan de deurpost: hier hangt Sabir overheen, tegen het koper
const RICHEL := 190
const HAKEN := [Rect2i(200, 92, 66, 38), Rect2i(200, 143, 66, 38), Rect2i(200, 194, 66, 38)]      ## waar de bordjes hangen, onder hun haak
# --- de laatste trap
const TREDEN := 9
const TREE := Vector2i(24, 17)               ## zo breed en zo hoog is een tree
const VOETTREE := Vector2i(214, 262)         ## rechts onder aan de onderste tree
const LIJNBORD := Rect2i(178, 100, 80, 38)
const LIJNHOUT := Rect2i(183, 105, 70, 28)
const PIJL := Vector2i(243, 266)             ## het paaltje met de pijl
const PIJLHOUT := Rect2i(222, 200, 42, 34)

## Waar de gele streep loopt: naast je hand begint hij, en hij gaat met de treden mee omhoog, tot je hem niet meer ziet.
static func lijn(t: float) -> Vector2: return Vector2(226, 196).lerp(Vector2(-6, 34), t) + Vector2(0, 2.6 * sin(t * 21.0))
