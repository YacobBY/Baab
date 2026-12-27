# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht19.png + .json: de plaatjes van licht van de nacht (verhaal 6, hoofdstukje 5), 90 x 90, net zo gemaakt als die in licht.gd en licht15.gd. Je vraagt ze gewoon als
## Platen.plaat("licht", "druppel").
##   druppel      een grote druppel (maa': water)
##   bootjekade   een zeilbootje dat aan de kade ligt, met een touw om een paal (djaa'a: hij kwam)
##   opendeur     een open deur, met een poot die zwaait (marhaban)
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"druppel": [[14, 20, 4], [76, 18, 3], [80, 70, 3], [12, 74, 2]],
	"bootjekade": [[10, 14, 4], [80, 12, 3], [66, 20, 2]],
	"opendeur": [[8, 20, 3], [82, 14, 4], [84, 72, 3], [8, 70, 2]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["druppel", "bootjekade", "opendeur"]
const STIPPEN := {}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))

static func druppel() -> Array: return [_k([[45, 8], [36, 26], [24, 44], [21, 60], [29, 75], [45, 81], [61, 75], [69, 60], [66, 44], [54, 26], [45, 8]])]
static func druppel_vol() -> Array: return [_k([[31, 55], [32, 66], [41, 73], [38, 64], [37, 54], [40, 44], [34, 47], [31, 55]])]

static func bootjekade() -> Array:
	return [_v([[12, 58], [56, 58]]) + _k([[56, 58], [52, 69], [44, 73], [24, 73], [16, 69], [12, 58]]), _v([[34, 58], [34, 14]]), _k([[34, 14], [50, 28], [53, 50]]) + _v([[53, 50], [34, 50]]), _k([[34, 20], [22, 34], [17, 50]]) + _v([[17, 50], [34, 50]]),
		_v([[66, 82], [66, 60], [88, 60]]), _v([[66, 70], [88, 70]]), _v([[74, 60], [74, 46], [81, 46], [81, 60]]), _k([[56, 59], [63, 62], [70, 56], [76, 51]]), _k([[6, 82], [14, 78], [22, 82], [30, 78], [38, 82], [46, 78], [54, 82], [60, 79]])]
static func bootjekade_vol() -> Array: return [_k([[37, 22], [47, 31], [50, 47]]) + _v([[37, 47]])]

static func opendeur() -> Array:
	return [_v([[20, 82], [20, 34]]) + _k([[20, 34], [24, 18], [40, 9], [56, 18], [60, 34]]) + _v([[60, 34], [60, 82]]), _v([[14, 82], [70, 82]]), _v([[20, 34], [6, 40], [6, 86], [20, 82]]), _v([[10, 62], [10, 66]]),
		# de poot, van achter de deurpost
		_k([[60, 66], [52, 62], [47, 52], [44, 44]]), _k([[60, 52], [56, 48], [55, 42]]), _k([[44, 44], [38, 42], [36, 36], [39, 32]]), _k([[39, 32], [39, 26], [44, 25], [46, 30]]), _k([[46, 30], [47, 24], [52, 24], [53, 30]]), _k([[53, 30], [57, 28], [59, 33], [55, 42]]),
		_k([[68, 30], [72, 36], [71, 43]]), _k([[74, 24], [80, 34], [78, 46]])]
static func opendeur_vol() -> Array: return [Licht._boog(47, 38, 4.6, 3.8, 0, 360)]

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht19.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht19.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht19.json", {"platen": at[1]})
