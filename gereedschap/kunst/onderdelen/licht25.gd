# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht25.png + .json: de plaatjes van licht van de laatste nacht (verhaal 7, hoofdstukje 5), 90 x 90, net zo gemaakt als die in licht.gd en licht6.gd.
## Je vraagt ze gewoon als Platen.plaat("licht", "havenmaan").
##   havenmaan    een maan boven een haven, met een bootje dat slaapt: welterusten ('alaa chajr)
##   handgrond    een hand die plat op de grond ligt (ard)
## Het tekenen zelf doet licht.gd: een functie met die naam geeft lijnen, <naam>_vol wat helemaal van licht is.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"havenmaan": [[14, 14, 4], [30, 30, 2], [82, 44, 3], [8, 40, 2], [84, 10, 2]],
	"handgrond": [[12, 12, 4], [80, 14, 3], [84, 38, 2], [6, 36, 2]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["havenmaan", "handgrond"]
const STIPPEN := {}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))

static func havenmaan() -> Array:
	return [_v([[4, 68], [26, 68]]), _v([[64, 68], [86, 68]]), _v([[6, 68], [6, 56], [16, 56], [16, 68]]), _v([[4, 56], [11, 48], [18, 56]]), _v([[16, 60], [24, 60], [24, 68]]),
		_k([[28, 64], [32, 72], [40, 75], [50, 75], [58, 72], [62, 64]]) + _v([[62, 64], [28, 64]]), _v([[45, 64], [45, 40]]), _v([[47, 42], [57, 59], [47, 59], [47, 42]]),
		_k([[20, 83], [27, 80], [34, 83], [41, 80], [48, 83], [55, 80], [62, 83], [69, 80]]), _v([[72, 68], [72, 74]]), _v([[80, 68], [80, 74]])]
static func havenmaan_vol() -> Array:
	return [_k([[58, 6], [68, 10], [74, 20], [72, 32], [62, 39], [50, 38], [44, 32]]) + _k([[44, 32], [54, 32], [62, 25], [63, 14], [58, 6]])]

## Een hand die van boven komt en met gespreide vingers op de grond klopt. Eronder de grond, met sprietjes en een steen.
static func handgrond() -> Array:
	return [_v([[4, 70], [86, 70]]), _k([[12, 79], [18, 77], [26, 79]]), _k([[40, 81], [48, 79], [56, 81]]), _k([[66, 78], [73, 76], [80, 78]]),
		_v([[78, 70], [75, 61]]), _v([[80, 70], [81, 57]]), _v([[82, 70], [87, 62]]), _k([[4, 70], [6, 64], [11, 62], [15, 65], [17, 70]])]
static func handgrond_vol() -> Array:
	return [_v([[37, 4], [53, 4], [54, 22], [60, 28], [70, 32], [74, 37], [71, 41], [62, 40], [60, 44], [60, 62], [57, 66], [53, 63], [52, 48], [50, 48], [50, 65], [46, 69], [42, 65], [42, 48], [40, 48], [39, 64], [35, 67], [32, 63], [32, 47], [30, 46], [28, 58], [24, 60], [21, 57], [24, 36], [28, 28], [35, 21]])]

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht25.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht25.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht25.json", {"platen": at[1]})
