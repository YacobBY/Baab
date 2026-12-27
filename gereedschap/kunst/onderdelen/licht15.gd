# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht15.png + .json: de plaatjes van licht van de zeepoort (verhaal 6, hoofdstukje 1), 90 x 90, net zo gemaakt als die in licht.gd en licht6.gd. Je vraagt ze gewoon als
## Platen.plaat("licht", "golf").
##   golf         een grote golf die omkrult (bahr: zee). Niet golfje: dat is een rivier
##   palmboom     een palmboom met dadels (nachl)
##   bij          een bij van opzij (nahl)
## Het tekenen zelf doet licht.gd: een functie met die naam geeft lijnen, <naam>_vol wat helemaal van licht is.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"golf": [[12, 14, 4], [74, 12, 3], [84, 40, 3], [34, 10, 2]],
	"palmboom": [[10, 14, 3], [82, 60, 4], [10, 64, 3], [80, 84, 2]],
	"bij": [[10, 14, 4], [82, 20, 3], [12, 80, 3], [76, 82, 4]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["golf", "palmboom", "bij"]
const STIPPEN := {"bij": [[70.0, 47.0, 2.4]]}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))

static func golf() -> Array:
	return [_k([[6, 72], [16, 62], [24, 44], [38, 28], [56, 24], [70, 32], [75, 45], [68, 54], [58, 51], [57, 43]]), _k([[24, 72], [32, 56], [44, 46], [48, 58], [60, 68], [84, 70]]),
		_k([[6, 82], [16, 78], [26, 82], [36, 78], [46, 82], [56, 78], [66, 82], [76, 78], [84, 82]])]
static func golf_vol() -> Array: return [_k([[24, 72], [32, 56], [44, 46], [48, 58], [60, 68], [84, 70], [84, 74], [24, 74]])]

static func palmboom() -> Array:
	var top := Vector2(48, 32)
	var uit: Array = [_k([[42, 82], [40, 64], [43, 46], [47, 33]]), _k([[52, 82], [49, 64], [50, 46], [52, 34]]), _v([[34, 83], [62, 83]])]
	for q: Array in [[[-14, -12], [-32, -8], [-41, 8]], [[-14, -3], [-26, 6], [-30, 22]], [[-7, -16], [-18, -24], [-30, -21]], [[14, -12], [30, -8], [38, 8]], [[14, -3], [24, 6], [27, 22]], [[7, -16], [17, -24], [28, -22]]]:
		uit.append(_k([[top.x, top.y]] + q.map(func(u: Array) -> Array: return [top.x + u[0], top.y + u[1]])))
	for y in [46, 57, 68]: uit.append(_v([[42.5, y], [49.5, y - 1.5]]))
	return uit
static func palmboom_vol() -> Array: return [Licht._boog(40, 42, 4.0, 4.6, 0, 360), Licht._boog(58, 43, 4.0, 4.6, 0, 360)]

static func bij() -> Array:
	return [_k([[24, 58], [22, 48], [32, 38], [48, 37], [60, 42], [62, 52], [56, 62], [42, 66], [30, 64], [24, 58]]), Licht._boog(68, 48, 10.0, 9.4, 0, 360), _v([[23, 56], [13, 60]]),
		_k([[42, 38], [28, 26], [26, 14], [36, 12], [46, 24], [47, 37]]), _k([[50, 37], [54, 22], [66, 14], [72, 22], [64, 32], [54, 38]]), _k([[72, 39], [76, 30], [82, 28]]), _k([[66, 39], [67, 30], [72, 25]]), _k([[68, 54], [71, 56], [74, 53]])]
static func bij_vol() -> Array: return [_k([[33, 38], [40, 37], [38, 51], [40, 66], [33, 65], [30, 52], [33, 38]]), _k([[49, 37], [56, 40], [55, 52], [53, 63], [47, 65], [47, 51], [49, 37]])]

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht15.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht15.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht15.json", {"platen": at[1]})
