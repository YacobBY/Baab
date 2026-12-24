# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De slappe tak van de moerbeiboom, die over de muur hangt, met een paar donkere bessen. In de dikste zit een worm met een dikke kop en een lange staart: de letter Waaw. Zijn lijn komt
## uit spel/kern/letters.json, dus de letter past er precies overheen (`tak.vak` in heuvel.json).
##   Tak.tak({"wiebel": 1})  ({"zonder": true})      Voetpunt: waar de tak achter de muur verdwijnt
##   Tak.vak() -> Rect2                               waar de worm ligt, vanaf dat voetpunt: het vak van de letter
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")
const Ruis := preload("res://kern/ruis.gd")
const R := preload("res://plekken/heuvel/rijen.gd")
const Muur := preload("res://plekken/heuvel/muur.gd")
const Tuin := preload("res://plekken/tuin/rijen.gd")      ## het is een tak van de boom die daar staat: dezelfde bast, en blad dat geel wordt van de dorst

const B := 108
const H := 84
const VOET := Vector2(96, 76)
const S := 0.275                       ## kunstpixels per letterhonderdste
const DIK := 10.5                      ## halve dikte van een letter, zoals in spel/ui/letterfiguur.gd
const KOP := Vector2(61, 43)           ## het midden van zijn dikke kop, in letterhonderdsten
const BES := Vector2(40, 36)           ## en daar ligt dat op het doek: midden in de dikste bes
const STEEL := Vector2(42, 19)         ## daar hangt die bes aan

static var _lijn := PackedVector2Array()
## De lijn van de letter, in kunstpixels van het doek, rond gemaakt zoals het spel dat doet (lees() en glad() in spel/kern/schrijver.gd).
static func lijn() -> PackedVector2Array:
	if not _lijn.is_empty(): return _lijn
	var pad := ProjectSettings.globalize_path("res://").path_join("../../spel/kern/letters.json")
	var tekst: String = JSON.parse_string(FileAccess.get_file_as_string(pad))["letters"]["waaw_los"]
	var p := PackedVector2Array()
	for q in tekst.get_slice("/", 0).split(" ", false): p.append(Vector2(float(q.get_slice(",", 0)), float(q.get_slice(",", 1))))
	var bocht := PackedVector2Array([p[0]])
	for i in p.size() - 1:
		var n := maxi(1, roundi(p[i].distance_to(p[i + 1]) / 3.0))
		for k in range(1, n + 1): bocht.append(p[i].cubic_interpolate(p[i + 1], p[maxi(i - 1, 0)], p[mini(i + 2, p.size() - 1)], float(k) / n))
	for keer in 6:
		var was := bocht.duplicate()
		for i in range(1, was.size() - 1): bocht[i] = (was[i - 1] + was[i] * 2.0 + was[i + 1]) / 4.0
	for q in bocht: _lijn.append(BES + (q - KOP) * Vector2(S, -S))
	return _lijn

static func vak() -> Rect2:
	var l := lijn()
	var k := Rect2(l[0], Vector2.ZERO)
	for q in l: k = k.expand(q)
	return Rect2(k.position - VOET, k.size).grow(DIK * S)

static func tak(p := {}) -> Art.Plaat:
	var wiebel: float = p.get("wiebel", 0)
	var zonder: bool = p.get("zonder", false)
	var op := -4.0 if zonder else 0.0                         # zonder de dikke bes veert hij een stukje omhoog
	var t := Penseel.new(B, H)
	var hout: Array = Tuin.STAM
	t.slinger([[90, 46], [80, 43], [70, 46], [61, 51]], 1.8, hout, {"toon": 5})
	t.slinger([[95, 82], [93, 56], [86, 34], [72, 20 + op * 0.4], [56, 14.5 + op * 0.8], [42, 17.5 + op]], 3.2, hout, {"toon": 5})
	# hij komt achter de muur en de jasmijn vandaan
	var muur := _muurbeeld()
	t.verf(Rect2i(0, 0, B, H), func(x: int, y: int, c: Color) -> Variant: return null if muur.get_pixel(clampi(x + TAK.x - int(VOET.x), 0, 269), y + TAK.y - int(VOET.y)).a > 0.0 else c)
	# blad: groot en geelgroen, en het hangt slap
	for q: Array in [[92, 50, 84, 16, 4], [85, 33, 112, 18, 4], [81, 43, 104, 15, 4], [74, 21 + op * 0.4, 122, 17, 3], [70, 46, 112, 14, 3], [61, 51, 146, 14, 2], [64, 16.5 + op * 0.6, 100, 16, 3], [90, 40, 48, 15, 2], [79, 26, 38, 13, 2], [70, 19 + op * 0.4, -58, 9, 1], [55, 14.5 + op * 0.8, -112, 8, 2], [44, 17 + op, 218, 9, 2]]:
		_blad(t, Vector2(q[0], q[1]), q[2] + wiebel * 3.0, q[3], q[4], Tuin.DOR if int(q[0]) in [81, 90, 70, 55] and q[3] != 14 or int(q[0]) == 61 else R.BLAD)
	for q: Array in [[74, 57, 0], [55.5, 24 + op * 0.7, 1], [101, 62, 2]]: _bes(t, Vector2(q[0], q[1]), Vector2(3.4, 4.4), 0, q[2])
	if not zonder: _dikke_bes(t, wiebel)
	return Art.Plaat.new(t.klaar(), -int(VOET.x), -int(VOET.y))

