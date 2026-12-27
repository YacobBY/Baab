# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht22.png + .json: de plaatjes van licht van het trapgat (verhaal 7, hoofdstukje 2), 90 x 90, net zo gemaakt als die in licht.gd en licht14.gd. Je vraagt ze gewoon als Platen.plaat("licht", "regenwolk").
##   regenwolk  een wolk met druppels eronder (matar: regen)              kat     een kat die zit, met haar staart om haar poten (qitt)
## Het tekenen zelf doet licht.gd: een functie met die naam geeft lijnen, <naam>_vol wat helemaal van licht is.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"regenwolk": [[10, 14, 3], [82, 16, 4], [84, 66, 2]],
	"kat": [[12, 20, 4], [80, 30, 4], [10, 62, 2]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["regenwolk", "kat"]
const STIPPEN := {
	"kat": [[39, 27, 1.9], [51, 27, 1.9]],
}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))

## Een dikke wolk, en vijf druppels die schuin vallen.
static func regenwolk() -> Array:
	return [_k([[18, 48], [9, 42], [10, 31], [21, 27], [24, 15], [38, 10], [50, 17], [62, 14], [72, 22], [72, 30], [82, 35], [82, 45], [72, 49], [18, 48]]), _druppel(22, 60), _druppel(45, 58), _druppel(68, 60), _druppel(33, 74), _druppel(57, 74)]
static func _druppel(x: float, y: float) -> Array: return _k([[x + 2, y - 5], [x + 5, y + 3], [x, y + 8], [x - 5, y + 3], [x + 2, y - 5]])
static func regenwolk_vol() -> Array: return [_k([[24, 40], [20, 36], [28, 32], [34, 22], [42, 22], [50, 28], [62, 26], [66, 36], [72, 42], [24, 40]]), Licht._boog(22, 63, 2, 2.6, 0, 360), Licht._boog(45, 61, 2, 2.6, 0, 360), Licht._boog(68, 63, 2, 2.6, 0, 360), Licht._boog(33, 77, 2, 2.6, 0, 360), Licht._boog(57, 77, 2, 2.6, 0, 360)]

## Een kat van voren, die zit.
static func kat() -> Array:
	return [_v([[29, 21], [28, 5], [38, 12]]), _v([[61, 21], [62, 5], [52, 12]]), _k([[38, 12], [45, 11], [52, 12]]), _k([[29, 21], [26, 31], [33, 41], [45, 44], [57, 41], [64, 31], [61, 21]]),
		_v([[45, 32], [42, 30], [48, 30], [45, 32]]), _k([[45, 32], [42, 36], [38, 35]]), _k([[45, 32], [48, 36], [52, 35]]), _v([[30, 32], [16, 29]]), _v([[30, 35], [17, 37]]), _v([[60, 32], [74, 29]]), _v([[60, 35], [73, 37]]),
		_k([[34, 42], [27, 54], [24, 70], [27, 82], [45, 84], [63, 82], [66, 70], [63, 54], [56, 42]]), _v([[39, 64], [39, 83]]), _v([[51, 64], [51, 83]]), _k([[65, 80], [77, 78], [81, 67], [75, 58], [71, 63]])]
static func kat_vol() -> Array: return [_v([[31, 18], [31, 10], [36, 14]]), _v([[59, 18], [59, 10], [54, 14]]), _k([[45, 48], [52, 54], [45, 61], [38, 54], [45, 48]])]

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht22.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht22.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht22.json", {"platen": at[1]})
