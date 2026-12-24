# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht2.png + .json: de plaatjes van licht van verhaal 2, 90 x 90, net zo gemaakt als die in licht.gd. Je vraagt ze gewoon als Platen.plaat("licht", "moerbeien").
##   moerbeien   meisjes   planten   huis   hand   noera   yara   post   lantaarn
## Een nieuw plaatje: een functie met die naam die lijnen geeft, en de naam in ALLE; wat helemaal van licht is staat in <naam>_vol, met de naam in VOL (licht.gd legt het uit).
## Noera en Yara zien eruit zoals op hun portret (kern/dieren): Noera met strepen op haar voorhoofd, lange wimpers en haar ogen dicht, Yara met een kuif, een vlek om haar oog en een open mond.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Licht := preload("res://onderdelen/licht.gd")

const ALLE := {
	"moerbeien": [[12, 16, 4], [84, 38, 3], [8, 36, 2], [46, 44, 2], [10, 80, 3], [45, 83, 3], [83, 82, 2]],
	"meisjes": [[10, 16, 4], [80, 10, 4], [51, 84, 3], [8, 36, 2], [84, 34, 2]],
	"planten": [[14, 34, 4], [76, 30, 4], [24, 12, 3], [68, 11, 3], [7, 50, 2], [84, 48, 3]],
	"huis": [[10, 24, 4], [28, 11, 3], [83, 58, 3], [8, 62, 3], [86, 30, 2]],
	"hand": [[79, 64, 4], [10, 66, 3], [72, 9, 3], [14, 13, 4], [84, 82, 2]],
	"noera": [[9, 11, 4], [84, 38, 3], [12, 78, 4], [81, 78, 3], [49, 9, 3], [84, 12, 2]],
	"yara": [[9, 11, 4], [85, 38, 3], [12, 78, 4], [82, 78, 3], [84, 12, 2]],
	"post": [[12, 14, 4], [80, 12, 3], [45, 10, 3], [10, 82, 3], [80, 82, 4], [46, 83, 2]],
	"lantaarn": [[14, 14, 4], [76, 18, 3], [12, 78, 3], [80, 76, 4], [22, 30, 2]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["moerbeien", "meisjes", "planten", "huis", "hand", "noera", "yara", "post", "lantaarn"]
## Volle stippen: een oog, een knop. [x, y, straal]
const STIPPEN := {
	"huis": [[50.0, 70.0, 0.9]],
	"yara": [[40.5, 44.5, 1.6], [64.5, 44.5, 1.6]],
}

static func _v(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
static func _k(l: Array) -> Array: return Licht._krom(_v(l))
static func _dicht(l: Array) -> Array: return l + [l[0]]

## Lijnen die achter een vorm verdwijnen: alleen wat erbuiten valt blijft over.
static func _achter(lijnen: Array, voor: Array) -> Array:
	var uit: Array = lijnen
	for v: Array in voor:
		var nu: Array = []
		for l: Array in uit: for stuk: PackedVector2Array in Geometry2D.clip_polyline_with_polygon(PackedVector2Array(l), PackedVector2Array(v)): nu.append(Array(stuk))
		uit = nu
	return uit

static func _om(l: Array, m: Vector2, s: float, scheef := 0.0) -> Array: return l.map(func(q: Vector2) -> Vector2: return m + (q * s).rotated(scheef))

# ------------------------------------------------------------------ moerbeien

## Twee moerbeien aan een steel, met een blad. Een moerbei is langwerpig, en een en al bolletjes: die zijn hier vol, anders lijkt het een tros druiven.
const BES := [[-4.6, -17.6], [4.6, -17.6], [-9.2, -9.6], [0.0, -9.6], [9.2, -9.6], [-13.0, -1.4], [-4.6, -1.6], [4.6, -1.6], [13.0, -1.4], [-9.2, 6.4], [0.0, 6.4], [9.2, 6.4], [-4.6, 14.4], [4.6, 14.4]]
const HANGT := [[27.0, 56.0, 0.12], [63.0, 60.0, -0.10]]      ## x, y, zo scheef
static func _bollen(bes: Array, r: float) -> Array:
	return BES.map(func(q: Array) -> Array:
		var m := Vector2(bes[0], bes[1]) + Vector2(q[0], q[1]).rotated(bes[2])
		return Licht._boog(m.x, m.y, r, r, 0, 360))
static func moerbeien() -> Array:
	var kroon := func(x: float, y: float) -> Array: return [_v([[x - 8, y + 1], [x, y - 3], [x + 8, y + 1]])]
	return [_k([[29, 32], [33, 21], [43, 12]]), _k([[61, 36], [56, 22], [43, 12], [39, 5]])] + kroon.call(29.0, 33.0) + kroon.call(61.0, 37.0)
static func moerbeien_vol() -> Array: return HANGT.reduce(func(bij: Array, bes: Array) -> Array: return bij + _bollen(bes, 3.5), [_k([[45, 11], [52, 5], [64, 4], [76, 11], [81, 22], [70, 22], [58, 20], [45, 11]])])

# ------------------------------------------------------------------ de meisjes

## Een kop van een poesje, om (0, 0) heen, 54 breed: de omtrek met zijn oren. Dezelfde lijnen als rana() in licht.gd.
static func _kop() -> Array:
	return Licht._krom([Vector2(-26, -10), Vector2(-27, 2), Vector2(-22, 16), Vector2(-11, 26), Vector2(0, 28), Vector2(11, 26), Vector2(22, 16), Vector2(27, 2), Vector2(26, -10)]) \
		+ Licht._krom([Vector2(26, -10), Vector2(25, -26), Vector2(21, -41), Vector2(15, -33), Vector2(10, -23)]) + Licht._krom([Vector2(10, -23), Vector2(0, -24), Vector2(-10, -23)]) \
		+ Licht._krom([Vector2(-10, -23), Vector2(-15, -33), Vector2(-20, -40), Vector2(-24, -26), Vector2(-26, -10)])
static func _strik(m: Vector2, s: float) -> Array:
	return [[[0, -3], [-8, -7], [-17, -8], [-18, 0], [-17, 8], [-8, 6], [0, 3], [0, -3]], [[0, -3], [8, -7], [17, -8], [18, 0], [17, 8], [8, 6], [0, 3], [0, -3]], [[0, -5], [4, -4], [5, 0], [4, 4], [0, 5], [-4, 4], [-5, 0], [-4, -4], [0, -5]]].map(
		func(l: Array) -> Array: return _om(_k(l), m + Vector2(-25, -17) * s, s, -0.42))

const MEISJES := [[51.0, 31.0, 0.58], [30.5, 62.0, 0.58], [70.0, 62.0, 0.58]]      ## x, y, grootte: Rana achteraan in het midden, en haar zusjes ervoor
static func meisjes() -> Array:
	var koppen: Array = MEISJES.map(func(q: Array) -> Array: return _om(_kop(), Vector2(q[0], q[1]), q[2]))
	var uit: Array = []
	for i in 3:
		var m := Vector2(MEISJES[i][0], MEISJES[i][1])
		var hier: Array = [_dicht(koppen[i])]
		for x: float in [-7.0, 7.0]: hier.append([m + Vector2(x, -2.0), m + Vector2(x, 0.6)])
		if i > 0: hier += [_om(_k([[-8, 11], [0, 16], [8, 11]]), m, 0.6), [m + Vector2(0, 4.6), m + Vector2(0, 5.4)]]
		uit += _achter(hier, koppen.slice(1) if i == 0 else [])
	return uit
static func meisjes_vol() -> Array: return MEISJES.reduce(func(bij: Array, q: Array) -> Array: return bij + _strik(Vector2(q[0], q[1]), float(q[2]) * 1.12), [])

# ------------------------------------------------------------------ Noera en Yara

static func _gezicht() -> Array:
	return [_om(Licht._krom([Vector2(-26, -10), Vector2(-27, 2), Vector2(-22, 16), Vector2(-11, 26), Vector2(0, 28), Vector2(11, 26), Vector2(22, 16), Vector2(27, 2), Vector2(26, -10)]), Vector2(50, 48), 1.0),
		_v([[28, 24], [30, 8], [40, 25]]), _k([[60, 25], [65, 15], [71, 7], [75, 22], [76, 38]]), _v([[48, 58], [52, 58], [50, 60], [48, 58]]),
		_v([[26, 57], [14, 55]]), _v([[27, 62], [16, 65]]), _v([[74, 57], [84, 55]]), _v([[73, 62], [82, 65]])]

static func noera() -> Array:
	var uit := _gezicht() + [_k([[40, 25], [50, 24], [60, 25]]), _v([[50, 25], [50, 35]]), _v([[56.5, 25], [56.5, 31]]), _v([[43.5, 25], [43.5, 31]])]
	for x: float in [38.0, 62.0]:                            # haar ogen dicht, met wimpers aan de buitenkant: zij is de rustige
		var kant := -1.0 if x < 50.0 else 1.0
		uit += [Licht._boog(x, 45, 7, 6.5, 180, 360), _v([[x + 7.0 * kant, 45], [x + 11.0 * kant, 47]]), _v([[x + 4.6 * kant, 50], [x + 7.6 * kant, 53.4]])]
	return uit + [_k([[50, 60], [48, 65], [44, 66], [41, 64]]), _k([[50, 60], [52, 65], [56, 66], [59, 64]])]
static func noera_vol() -> Array: return _strik(Vector2(50, 48), 1.0)

static func yara() -> Array:
	return _gezicht() + [Licht._boog(38, 47, 6.5, 8.5, 0, 360), Licht._boog(62, 47, 6.5, 8.5, 0, 360), _k([[42, 25], [44, 16], [50, 12], [50, 20], [55, 13], [60, 16], [57, 25]]),
		_k([[58, 26], [51, 36], [50, 47], [56, 58], [66, 62], [74, 59]]), _v([[50, 60], [50, 63]]), _k([[39, 62], [44, 64], [50, 63], [56, 64], [61, 62]])]
static func yara_vol() -> Array: return _strik(Vector2(50, 48), 1.0) + [_k([[41, 64], [50, 65], [59, 64], [56, 71], [50, 73], [44, 71], [41, 64]])]

# ------------------------------------------------------------------ planten, een huis, een hand

## Een plant met twee grote bladeren en een knop, en aan elke kant een jonkie, in een bultje aarde.
static func planten() -> Array:
	return [_k([[6, 82], [26, 77], [45, 75], [64, 77], [84, 82]]), _k([[45, 75], [44, 56], [45, 30]]), _k([[17, 78], [18, 71], [16, 65]]), _k([[73, 78], [72, 71], [74, 65]]),
		_k([[45, 30], [37, 23], [39, 12], [45, 5], [51, 12], [53, 23], [45, 30]]), _k([[45, 28], [45, 18]])]
static func planten_vol() -> Array:
	var uit: Array = []
	for q: Array in [[45.0, 57.0, 1.05, -0.62], [16.0, 66.0, 0.52, -0.5], [74.0, 66.0, 0.52, -0.5]]:
		var blad := _om(_k([[0, 0], [5, -7], [14, -10], [26, -8], [18, 1], [9, 4], [0, 0]]), Vector2(q[0] + 0.5, q[1]), q[2], q[3])
		uit += [blad, blad.map(func(p: Vector2) -> Vector2: return Vector2(2.0 * float(q[0]) - p.x, p.y))]
	return uit

## Een huisje met een schuin dak, een schoorsteen met rook, een deurtje, en licht achter twee ramen.
static func huis() -> Array:
	return [_v([[10, 50], [45, 20], [80, 50]]), _v([[19, 43], [19, 80], [71, 80], [71, 43]]), _v([[60, 32], [60, 17], [69, 17], [69, 40]]), [Vector2(38, 80)] + Licht._boog(45, 62, 7, 7, 180, 0) + [Vector2(52, 80)],
		_k([[65, 13], [64, 8], [69, 4], [75, 6], [75, 11], [71, 11], [71, 8]]), _v([[12, 81], [78, 81]])]
static func huis_vol() -> Array: return [_v([[25, 52], [34, 52], [34, 63], [25, 63]]), _v([[56, 52], [65, 52], [65, 63], [56, 63]])]

## Een hand die zwaait: schuin, met een duim aan een kant en een mouw. Geen hand die rechtop en plat staat: dat is voor veel gezinnen iets anders dan een hand.
const HAND := [[-10, 17], [-13, 6], [-20, 1], [-27, -6], [-26, -12], [-20, -12], [-13, -5], [-15, -18], [-16, -30], [-11, -34], [-7, -29], [-5, -15], [-3, -34], [2, -39], [6, -34], [5, -15], [10, -31], [15, -34], [18, -29], [14, -11], [21, -20], [26, -20], [27, -14], [20, -1], [15, 10], [12, 17]]
static func _in_de_hand(l: Array) -> Array: return _om(_k(l), Vector2(46, 50), 1.0, 0.30)
static func hand() -> Array: return [_in_de_hand(HAND), _k([[10, 47], [6, 39], [7, 29]]), _k([[77, 24], [84, 31], [86, 40]])]
static func hand_vol() -> Array: return [_om(_v([[-14, 19], [15, 19], [17, 31], [-16, 31]]), Vector2(46, 50), 1.0, 0.30)]

# ------------------------------------------------------------------ post en een lantaarn

static func _brief(l: Array) -> Array: return _om(_v(l), Vector2(45, 48), 1.0, -0.09)
static func post() -> Array: return [_brief([[-33, -21], [33, -21], [33, 23], [-33, 23], [-33, -21]]), _brief([[-33, -20], [-4, 6]]), _brief([[33, -20], [4, 6]]), _brief([[-33, 22], [-10, 1]]), _brief([[33, 22], [10, 1]])]
static func post_vol() -> Array: return [_om(Licht._boog(0, 0, 6, 6, 0, 360), Vector2(45.4, 54), 1.0)]

## De lantaarn van Baba: een ring om hem aan op te hangen, een dakje, glas met een vlam erin, en een voet.
static func lantaarn() -> Array:
	return [Licht._boog(45, 12, 6, 6, 0, 360), _k([[27, 35], [34, 27], [41, 19], [49, 19], [56, 27], [63, 35]]), _v([[27, 35], [63, 35]]), _v([[31, 35], [29, 66]]), _v([[59, 35], [61, 66]]), _v([[25, 67], [65, 67], [61, 76], [29, 76], [25, 67]]),
		_v([[20, 46], [12, 43]]), _v([[19, 57], [10, 59]]), _v([[70, 46], [78, 43]]), _v([[71, 57], [80, 59]])]
static func lantaarn_vol() -> Array: return [_k([[45, 40], [49, 47], [52, 54], [50, 60], [45, 63], [40, 60], [38, 54], [41, 48], [45, 40]])]

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(Licht.maak(n, "res://onderdelen/licht2.gd"), -Licht.MAAT / 2, -Licht.MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht2.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht2.json", {"platen": at[1]})
