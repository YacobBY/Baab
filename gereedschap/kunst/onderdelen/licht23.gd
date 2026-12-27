# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht23.png + .json: de plaatjes van licht van de kamer van de wachter (verhaal 7, hoofdstukje 3), 90 x 90, net zo gemaakt als die in licht.gd en licht8.gd. Je vraagt ze
## gewoon als Platen.plaat("licht", "bril").
##   bril       twee ronde glazen met een glimp erin (naddhaara)      opdeplank   een pijltje dat met een boog op een plank landt ('alaa: op)      snoepje   in een papiertje met een draai (halwaa)
## Het tekenen zelf doet licht.gd: een functie met die naam geeft lijnen, <naam>_vol wat helemaal van licht is.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"bril": [[14, 16, 4], [76, 18, 3], [45, 80, 4]],
	"opdeplank": [[80, 14, 4], [10, 40, 3], [82, 42, 2]],
	"snoepje": [[14, 16, 4], [76, 74, 4], [70, 14, 2]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["bril", "opdeplank", "snoepje"]
const STIPPEN := {}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))

static func bril() -> Array:
	return [Licht._boog(25, 48, 17, 17, 0, 360), Licht._boog(65, 48, 17, 17, 0, 360), _k([[41, 44], [45, 40], [49, 44]]), _k([[8, 45], [4, 38], [5, 28]]), _k([[82, 45], [86, 38], [85, 28]])]
static func bril_vol() -> Array: return [_v([[17, 48], [27, 36], [31, 37], [18, 53]]), _v([[57, 48], [67, 36], [71, 37], [58, 53]])]

## De plank hangt aan de muur, op twee steunen. Het pijltje komt van links aanvliegen en landt erop.
static func opdeplank() -> Array:
	return [_v([[10, 64], [80, 64], [80, 71], [10, 71], [10, 64]]), _v([[22, 71], [22, 80], [30, 71]]), _v([[68, 71], [68, 80], [60, 71]]),
		_k([[12, 24], [22, 12], [36, 10], [45, 20], [46, 34], [46, 56]]), _v([[34, 45], [46, 59], [58, 45]])]
static func opdeplank_vol() -> Array: return [_v([[13, 66], [77, 66], [77, 69], [13, 69]]), _v([[37, 45], [46, 56], [55, 45], [46, 50]])]

static func snoepje() -> Array:
	return [Licht._boog(45, 45, 17, 15, 0, 360), _v([[29, 40], [10, 28], [13, 41], [6, 50], [16, 55], [14, 66], [31, 52]]), _v([[61, 40], [80, 28], [77, 41], [84, 50], [74, 55], [76, 66], [59, 52]]),
		_k([[36, 33], [34, 45], [40, 59]]), _k([[48, 30], [46, 45], [52, 60]])]
static func snoepje_vol() -> Array: return [_k([[37, 34], [47, 31], [45, 45], [50, 59], [41, 58], [36, 45], [37, 34]]), _k([[56, 36], [60, 44], [57, 53], [55, 44], [56, 36]])]

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht23.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht23.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht23.json", {"platen": at[1]})
