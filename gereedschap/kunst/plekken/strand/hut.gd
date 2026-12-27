# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De hut van handdoeken over twee stokken. Haar ingang is de letter Haa, los: rond van onderen, en een beetje spits van boven. De dikke gerolde zoom om de ingang loopt precies langs de lijn die
## het kind schrijft (spel/kern/letters.json), en daarbinnen is het donker.
##   hut({"puf": 0, "ogen": 0, "valt": 0})
##        puf: 1 en 2, de handdoeken bollen en er waait warme lucht uit      ogen: 1 er kijkt iemand uit het donker, 2 met de ogen dicht
##        valt: 1 en 2 onderweg, 3 ze ligt om, 4 en 5 er wiebelt iemand onder de handdoeken
## Voetpunt: M.HUT, midden onder. Wil de eigenaar een ander ding voor Haa: verander INGANG, of laat ingang() weg en zet in strand.json bij `haa` een ander ding.
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Letters := preload("res://plekken/markt/letters.gd")
const M := preload("res://plekken/strand/maten.gd")
const R := preload("res://plekken/strand/rijen.gd")

const INGANG := "haa_los"
const S := 0.86                        ## kunstpixels per letterhonderdste
const NUL := Vector2(M.HUT.x - 33.4, M.HUT.y + 2.0)      ## waar (0, 0) van de letter ligt, op de plek

static func licht(_x: int, _y: int) -> float: return 1.0
static func vak() -> Rect2: return Letters.vak(INGANG, S, NUL)

## Zo breed is de hut aan elke kant op rij y: bovenaan smal, en onderaan waaieren de handdoeken uit.
static func _half(y: float, bol: float) -> float:
	var t := clampf((y - M.TOP) / float(M.HUT.y - M.TOP), 0.0, 1.0)
	return 4.0 + 39.5 * pow(t, 0.72) + 2.5 * t * t * t + bol * sin(t * PI)

static func hut(p := {}) -> Art.Plaat:
	var valt: int = p.get("valt", 0)
	var v := Vel.new(290, 300)
	if valt >= 3: _om(v, valt - 3)
	elif valt > 0: _zakt(v, valt)
	else: _staat(v, p.get("puf", 0), p.get("ogen", 0))
	return v.plaat(M.HUT, licht)

static func _stokken(v: Vel, m: Vector2, top: float) -> void:
	v.st([[m.x - 34, m.y - 2], [m.x + 7, top - 9]], 3.0, R.HOUT, 3)
	v.st([[m.x + 34, m.y - 2], [m.x - 7, top - 9]], 3.0, R.HOUT, 2)

static func _staat(v: Vel, puf: int, ogen: int) -> void:
	var m := Vector2(M.HUT)
	var bol: float = [0.0, 1.6, 3.0][puf]
	_stokken(v, m, M.TOP)
	for y in range(M.TOP - 1, int(m.y)):
		var half := _half(y, bol)
		for x in range(int(m.x - half) - 1, int(m.x + half) + 1):
			var u := (x + 0.5 - m.x) / half
			if absf(u) > 1.0: continue
			var zoom := m.y - 1.0 - 2.4 * absf(sin(u * 7.0 + 0.6)) - 2.0 * (1.0 - absf(u))
			if y > zoom: continue
			_doek(v, x, y, u, clampf((y - M.TOP) / (m.y - M.TOP), 0.0, 1.0), zoom - y < 1.6)
	# een klein handdoekje boven over de stokken heen, met franje
	v.vh([[m.x - 9, M.TOP - 3], [m.x + 9, M.TOP - 3], [m.x + 17, M.TOP + 13], [m.x + 10, M.TOP + 16], [m.x + 2, M.TOP + 13], [m.x - 6, M.TOP + 17], [m.x - 16, M.TOP + 13]], R.OKER, func(x: int, y: int) -> int: return 1 if posmod(y - x / 6, 6) < 4 else 3)
	_ingang(v, ogen)
	v.omlijn(6)
	if puf > 0:                                                # warme lucht: slierten zonder rand
		var mond := Vector2(m.x, m.y - 44)
		for q: Array in ([[-20, 4, 20, 0], [0, -2, 24, 1], [19, 6, 18, 2]] if puf == 1 else [[-23, -4, 22, 1], [3, -9, 25, 2], [23, -1, 20, 0]]):      # ze waaieren uit de ingang omhoog
			for j in q[2]:
				var x := roundi(mond.x + q[0] * (1.0 + j * 0.012) + 2.6 * sin((j + q[3] * 3) * 0.5))
				for k in (3 if j > 3 and j < q[2] - 8 else 2 if j < q[2] - 3 else 1): v.kleur(x + k, int(mond.y) + q[1] - j, Color("#FFFDF2") if k < 2 else Color("#F3E2D0"))