const TAK := Vector2i(192, 158)        ## het voetpunt op de plek, zoals in plek.gd: om te weten waar de muur ervoor staat
static var _muur: Image = null
static func _muurbeeld() -> Image:
	if _muur == null: _muur = Muur.teken()
	return _muur

## Een moerbeiblad: breed bij de steel, met een punt, en langs de nerf gevouwen: de ene helft vangt licht. hoek in graden: 90 = recht naar beneden.
static func _blad(t: Penseel, steel: Vector2, hoek: float, lang: float, toon: int, rij: Array) -> void:
	var r := Vector2.from_angle(deg_to_rad(hoek))
	var n := r.orthogonal()
	var vorm: Array = []
	for u: Array in [[0.08, 0.0], [0.0, 0.14], [0.08, 0.32], [0.26, 0.42], [0.48, 0.38], [0.72, 0.22], [1.0, 0.0], [0.72, -0.22], [0.48, -0.38], [0.26, -0.42], [0.08, -0.32], [0.0, -0.14]]:
		var q := steel + r * 2.0 + (r * float(u[0]) + n * float(u[1])) * lang
		vorm.append([q.x, q.y])
	t.st([[steel.x, steel.y], [steel.x + r.x * 3.0, steel.y + r.y * 3.0]], 1.0, rij, {"toon": 5, "glad": true})
	t.vh(vorm, rij, {"toon": toon, "glad": true})
	var punten := PackedVector2Array(vorm.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])))
	var zon := 1.0 if n.dot(Vector2(0.6, -0.8)) > 0.0 else -1.0
	t.verf(Rect2i(0, 0, B, H), func(x: int, y: int, c: Color) -> Color:
		var q := Vector2(x + 0.5, y + 0.5)
		if not Geometry2D.is_point_in_polygon(q, punten): return c
		var naast := (q - steel).dot(n) * zon
		var langs := (q - steel - r * 2.0).dot(r) / lang
		if absf(naast) < 0.55 and langs < 0.84: return rij[maxi(0, toon - 2)]
		var i := toon + (0 if naast > 0.0 else 1) + (1 if langs > 0.72 else 0) - (1 if naast > lang * 0.22 else 0)
		return rij[clampi(i, 0, rij.size() - 1)])

## Een moerbei is een trosje bolletjes. toon: hoeveel donkerder.
static func _bes(t: Penseel, m: Vector2, half: Vector2, toon: int, zaad: int) -> void:
	t.st([[m.x, m.y - half.y - 3.0], [m.x, m.y - half.y + 1.0]], 1.0, R.BLAD, {"toon": 4, "glad": true})
	t.ov(m.x, m.y, half.x, half.y, R.MOERBEI, {"toon": 5, "glad": true})
	var stap := 3.0
	for j in ceili(half.y * 2.0 / stap) + 1:
		for i in ceili(half.x * 2.0 / stap) + 1:
			var q := m - half + Vector2((i + (0.5 if j % 2 else 0.0)) * stap, j * stap * 0.92)
			var u := (q - m) / half
			if u.length() > 0.98: continue
			var licht := u.dot(Vector2(0.55, -0.62)) + (Ruis.punt(i, j, zaad + 3) - 0.5) * 0.25
			var k := clampi(roundi(3.0 - licht * 2.4) + toon, 1, 6)
			for r: Array in [[0, 0, 0], [1, 0, 0], [0, 1, 1], [1, 1, 1]]: t._stip(floori(q.x) + r[0] - 1, floori(q.y) + r[1] - 1, R.MOERBEI[mini(7, k + r[2])]) if t._haal(floori(q.x) + r[0] - 1, floori(q.y) + r[1] - 1) != null else null
			if licht > 0.42: t._stip(floori(q.x), floori(q.y) - 1, R.MOERBEI[maxi(0, k - 2)])

