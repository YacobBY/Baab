# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht4.png + .json: de plaatjes van licht van de leeszaal (verhaal 3), 90 x 90, net zo gemaakt als die in licht.gd en licht2.gd. Je vraagt ze gewoon als
## Platen.plaat("licht", "maan").
##   nee (een leeuwenkop die van nee schudt)   maan   kaartje (aan een touwtje)   vraagteken (het Arabische: het kijkt de andere kant op)   dieren (een meeuw, een krab en een kikker)
##   konijn (met een schoudertas)   haan   nabil   leeuw
## Het tekenen zelf doet licht.gd: een functie met die naam geeft lijnen, <naam>_vol wat helemaal van licht is.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"nee": [[45, 5, 2], [12, 84, 3], [78, 84, 3]],
	"maan": [[74, 8, 4], [9, 12, 3], [82, 82, 4], [10, 82, 2]],      ## geen ster in haar opening: samen zijn ze een teken van het geloof
	"kaartje": [[12, 14, 4], [82, 76, 4], [58, 80, 3], [84, 10, 2]],
	"vraagteken": [[12, 22, 4], [78, 54, 4], [14, 66, 3], [76, 14, 3], [70, 80, 2]],
	"dieren": [[10, 28, 4], [80, 18, 4], [45, 84, 3], [8, 84, 2]],
	"konijn": [[12, 24, 4], [78, 22, 3], [11, 62, 3], [84, 52, 4], [80, 84, 2]],
	"haan": [[10, 52, 4], [58, 12, 3], [16, 78, 3], [80, 78, 4]],
	"nabil": [[9, 10, 4], [81, 11, 3], [14, 80, 4], [76, 82, 3]],
	"leeuw": [[6, 8, 3], [84, 8, 3], [6, 82, 3], [84, 82, 3]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["maan", "vraagteken", "konijn", "haan", "nabil", "nee", "leeuw"]
## Volle stippen: een oog. [x, y, straal]
const STIPPEN := {
	"dieren": [[36.0, 19.5, 1.2], [18.5, 50.5, 1.8], [31.5, 50.5, 1.8], [55.5, 50.0, 1.8], [73.5, 50.0, 1.8]],
	"konijn": [[38.5, 41.5, 1.6], [51.5, 41.5, 1.6]],
	"haan": [[33.0, 29.5, 1.5]],
	"nabil": [[35.0, 45.5, 1.7], [55.0, 45.5, 1.7]],
	"leeuw": [[37.0, 40.0, 1.5], [53.0, 40.0, 1.5]],
}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))
static func _spiegel(lijn: Array) -> Array: return lijn.map(func(q: Vector2) -> Vector2: return Vector2(90.0 - q.x, q.y))
static func _draai(lijnen: Array, graden: float) -> Array: return lijnen.map(func(l: Array) -> Array: return l.map(func(q: Vector2) -> Vector2: return Vector2(45, 45) + (q - Vector2(45, 45)).rotated(deg_to_rad(graden))))

# ------------------------------------------------------------------ de leeuw

## Zijn manen: een krans van krullen om zijn kop.
static func _manen(r: float) -> Array:
	var uit: Array = []
	const N := 13
	for i in N * 6 + 1:
		var a := TAU * i / (N * 6.0) - PI * 0.5
		uit.append(Vector2(45, 46) + Vector2(cos(a), sin(a)) * (r + 3.4 * absf(sin(a * N * 0.5 + PI * N * 0.25))))
	return uit
static func _snuit(dx := 0.0) -> Array:
	return [_v([[45 + dx, 54], [45 + dx, 58]]), _k([[45 + dx, 58], [42 + dx, 62], [37 + dx, 62], [34 + dx, 59]]), _k([[45 + dx, 58], [48 + dx, 62], [53 + dx, 62], [56 + dx, 59]])]
## Twee ronde oren, helemaal van licht, tussen zijn kop en zijn manen: zonder oren is het een bloem.
static func _oren(r: float) -> Array: return [Licht._boog(45 - r, 46 - r, 5.0, 5.0, 0, 348), Licht._boog(45 + r, 46 - r, 5.0, 5.0, 0, 348)]

