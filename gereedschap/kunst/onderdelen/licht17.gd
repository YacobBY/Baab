# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht17.png + .json: de plaatjes van licht van de zee in de wolken (verhaal 6, hoofdstukje 4), 90 x 90, net zo gemaakt als die in licht.gd en licht6.gd.
## Je vraagt ze gewoon als Platen.plaat("licht", "wolk").
##   wolk         twee wolken voor elkaar (ghajm)
##   schaap       een schaap van opzij, met zijn vacht helemaal van licht (ghanam)
##   meeuwlucht   een meeuw die nergens op zit, met wolkjes en een zon (samaa')
##   nest         een nest met twee eieren ('oessj)
## Het tekenen zelf doet licht.gd: een functie met die naam geeft lijnen, <naam>_vol wat helemaal van licht is.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"wolk": [[12, 18, 4], [80, 16, 3], [84, 78, 2], [8, 74, 3]],
	"schaap": [[10, 12, 3], [82, 78, 3], [6, 60, 2], [60, 6, 2]],
	"meeuwlucht": [[8, 40, 3], [84, 44, 3], [45, 84, 2]],
	"nest": [[12, 20, 4], [82, 22, 3], [50, 9, 3], [84, 80, 2], [6, 78, 2]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["wolk", "schaap", "nest"]
const STIPPEN := {"schaap": [[18.0, 41.0, 1.8]], "meeuwlucht": [[63.5, 40.5, 1.5]]}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))

## De omtrek van bollen tegen elkaar: van elke bol alleen het stuk dat niet in een andere ligt, achter elkaar. bollen = [[x, y, straal], ...], met de klok mee; tussen twee bollen zit een knik.
static func _bobbels(bollen: Array) -> Array:
	var uit: Array = []
	var m := Vector2.ZERO
	for q: Array in bollen: m += Vector2(q[0], q[1]) / bollen.size()
	for i in bollen.size():
		var c := Vector2(bollen[i][0], bollen[i][1])
		var buiten := (c - m).angle()
		for k in range(-24, 25):
			var p := c + Vector2.from_angle(buiten + k * PI / 24.0) * float(bollen[i][2])
			if bollen.all(func(w: Array) -> bool: return w == bollen[i] or p.distance_to(Vector2(w[0], w[1])) >= float(w[2]) - 0.01): uit.append(p)
	uit.append(uit[0])
	return uit

static func wolk() -> Array:
	return [_k([[30, 32], [24, 30], [20, 24], [24, 17], [32, 16], [37, 9], [48, 8], [55, 15], [64, 14], [70, 21], [68, 29]])]
static func wolk_vol() -> Array:
	return [_bobbels([[22, 60, 13], [35, 46, 15], [55, 45, 16], [70, 58, 13], [57, 65, 11], [40, 66, 11]])]

static func schaap() -> Array:
	return [_k([[30, 34], [21, 31], [13, 35], [9, 45], [12, 52], [20, 53], [28, 50]]), _k([[27, 35], [32, 40], [37, 40]]),
		_v([[36, 66], [36, 82], [42, 82], [42, 68]]), _v([[62, 68], [62, 82], [68, 82], [68, 66]])]
static func schaap_vol() -> Array:
	return [_bobbels([[51, 48, 19], [36, 38, 11], [50, 32, 12], [65, 36, 12], [74, 49, 11], [67, 60, 11], [51, 63, 11], [37, 57, 11], [31, 47, 9]])]

static func meeuwlucht() -> Array:
	return [_k([[38, 47], [46, 40], [56, 36], [64, 36], [68, 41], [64, 46], [56, 51], [46, 54], [36, 53], [27, 56], [33, 50], [38, 47]]), _v([[68, 40], [78, 43], [67, 45]]),
		_k([[46, 40], [38, 26], [24, 16], [14, 16], [22, 26], [30, 36], [39, 46]]), _k([[55, 36], [56, 22], [64, 10], [72, 7], [70, 18], [66, 28], [63, 35]]),
		_k([[10, 76], [8, 70], [14, 67], [18, 62], [26, 62], [30, 67], [36, 68], [36, 75]]) + _v([[36, 75], [10, 76]]), _k([[56, 80], [54, 74], [60, 71], [64, 66], [72, 66], [76, 71], [82, 72], [82, 79]]) + _v([[82, 79], [56, 80]])]

static func nest() -> Array:
	var uit := [_k([[10, 54], [14, 68], [26, 79], [45, 82], [64, 79], [76, 68], [80, 54]])]
	for i in 6: uit.append(_k([[6 + i * 13, 56 - (i % 2) * 3], [14 + i * 13, 51 + (i % 2)], [23 + i * 13, 55 - (i % 2) * 3]]))      # takjes, om en om, zoals een ooievaar ze legt
	for i in 4: uit.append(_k([[17 + i * 15, 64], [24 + i * 15, 61], [31 + i * 15, 64]]))
	for i in 3: uit.append(_k([[26 + i * 13, 72], [32 + i * 13, 70], [38 + i * 13, 72]]))
	return uit + [_v([[7, 56], [2, 47]]), _v([[83, 55], [88, 46]])]
static func nest_vol() -> Array:
	return [_k([[29, 49], [25, 38], [29, 27], [36, 23], [43, 27], [46, 38], [43, 49], [29, 49]]), _k([[53, 49], [50, 39], [54, 29], [60, 26], [67, 30], [69, 40], [66, 49], [53, 49]])]

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht17.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht17.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht17.json", {"platen": at[1]})
