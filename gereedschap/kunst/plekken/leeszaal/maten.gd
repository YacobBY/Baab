# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in de leeszaal, in kunstpixels van het beeld (270 x 360). Elk bestand hiernaast leest dit blad: verschuif iets hier, bak opnieuw, en kijk dan ook
## spel/plekken/leeszaal/leeszaal.json na (test_leeszaal.gd vergelijkt de twee). Een vak is [links, boven, rechts, onder]; van een bord is het alleen het lege hout, waar de letters komen.
## Wat het kind leest of aantikt hangt onder rij 96: daarboven is het op een kleine tablet niet te zien.

const VLOER := 214                          ## hier raakt de achterwand de vloer
const BOVEN := 120                          ## zoveel rijen loopt de zaal naar boven door (kern/plekbouw.gd)

# --- de wand: kasten vol boeken van muur tot muur, met er een raam en een deur in
const PLANKEN := [-108, -78, -48, -18, 12, 42, 72, 102, 132, 162, 192]      ## hier begint een plank; de boeken staan erop
const PLANK := 3                            ## zo dik is hij
const STIJLEN := [0, 42, 84, 126, 194, 217]      ## en hier een staander van de kast (vier breed)
const NIS := [130, 92, 198, 214]            ## de nis van het raam: daar zijn geen boeken
const DEURNIS := [217, 92, 270, 214]

# --- het raam
const GLAS := [142, 148, 186, 196]
const ROEDE := 141                          ## de stang van het gordijn
const GORDIJN := [133, 142, 195, 206]
const NACHTBORD := [147, 102, 181, 134]

# --- de deur
const DEUR := [223, 108, 268, 214]

# --- de balie
const BALIE := [0, 212, 116, 273]           ## het blad begint op rij 212
const BLAD := 224                           ## de voorrand van het blad
const BALIEBORD := [16, 231, 90, 267]
const TROMMEL := Vector2i(100, 221)          ## het voetpunt van de koektrommel
const TROMMELBORD := [91, 180, 109, 206]
const ZAK := Vector2i(12, 223)

# --- het boek
const BOEK := Vector2i(165, 263)            ## midden onder: zo ligt het op de tafel
const BOEKBORD := [137, 211, 193, 238]
const TAFEL := Vector2i(165, 280)

# --- de boekensteun die een letter is, en de boeken die hij rechtop houdt. (Hij heet nog laars: dat was hij eerst, en zo staat hij in bewaarde spellen)
const LAARS := Vector2i(98, 162)
const BOEKEN := Vector2i(114, 162)
## De andere boekensteunen: midden onder. Alleen waar niemand ervoor staat. Hoger dan rij 24 kan niet: daar houdt het beeld op.
const LAARZEN := [[20, 102], [62, 102], [106, 102], [106, 132], [206, 162], [62, 72], [178, 72], [242, 72], [24, 42], [104, 42], [150, 42], [252, 42]]
## En die in het stuk erboven, dat je alleen op een lange telefoon ziet: die horen bij de wand, en wippen niet mee.
const LAARZEN_BOVEN := [[20, -18], [104, -18], [234, -18], [66, -48], [160, -48], [24, -78], [206, -78], [110, -108]]

const MOENIER := Vector2i(207, 132)        ## in hoofdstukje 14 zit Moenier hier, op de rand van de plank bij de ladder. Verder naar links zit de leeuw ervoor
const LADDER := Vector2i(207, 227)
const LADDERTOP := 30
const LAMPEN := [Vector2i(44, 100), Vector2i(86, 104), Vector2i(128, 108), Vector2i(245, 97)]      ## het midden van elke bol, in de volgorde waarin ze aangaan
const KLEED := [28, 270, 250, 340]          ## het vloerkleed: links en rechts vooraan, boven, onder

# --- wat er pas later staat
const KAR := Vector2i(228, 310)            ## het karretje met de toeter, bij de deur
const VOGEL := Vector2i(154, 199)          ## de meeuw op de vensterbank
const KLEIN := {"krab": Vector2i(178, 302), "kikker": Vector2i(34, 302)}      ## wie er door het luikje kwam, op het kleed. De meeuw gaat weer op de vensterbank zitten

static func rechthoek(q: Array) -> Rect2i: return Rect2i(q[0], q[1], q[2] - q[0], q[3] - q[1])
static func midden(q: Array) -> Vector2: return Vector2(q[0] + q[2], q[1] + q[3]) * 0.5