## Vier handdoeken naast elkaar, met banen die naar boven toe smaller worden. u: -1 links tot 1 rechts; t: 0 boven tot 1 onder.
static func _doek(v: Vel, x: int, y: int, u: float, t: float, zoom: bool) -> void:
	var f := (u + 1.0) * 2.0                                   # 0 tot 4
	var nr := clampi(floori(f), 0, 3)
	var in_doek := f - nr
	var rij: Array = [R.TEAL, R.WIT, R.KLAP, R.WIT][nr]
	var toon := 2
	match nr:
		0: if fposmod(in_doek * 4.0, 1.0) < 0.36: rij = R.WIT
		1: if fposmod(t * 9.0, 1.0) < 0.42: rij = R.BLAUW; toon = 3 if fposmod(t * 9.0, 1.0) > 0.30 else 2
		2: if fposmod(in_doek * 4.0, 1.0) < 0.36: rij = R.WIT
		3: if in_doek > 0.24 and in_doek < 0.40 or in_doek > 0.62 and in_doek < 0.78: rij = R.TEAL
	if rij == R.WIT: toon = 1
	var plooi := sin(in_doek * TAU * 1.5 + t * 2.0 + nr) * (0.2 + 0.9 * t)
	toon += 1 if plooi > 0.55 else 0
	if in_doek < 0.035 + 0.02 / maxf(0.1, t) and nr > 0: toon += 2      # de naad
	toon += 1 if u < -0.55 else -1 if u > 0.35 and u < 0.62 and plooi < 0.0 else 0
	if zoom: toon += 1
	v.zet(x, y, rij, maxi(0, toon))

static func lijn() -> PackedVector2Array: return Letters.lijn(INGANG, S, NUL)

static func _ingang(v: Vel, ogen: int) -> void:
	var l := lijn()
	var rand := Array(l).map(func(q: Vector2) -> Array: return [q.x, q.y])
	rand.append(rand[0])
	var k := Letters._kader_van(rand)
	v._vorm(k.grow(4.0), func(q: Vector2) -> bool: return Geometry2D.is_point_in_polygon(q, l) or Vel.tot_lijn(q, rand) <= 3.6, R.KORAAL, func(x: int, y: int) -> int:
		return 1 if posmod(floori(atan2(y - k.get_center().y, x - k.get_center().x) * 5.0), 2) == 0 else 3, {})
	v._vorm(k, func(q: Vector2) -> bool: return Geometry2D.is_point_in_polygon(q, l) and Vel.tot_lijn(q, rand) > 2.4, R.DIEP, func(x: int, y: int) -> int:
		var af := ((Vector2(x, y) - k.get_center() - Vector2(0, 5)) / (k.size * 0.5)).length()
		return 6 if af < 0.6 else 5, {"kant": false})
	if ogen > 0:
		var m := Vector2(k.get_center().x + 0.5, k.get_center().y + 7.0)
		for s: int in [-1, 1]:
			var o := m + Vector2(s * 7.5, 0)
			if ogen == 1:
				v.ov(o.x, o.y, 4.6, 4.6, R.OKER, 0, {"lijn": false, "kant": false})
				v.ov(o.x, o.y + 0.2, 1.1, 2.6, R.DIEP, 7, {"lijn": false, "kant": false})
				v.zet(int(o.x + 1), int(o.y - 2), R.WIT, 0)
			else: for i in 7: v.zet(int(o.x) - 3 + i, int(o.y) + [0, 1, 2, 2, 2, 1, 0][i], R.OKER, 3)

