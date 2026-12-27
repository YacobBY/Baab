# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht24.png + .json: de plaatjes van licht van de deur van de lamp (verhaal 7, hoofdstukje 4), 90 x 90, net zo gemaakt als die in licht.gd en licht14.gd. Je vraagt ze gewoon als Platen.plaat("licht", "lijn").
##   lijn       een kwast die een lange streep trekt (chatt: lijn)          pijlomhoog   een pijl omhoog, boven een trap (ilaa: naar)          goudenpuntje   een enkel puntje (noeqta)
## Het tekenen zelf doet licht.gd: een functie met die naam geeft lijnen, <naam>_vol wat helemaal van licht is.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"lijn": [[14, 20, 4], [80, 74, 3], [40, 80, 2]],
	"pijlomhoog": [[14, 18, 4], [78, 14, 4], [80, 50, 2]],
	"goudenpuntje": [[20, 22, 3], [72, 24, 2], [66, 72, 2]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["lijn", "pijlomhoog", "goudenpuntje"]
const STIPPEN := {}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))

## Een kwast van rechtsboven, en de streep die hij trok: van rechts naar links, zoals je schrijft.
static func lijn() -> Array:
	return [_v([[62, 38], [80, 10], [87, 15], [69, 42]]), _v([[62, 38], [69, 42], [66, 48], [58, 43], [62, 38]]), _k([[58, 43], [51, 50], [47, 60], [57, 57], [66, 48]])]
static func lijn_vol() -> Array: return [_k([[47, 58], [36, 62], [24, 56], [12, 60], [4, 56], [4, 63], [12, 67], [24, 63], [36, 69], [50, 63], [47, 58]]), _k([[56, 49], [52, 54], [51, 57], [57, 54], [61, 50], [56, 49]])]

static func pijlomhoog() -> Array:
	return [_v([[45, 5], [66, 28], [53, 28], [53, 52], [37, 52], [37, 28], [24, 28], [45, 5]]), _v([[8, 84], [8, 78], [28, 78], [28, 71], [48, 71], [48, 64], [66, 64], [66, 57], [84, 57], [84, 84], [8, 84]])]
static func pijlomhoog_vol() -> Array: return [_v([[45, 12], [57, 25], [49, 25], [49, 48], [41, 48], [41, 25], [33, 25]])]

## Meer is het niet: een puntje, zoals de stip aan haar staart. Geen stralen, anders is het de zon.
static func goudenpuntje() -> Array: return [Licht._boog(45, 45, 15, 15, 0, 360)]
static func goudenpuntje_vol() -> Array: return [Licht._boog(45, 45, 12, 12, 0, 360)]

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht24.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht24.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht24.json", {"platen": at[1]})