## Met zijn leesbrilletje laag op zijn neus.
static func leeuw() -> Array:
	return [_manen(36.0), _k([[33, 30], [26, 38], [24, 48], [27, 59], [35, 68], [45, 71], [55, 68], [63, 59], [66, 48], [64, 38], [57, 30], [45, 27], [33, 30]])] + _snuit() + [Licht._boog(36, 49, 5.4, 4.6, 0, 360), Licht._boog(54, 49, 5.4, 4.6, 0, 360), _v([[41, 48], [49, 48]])]
static func leeuw_vol() -> Array: return [_v([[41, 53], [49, 53], [45, 57]])] + _oren(20.0)

## Zijn ogen dicht, en streepjes opzij: hij schudt van nee.
static func nee() -> Array:
	return [_manen(29.0), _k([[35, 33], [29, 40], [28, 49], [31, 58], [38, 64], [45, 66], [52, 64], [59, 58], [62, 49], [61, 40], [55, 33], [45, 31], [35, 33]]), Licht._boog(37, 43, 4, 3.6, 180, 360), Licht._boog(53, 43, 4, 3.6, 180, 360), _k([[39, 58], [45, 56], [51, 58]]), _v([[45, 52], [45, 56]]),
		Licht._boog(45, 46, 38, 38, 157, 203), Licht._boog(45, 46, 38, 38, -23, 23), Licht._boog(45, 46, 43.5, 43.5, 165, 195), Licht._boog(45, 46, 43.5, 43.5, -15, 15)]
static func nee_vol() -> Array: return [_v([[41, 49], [49, 49], [45, 53]])] + _oren(16.0)

# ------------------------------------------------------------------ nacht, een naam, een vraag

static func maan() -> Array: return [[Vector2(-20, -20), Vector2(-20, -20)]]
static func maan_vol() -> Array: return _draai([Licht._boog(43, 45, 34, 34, 62, 298) + Licht._boog(61, 45, 30, 30, 266, 94)], -18.0)

## Een kaartje aan een touwtje, met drie regeltjes: daar komt een naam op.
static func kaartje() -> Array:
	return _draai([_v([[26, 34], [36, 25], [80, 25], [80, 65], [36, 65], [26, 56], [26, 34]]), Licht._boog(36, 45, 3.6, 3.6, 0, 360), _k([[33, 46], [20, 50], [12, 62], [18, 74], [30, 77], [38, 84]]), _k([[33, 44], [18, 46], [6, 56]]),
		_k([[48, 38], [54, 35], [60, 38], [66, 35], [72, 38]]), _v([[48, 46], [73, 46]]), _v([[48, 54], [66, 54]])], -9.0)

## Het Arabische vraagteken. Van rechts bovenaan met een bocht naar links, en dan omlaag: andersom dan dat van ons.
static func vraagteken() -> Array: return [[Vector2(-20, -20), Vector2(-20, -20)]]
static func vraagteken_vol() -> Array:
	var baan := PackedVector2Array(_k([[63, 30], [60, 18], [48, 11], [34, 14], [26, 25], [28, 37], [37, 45], [44, 52], [45, 61]]))
	return [Array(Geometry2D.offset_polyline(baan, 5.4, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND)[0]), Licht._boog(45, 77, 6.2, 6.2, 0, 348)]

# ------------------------------------------------------------------ wie er in het boek komt

## Drie kleintjes die allemaal tegelijk naar binnen willen: een meeuw, een krab en een kikker.
static func dieren() -> Array:
	return [
		_k([[40, 28], [32, 26], [29, 18], [34, 11], [42, 12], [45, 20], [54, 23], [66, 20], [74, 22], [66, 30], [56, 38], [44, 37], [39, 30]]), _v([[29, 18], [20, 21], [30, 23]]), _k([[50, 26], [58, 30], [66, 27]]),
		Licht._boog(25, 68, 15, 9, 0, 360), _v([[20, 60], [18.5, 52]]), _v([[30, 60], [31.5, 52]]), _k([[11, 65], [5, 58], [7, 49], [13, 50], [9, 56]]), _k([[39, 65], [45, 58], [44, 50], [38, 50], [41, 56]]), _v([[15, 76], [10, 81]]), _v([[35, 76], [40, 81]]), _v([[25, 77], [25, 82]]),
		_k([[50, 54], [47, 64], [52, 74], [65, 78], [77, 74], [82, 64], [79, 54]]), _k([[60, 52], [65, 53], [69, 52]]), Licht._boog(55.5, 50, 6, 6, 0, 360), Licht._boog(73.5, 50, 6, 6, 0, 360), _k([[55, 65], [65, 70], [75, 65]])]