## De dikste bes, met de worm erin; `wiebel` draait ze samen om de steel.
static func _dikke_bes(t: Penseel, wiebel: float) -> void:
	var draai := deg_to_rad(wiebel * 5.0)
	var om := func(q: Vector2) -> Vector2: return STEEL + (q - STEEL).rotated(draai)
	_bes(t, om.call(BES + Vector2(1.0, -0.5)), Vector2(12.6, 14.6), 0, 7)
	# de worm: een bleke rups met ringen, precies zo dik als de letter
	var l := PackedVector2Array()
	var fijn := lijn()
	for i in fijn.size() - 1: for k in 2: l.append(om.call(fijn[i].lerp(fijn[i + 1], k / 2.0)))
	l.append(om.call(fijn[-1]))
	var dik := DIK * S
	t._vorm(func(q: Vector2) -> bool:
		for i in l.size(): if q.distance_squared_to(l[i]) <= dik * dik: return true
		return false, R.WORM, {"toon": 1, "glad": true})
	t.verf(Rect2i(0, 0, B, H), func(x: int, y: int, c: Color) -> Color:
		if not c in R.WORM: return c
		var q := Vector2(x + 0.5, y + 0.5)
		var beste := 0
		for i in l.size(): if q.distance_squared_to(l[i]) < q.distance_squared_to(l[beste]): beste = i
		var af := q - l[beste]
		var ver := af.length() / dik
		var toon := 1 + (2 if af.dot(Vector2(0.55, -0.8)) < -dik * 0.30 and ver > 0.45 else 0) - (1 if af.dot(Vector2(0.55, -0.8)) > dik * 0.28 else 0)
		if beste > 26 and posmod(beste, 8) == 0 and ver < 0.95: toon += 1      # zijn ringen
		return R.WORM[clampi(toon, 0, R.WORM.size() - 1)])
	# zijn gezicht, waar de letter het straks ook heeft (KOP in spel/ui/letterfiguur.gd): zijn ogen boven op zijn kop, en zijn mond onder het gat
	var oog := l[roundi(l.size() * 0.22)]
	for x: int in [-1, 2]: t.stip([[floori(oog.x) + x, floori(oog.y) - 1], [floori(oog.x) + x, floori(oog.y)]], Color("#3D2A38"))
	var mond := l[roundi(l.size() * 0.05)]
	t.stip([[floori(mond.x) - 1, floori(mond.y)], [floori(mond.x), floori(mond.y)]], Color("#7B9A59"))

## Een losse bes, die valt. Met `spat` spat hij open op een neus: 0 tot en met 2 de paarse spetters, 3 is alleen nog een vlekje op die neus. Voetpunt: het midden van de bes.
static func bes(p := {}) -> Art.Plaat:
	if p.has("spat"): return _spat(p["spat"])
	var t := Penseel.new(14, 18)
	_bes(t, Vector2(7, 10), Vector2(4.0, 5.2), 0, 2)
	return Art.Plaat.new(t.klaar(), -7, -10)

## Per beeldje: wat er van de bes over is [breed, hoog, hoeveel lager dan zijn midden], en de spetters [opzij, omlaag, straal]. Ze vliegen op naar twee kanten, en vallen dan.
const SPAT := [
	[[5.4, 3.8, 3.4], [[-9, 0, 1.6], [9, -1, 1.6], [-5, -6, 1.5], [6, -6, 1.5], [0, -8, 1.3]]],
	[[3.9, 2.4, 4.6], [[-14, -3, 1.7], [14, -4, 1.6], [-8, -11, 1.5], [9, -11, 1.6], [1, -14, 1.3]]],
	[[2.6, 1.5, 5.4], [[-18, 3, 1.5], [18, 2, 1.5], [-12, -7, 1.3], [13, -8, 1.4], [3, -12, 1.2]]],
	[[1.7, 1.2, 5.6], []]]
static func _spat(k: int) -> Art.Plaat:
	var t := Penseel.new(48, 40)
	var m := Vector2(24, 22)
	var over: Array = SPAT[k][0]
	t.ov(m.x, m.y + over[2], over[0], over[1], R.MOERBEI, {"toon": 3, "glad": k > 0})
	for q: Array in SPAT[k][1]: t.ov(m.x + q[0], m.y + q[1], q[2], q[2] + 0.4, R.MOERBEI, {"toon": 2, "glad": true})
	return Art.Plaat.new(t.klaar(k < 3), -int(m.x), -int(m.y))