## Onderweg: de stokken gaan uit elkaar, en de handdoeken zakken.
static func _zakt(v: Vel, k: int) -> void:
	var m := Vector2(M.HUT)
	var top: float = [0.0, m.y - 74.0, m.y - 48.0][k]
	var wijd: float = [0.0, 1.10, 1.24][k]
	v.st([[m.x - 40 - k * 5, m.y - 2], [m.x + 2 - k * 6, top - 8]], 3.0, R.HOUT, 3)
	v.st([[m.x + 40 + k * 5, m.y - 2], [m.x + 4 + k * 8, top - 6]], 3.0, R.HOUT, 2)
	for y in range(int(top), int(m.y)):
		var t := (y - top) / (m.y - top)
		var half := (10.0 + 36.0 * pow(t, 0.6)) * wijd
		for x in range(int(m.x - half), int(m.x + half) + 1):
			var u := (x + 0.5 - m.x) / half
			if absf(u) > 1.0 or y < top + 6.0 * absf(sin(u * 5.0 + k)) or y > m.y - 1.0 - 3.0 * absf(sin(u * 6.0 + 1.0)): continue
			_doek(v, x, y, u + 0.05 * sin(t * 6.0 + k * 2.0), t, false)
	for i in 5: v.st([[m.x - 24 + i * 12, top + 14 + (i % 2) * 5], [m.x - 30 + i * 14, m.y - 8]], 1.4, R.DIEP, 3, {"lijn": false, "op": true})
	v.omlijn(6)

## Omgevallen: een laag bergje handdoeken, met twee stokken eruit. k: 1 en 2 er zit iemand onder.
static func _om(v: Vel, k: int) -> void:
	var m := Vector2(M.HUT)
	v.st([[m.x - 46, m.y - 3], [m.x - 6, m.y - 30]], 3.0, R.HOUT, 3)
	v.st([[m.x + 10, m.y - 22], [m.x + 43, m.y - 11]], 3.0, R.HOUT, 2)
	var bult: float = [0.0, 5.0, 3.0][k]
	var waar: float = [0.0, -7.0, 8.0][k]
	var hoog := func(x: float) -> float:
		var q := x - m.x
		var h := 15.0 * exp(-pow((q + 22.0) / 15.0, 2.0)) + 21.0 * exp(-pow((q - 3.0) / 17.0, 2.0)) + 14.0 * exp(-pow((q - 28.0) / 13.0, 2.0)) + 1.5 * sin(q * 0.5)
		return h + bult * exp(-pow((q - waar) / 9.0, 2.0)) + 2.0
	for x in range(int(m.x) - 48, int(m.x) + 49):
		var h: float = hoog.call(x + 0.5)
		if h < 3.0: continue
		var onder := m.y - 1.0 - 1.6 * absf(sin(x * 0.31))
		for y in range(int(m.y - h), int(onder)):
			var q := x + 0.5 - m.x
			var golf := y - (m.y - h)
			var nr := 0 if q + golf * 0.7 < -16.0 else 1 if q - golf * 0.4 < 8.0 else 2
			var rij: Array = [R.TEAL, R.BLAUW, R.KLAP][nr]
			var baan := fposmod((q * [0.8, 0.35, 1.0][nr] + golf * [0.6, 1.0, -0.5][nr]) / 7.0, 1.0)
			var toon := 2
			if baan < 0.42: rij = R.WIT; toon = 1
			if golf < 2.0: toon -= 1
			toon += 1 if sin(q * 0.42 + golf * 0.35) > 0.5 else 0
			toon += 1 if onder - y < 3.0 else 0
			v.zet(x, y, rij, maxi(0, toon))
	for q: Array in [[[-16, -14], [-25, -3]], [[8, -17], [15, -4]], [[-4, -20], [-9, -8]]]:      # diepe plooien waar twee handdoeken over elkaar vallen
		v.st([[m.x + q[0][0], m.y + q[0][1]], [m.x + q[1][0], m.y + q[1][1]]], 1.4, R.DIEP, 3, {"lijn": false, "op": true})
	v.vh([[m.x + 14, m.y - 18], [m.x + 34, m.y - 14], [m.x + 38, m.y - 4], [m.x + 20, m.y - 6]], R.OKER, func(x: int, y: int) -> int: return 1 if posmod(y - x / 6, 6) < 4 else 3)
	v.omlijn(6)