## Een konijn met een schoudertas: dat ben jij.
static func konijn() -> Array:
	return [_k([[35, 33], [28, 20], [28, 7], [34, 5], [40, 16], [42, 29]]), _k([[48, 29], [50, 16], [56, 5], [62, 7], [62, 20], [55, 33]]),
		_k([[42, 29], [45, 28.6], [48, 29]]), _k([[35, 33], [30, 41], [33, 51], [45, 56], [57, 51], [60, 41], [55, 33]]), _v([[43, 46], [47, 46], [45, 48.4], [43, 46]]), _k([[45, 48.4], [42, 51], [39, 49.6]]), _k([[45, 48.4], [48, 51], [51, 49.6]]),
		_k([[36, 54], [28, 64], [25, 77], [31, 85], [45, 86], [54, 85]]), _k([[54, 54], [61, 61], [64, 66]]), _k([[37, 55], [48, 61], [60, 70]]), Licht._boog(26, 78, 4, 4, 60, 280)]
static func konijn_vol() -> Array: return [_v([[55, 69], [74, 69], [76, 84], [53, 84]])]

## De haan van opzij, met zijn snavel naar boven: hij roept.
static func haan() -> Array:
	return [_k([[41, 35], [43, 26], [37, 20], [29, 21], [25, 28], [28, 36], [24, 48], [27, 62], [39, 72], [55, 70], [66, 58], [66, 46]]), _k([[41, 35], [46, 46], [56, 50], [66, 46]]),
		_k([[66, 46], [66, 30], [76, 22], [84, 30], [76, 32], [74, 42]]), _k([[74, 42], [80, 38], [87, 44], [84, 52], [78, 50], [70, 56], [66, 58]]), _k([[36, 52], [44, 60], [55, 57], [58, 51]]),
		_v([[40, 72], [40, 84]]), _v([[34, 86], [40, 83], [45, 86]]), _v([[51, 71], [51, 84]]), _v([[46, 86], [51, 83], [57, 86]]), _v([[25, 25], [10, 18], [23, 31]]), _v([[24, 33], [12, 35], [26, 38]])]
static func haan_vol() -> Array:
	return [_k([[28, 21], [23, 13], [29, 14], [31, 6], [36, 12], [42, 8], [42, 21], [35, 19]]), Licht._boog(27, 44, 3.2, 4.6, 0, 348)]

## Nabil van voren: grote oren, een slurf, en zijn pet van de haven.
static func nabil() -> Array:
	var oor := _k([[29, 32], [18, 24], [6, 32], [4, 48], [11, 63], [23, 64], [30, 55]])
	return [oor, _spiegel(oor), _k([[29, 32], [28, 46], [32, 56], [38, 62]]), _k([[61, 32], [62, 46], [58, 56], [52, 63]]), _k([[24, 33], [45, 27], [66, 33]]),
		_k([[39, 52], [38, 66], [40, 79], [48, 86], [57, 82]]), _k([[51, 52], [52, 65], [50, 74], [53, 76], [57, 73]]), _k([[57, 73], [61, 77], [57, 82]]), _v([[39, 62], [44, 63]]), _v([[39, 69], [44, 70]]), _k([[30, 39], [34, 36], [38, 38]]), _k([[52, 38], [56, 36], [60, 39]])]
static func nabil_vol() -> Array: return [_k([[26, 29], [25, 15], [34, 8], [45, 6], [56, 8], [65, 15], [64, 29], [55, 24.6], [45, 23], [35, 24.6], [26, 29]])]

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht4.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht4.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht4.json", {"platen": at[1]})
