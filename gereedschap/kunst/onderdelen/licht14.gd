# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht14.png + .json: de plaatjes van licht van de bakkerij en van de nacht op de kade (verhaal 5, hoofdstukje 4 en 5), 90 x 90, net zo gemaakt als die in licht.gd en licht8.gd. Je vraagt ze
## gewoon als Platen.plaat("licht", "olifant").
##   mond       hij likt zijn lippen af (ladhiedh: lekker)                doosin     een doos, met een pijltje dat erin springt (fie: in)
##   olifant    van opzij, met zijn slurf omhoog (fiel)                   gansmuts   de kop van een gans, met een hoge muts (chajra: Chaira)
##   kopje      op een schoteltje, en het dampt (findjaan)                vuurtoren  met een brandende lamp (manaara)                 pakje   met een strik (hadieja: cadeau)
## Het tekenen zelf doet licht.gd: een functie met die naam geeft lijnen, <naam>_vol wat helemaal van licht is.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"mond": [[12, 18, 4], [78, 14, 4], [84, 60, 3], [8, 66, 3]],
	"doosin": [[10, 22, 4], [82, 30, 4], [80, 10, 2]],
	"olifant": [[78, 12, 4], [10, 14, 3], [84, 74, 3]],
	"gansmuts": [[12, 22, 4], [80, 40, 4], [12, 70, 3]],
	"kopje": [[12, 20, 4], [80, 22, 4], [84, 46, 2]],
	"vuurtoren": [[14, 48, 3], [78, 50, 3], [70, 66, 2]],
	"pakje": [[10, 16, 4], [82, 18, 4], [6, 58, 3], [85, 60, 3]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["mond", "doosin", "olifant", "gansmuts", "kopje", "vuurtoren", "pakje"]
const STIPPEN := {
	"olifant": [[31, 35, 1.9]],
	"gansmuts": [[41, 46, 2.0]],
}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))

## Een brede lachende mond, met in de hoek een tong die eroverheen likt.
static func mond() -> Array:
	return [_k([[12, 36], [24, 29], [36, 25], [45, 29], [54, 25], [66, 29], [78, 36]]), _k([[12, 36], [20, 54], [34, 67], [45, 70], [56, 67], [70, 54], [78, 36]]), _k([[20, 39], [34, 37], [45, 39], [56, 37], [70, 39]]),
		_k([[54, 52], [58, 64], [66, 74], [76, 74], [80, 64], [75, 54], [66, 46]]), _k([[64, 54], [70, 61], [74, 67]])]
static func mond_vol() -> Array: return [_k([[24, 41], [34, 40], [45, 42], [55, 41], [50, 52], [42, 55], [32, 51], [24, 41]])]

## Een doos met open kleppen; het pijltje springt er met een boog in.
static func doosin() -> Array:
	return [_v([[16, 46], [16, 80], [74, 80], [74, 46]]), _v([[16, 46], [6, 36]]), _v([[74, 46], [84, 36]]), _v([[6, 36], [22, 36]]), _v([[84, 36], [68, 36]]), _v([[16, 46], [28, 46]]), _v([[74, 46], [62, 46]]),
		_k([[14, 18], [24, 9], [36, 9], [44, 20], [45, 36], [45, 64]]), _v([[34, 54], [45, 67], [56, 54]])]
static func doosin_vol() -> Array: return [_v([[36, 53], [45, 65], [54, 53], [45, 58], [36, 53]])]

## Een olifant van opzij, met zijn slurf in de lucht: hij toetert.
static func olifant() -> Array:
	return [_k([[36, 22], [26, 22], [19, 30], [17, 38], [12, 36], [10, 26], [12, 14], [7, 12], [3, 22], [3, 36], [9, 47], [19, 50]]), _k([[36, 22], [50, 23], [66, 25], [77, 33], [80, 46], [80, 56]]),
		_v([[80, 56], [80, 80], [68, 80], [68, 64]]), _k([[68, 64], [58, 67], [46, 65]]), _v([[46, 65], [46, 80], [34, 80], [33, 62]]), _k([[33, 62], [26, 57], [19, 50]]),
		_k([[40, 24], [53, 27], [56, 40], [50, 51], [42, 49], [37, 38], [40, 24]]), _k([[80, 40], [86, 47], [85, 56]]), _k([[20, 45], [17, 54], [10, 57]])]
static func olifant_vol() -> Array: return [_k([[43, 29], [50, 31], [51, 39], [47, 46], [43, 43], [41, 36], [43, 29]])]

## De kop en de lange hals van een gans, met een hoge bakkersmuts op.
static func gansmuts() -> Array:
	return [_k([[34, 38], [29, 46], [32, 56], [42, 60], [50, 64], [50, 76], [46, 85]]), _k([[62, 38], [67, 48], [70, 62], [72, 74], [70, 85]]), _k([[31, 45], [20, 47], [9, 53], [20, 57], [32, 55]]), _v([[13, 52.5], [30, 51]]),
		_v([[32, 28], [64, 28], [64, 38], [32, 38], [32, 28]]), _k([[33, 28], [24, 22], [25, 11], [35, 9], [41, 4], [52, 3], [59, 9], [69, 10], [71, 21], [63, 28]]), _v([[42, 17], [43, 27]]), _v([[54, 17], [53, 27]])]
static func gansmuts_vol() -> Array: return [_v([[36, 31], [60, 31], [60, 35], [36, 35]]), _k([[16, 52], [24, 49.5], [29, 49], [24, 51], [16, 52]])]

## Een kopje op een schoteltje; er staat een blaadje op, en het dampt.
static func kopje() -> Array:
	return [Licht._boog(42, 40, 24, 6.5, 0, 360), _k([[18, 40], [21, 56], [30, 68], [42, 70], [54, 68], [63, 56], [66, 40]]), _k([[65, 45], [76, 43], [79, 52], [71, 60], [61, 59]]), _k([[10, 74], [24, 81], [42, 83], [60, 81], [74, 74]]), _v([[10, 74], [74, 74]]),
		_k([[33, 29], [29, 22], [35, 15], [31, 7]]), _k([[49, 29], [45, 22], [51, 15], [47, 7]])]
static func kopje_vol() -> Array: return [Licht._boog(42, 40.5, 17, 3.2, 0, 360), _k([[42, 52], [49, 57], [42, 63], [35, 57], [42, 52]])]

## De vuurtoren op zijn rots. De lamp brandt, en schijnt naar twee kanten.
static func vuurtoren() -> Array:
	return [_v([[36, 34], [31, 76]]), _v([[54, 34], [59, 76]]), _v([[32, 34], [58, 34]]), _v([[37, 34], [37, 19], [53, 19], [53, 34]]), _k([[34, 19], [45, 7], [56, 19]]), _v([[34, 19], [56, 19]]), _v([[45, 7], [45, 3]]),
		_v([[35, 46], [55.4, 46]]), _v([[33.4, 60], [57, 60]]), _k([[16, 82], [22, 76], [31, 76], [45, 78], [59, 76], [68, 76], [74, 82]]), _v([[10, 83], [80, 83]]),
		_v([[32, 24], [5, 13]]), _v([[32, 30], [5, 38]]), _v([[58, 24], [85, 13]]), _v([[58, 30], [85, 38]]), _k([[42, 76], [42, 68], [45, 65], [48, 68], [48, 76]])]
static func vuurtoren_vol() -> Array: return [Licht._boog(45, 26.5, 5, 5, 0, 360), _v([[36, 48], [54, 48], [55, 58], [35, 58]]), _v([[28, 26], [9, 20], [9, 31], [28, 28]]), _v([[62, 26], [81, 20], [81, 31], [62, 28]])]

static func pakje() -> Array:
	return [_v([[14, 36], [76, 36], [76, 48], [14, 48], [14, 36]]), _v([[18, 48], [18, 82], [72, 82], [72, 48]]), _v([[39, 36], [39, 82]]), _v([[51, 36], [51, 82]]),
		_k([[45, 34], [34, 32], [22, 26], [20, 14], [30, 9], [40, 18], [45, 34]]), _k([[45, 34], [56, 32], [68, 26], [70, 14], [60, 9], [50, 18], [45, 34]])]
static func pakje_vol() -> Array: return [_v([[41, 38], [49, 38], [49, 80], [41, 80]]), _k([[41, 29], [32, 26], [26, 20], [29, 15], [36, 20], [41, 29]]), _k([[49, 29], [58, 26], [64, 20], [61, 15], [54, 20], [49, 29]])]

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht14.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht14.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht14.json", {"platen": at[1]})
