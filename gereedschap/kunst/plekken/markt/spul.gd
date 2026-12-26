# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er op de markt ligt en staat: de steelpan op zijn vuurtje, de kist vis, het doek met vlekken, het masker op een stokje, de dadels, de kratten van de haan, de dichte mand, een zak dadels.
## Alles staat op het doek waar het op de plek ook staat (maten.gd). Voetpunt: dat uit maten.gd.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const TuinLicht := preload("res://plekken/tuin/licht.gd")
const Kraam := preload("res://plekken/markt/kraam.gd")
const Letters := preload("res://plekken/markt/letters.gd")
const Maat := preload("res://plekken/markt/maten.gd")
const R := preload("res://plekken/markt/rijen.gd")
const T := preload("res://beeld1/rijen.gd")

static func licht(x: int, y: int) -> float: return Kraam.licht(x, y)
const SCHADUW: Array = [Color("#CDB1A2"), Color("#CDB1A2"), Color("#C2A69C")]      ## op de stenen, onder wat er staat

# ------------------------------------------------------------------ de steelpan is Sien

const PAN_S := 0.31                    ## kunstpixels per letterhonderdste
const PAN_NUL := Vector2(9, 231)       ## waar (0, 0) van de letter ligt, op de plek
const VINGERS := [[193, 64], [156, 41], [117, 25]]      ## het midden van elke vinger van de want, in letterhonderdsten; ze zijn alle drie even dik en even hoog
static func pan_vak() -> Rect2: return Letters.vak("sien_los", PAN_S, PAN_NUL)

## Diep en rond, en over zijn steel hangt een ovenwant met drie dikke vingers: dat zijn de drie tandjes van Sien. beeld: 0 stil, 1 en 2 hij rammelt en er komt een sliertje damp uit (hij sist).
static func pan(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new(110, 290)
	var nul := PAN_NUL + Vector2(0, -1 if k == 1 else 0)
	var op := func(x: float, y: float) -> Vector2: return nul + Vector2(x, -y) * PAN_S
	var l := Letters.lijn("sien_los", PAN_S, nul)
	# waar de want ophoudt en de buik begint: het laagste punt rechts van de buik, waar de lijn onder de regel duikt
	var knip := 0
	for i in l.size(): if l[i].x > nul.x + 95.0 * PAN_S and l[i].y < nul.y: knip = i
	var tanden := Array(l.slice(0, knip + 1)).map(func(q: Vector2) -> Array: return [q.x, q.y])
	var buik := Array(l.slice(knip)).map(func(q: Vector2) -> Array: return [q.x, q.y])
	# de steel, schuin omhoog: onder de want steekt hij er aan het eind nog net uit
	var van: Vector2 = op.call(96, 2)
	var tot: Vector2 = op.call(212, 46)
	v.st([[van.x, van.y], [tot.x, tot.y]], 4.4, R.IJZER, 3)
	# de want: een stuk stof met drie gelijke vingers. Geen losse bolletjes: drie stippen boven Sien is een andere letter
	var want := PackedVector2Array([op.call(106, 2), op.call(150, 8), op.call(184, 20), op.call(203, 34), op.call(204, 58), op.call(182, 40), op.call(166, 30), op.call(144, 22), op.call(128, 14), op.call(106, 18)])
	v._vorm(Rect2(op.call(100, 92), Vector2(114, 98) * PAN_S), func(q: Vector2) -> bool:
		if Geometry2D.is_point_in_polygon(q, want) or Vel.tot_lijn(q, tanden) <= Letters.DIK * PAN_S: return true
		for t: Array in VINGERS: if ((q - op.call(t[0], t[1])) / Vector2(4.4, 6.6)).length() <= 1.0: return true
		return false, R.KLAP, func(x: int, y: int) -> int: return 0 if posmod(x + y, 6) == 0 and posmod(x - y, 6) == 0 else 3, {})
	for t: Array in VINGERS:                                    # op elke vinger een streepje licht
		var m: Vector2 = op.call(t[0], t[1])
		for i in 3: v.zet(int(m.x) - 1 + i, int(m.y) - 5 + (1 if i == 0 else 0), R.KLAP, 1)
	# de kom: een diepe ronde buik, met de lijn van de letter als omtrek
	var r := Letters._kader_van(buik)
	var rand := r.position.y - 1.5
	var om := PackedVector2Array(buik.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])))
	om.append(Vector2(r.position.x + 1.0, rand))
	om.append(Vector2(r.end.x, rand))
	var hart := Vector2(r.position.x + r.size.x * 0.66, r.position.y + r.size.y * 0.36)      # hier valt het licht op zijn buik
	v._vorm(Rect2(r.position, r.size).grow(5.0), func(q: Vector2) -> bool: return q.y >= rand and (Geometry2D.is_point_in_polygon(q, om) or Vel.tot_lijn(q, buik) <= Letters.DIK * PAN_S), R.IJZER,
		func(x: int, y: int) -> int:
			var d := ((Vector2(x + 0.5, y + 0.5) - hart) / Vector2(r.size.x * 0.5, r.size.y * 0.72)).length()
			return 1 if d < 0.24 else 2 if d < 0.55 else 3 if d < 0.95 else 4, {})
	var m := Vector2(r.get_center().x - 0.5, rand)
	v.ov(m.x, m.y, r.size.x * 0.5 + 3.4, 3.2, R.IJZER, 1, {"kant": false})
	v.ov(m.x, m.y + 0.2, r.size.x * 0.5 + 1.4, 1.9, R.IJZER, 6, {"kant": false, "lijn": false})
	v.omlijn(6)
	if k > 0:                                                  # damp: slierten zonder rand
		for q: Array in ([[-9, 6, 0], [1, 9, 1], [9, 5, 2]] if k == 1 else [[-7, 9, 2], [3, 6, 0], [10, 8, 1]]):
			for j in q[1]:
				var x := roundi(m.x + q[0] + 1.6 * sin((j + q[2] * 2) * 0.9))
				v.kleur(x, int(m.y) - 5 - j, Color("#FFFDF2") if j < q[1] - 2 else Color("#F1EEF2"))
	return v.plaat(Maat.VUUR, licht)

## Een rond vuurtje op drie poten, met vlammen onder de pan. beeld 0 tot 2: ze flakkeren.
static func vuurtje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new(110, 290)
	var m := Vector2(Maat.VUUR)
	for q: Array in [[-10, -13], [10, 13], [0, 0]]: v.st([[m.x + q[0], m.y - 12], [m.x + q[1], m.y - 1]], 2.4, R.IJZER, 4)
	v._vorm(Rect2(m.x - 16, m.y - 21, 32, 14), func(q: Vector2) -> bool: return q.y > m.y - 21 and ((q - Vector2(m.x, m.y - 21)) / Vector2(16, 13)).length() <= 1.0, R.KLAP, func(x: int, y: int) -> int: return 5 if x < m.x - 7 else 3 if x < m.x + 6 else 2 if y > m.y - 18 else 3, {})
	v.blok(m.x - 17, m.y - 23, m.x + 17, m.y - 19, R.IJZER, 3, {"rond": 1.4})
	for i in 5: v.blok(m.x - 8 + i * 4 - 1, m.y - 15, m.x - 8 + i * 4 + 1, m.y - 12, R.IJZER, 7, {"lijn": false, "kant": false})
	v.omlijn(6)
	# de vlammen, die blijven helder
	for i in 5:
		var hoog: int = [[4, 6, 5, 7, 4], [6, 4, 7, 5, 5], [5, 7, 4, 6, 6]][k][i]
		for j in hoog:
			var b := 2.6 * (1.0 - j / float(hoog))
			for x in range(int(m.x - 10 + i * 5 - b), int(m.x - 10 + i * 5 + b) + 1): v.kleur(x, int(m.y) - 24 - j, Palet.LICHT if j < hoog / 2 and absf(x - m.x + 10 - i * 5) < 1.2 else Palet.VUUR if j < hoog - 2 else Color("#F0845C"))
	return v.plaat(Maat.VUUR, licht)

# ------------------------------------------------------------------ de vis

## Een blauwe kist op de toonbank, vol ijs, met drie vissen. beeld: 0 stil, 1 en 2 een staart zwiept omhoog en omlaag.
static func viskist(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new(110, 270)
	var m := Vector2(Maat.VIS.x, Maat.VIS.y + Maat.TOONBANK)
	for q: Array in [[-20, -13, 5], [-11, -14, 6], [-1, -13, 6], [9, -14, 6], [19, -13, 5]]: v.ov(m.x + q[0], m.y + q[1], q[2], 4.4, R.VIS, 0)
	_vis(v, m + Vector2(-12, -17), -0.10, 0)
	_vis(v, m + Vector2(2, -19), 0.06, 0)
	_vis(v, m + Vector2(14, -16), -0.06, [0, -1, 1][k])
	for q: Array in [[-23, -12, 4], [-15, -11, 5], [-5, -12, 5], [5, -11, 5], [15, -12, 5], [23, -12, 4]]: v.ov(m.x + q[0], m.y + q[1], q[2], 3.2, R.VIS, 0)
	v.blok(m.x - 29, m.y - 12, m.x + 29, m.y, R.BLAUW, func(x: int, y: int) -> int: return 5 if y == int(m.y) - 6 else 3 if Ruis.punt(x / 7, y / 3, 3) < 0.3 else 2)
	for x: int in [-26, 23]: v.blok(m.x + x, m.y - 12, m.x + x + 3, m.y, R.BLAUW, 4, {"lijn": false})
	v.omlijn(6)
	return v.plaat(Maat.VIS, licht)

## Een vis van opzij, met zijn kop naar links. staart: -1 omhoog, 1 omlaag.
static func _vis(v: Vel, m: Vector2, scheef: float, staart: int) -> void:
	var d := func(x: float, y: float) -> Array:
		var q := m + Vector2(x, y).rotated(scheef)
		return [q.x, q.y]
	var op := staart * 5.0
	v.vh([d.call(8, 0), d.call(16, -5 + op), d.call(14.6, 0 + op * 0.8), d.call(16, 5 + op)], R.VIS, 3)
	v.vh([d.call(-13, 0.6), d.call(-9, -3.2), d.call(-2, -5), d.call(5, -3.4), d.call(10, -0.6), d.call(10, 0.8), d.call(4, 3.4), d.call(-4, 4.4), d.call(-10, 3)], R.VIS, func(_x: int, y: int) -> int: return 4 if y < m.y - 1 else 2 if y < m.y + 1 else 1)
	var oog: Array = d.call(-9, -0.8)
	v.stempel(int(oog[0]), int(oog[1]), ["wk", "kk"], {"w": [R.WIT, 0], "k": [R.IJZER, 8]})
	var kieuw: Array = d.call(-5, -2)
	for j in 4: v.zet(int(kieuw[0]) + (1 if j in [1, 2] else 0), int(kieuw[1]) + j, R.VIS, 4)

# ------------------------------------------------------------------ het doek met vlekken

## Over de hele toonbank van de dadelkraam ligt een geel doek met vlekken, met bulten eronder. stand: "ligt", "beweegt0", "beweegt1", en als het eraf glijdt "glijdt0" tot "glijdt2".
static func doek(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "ligt")
	var v := Vel.new(270, 310)
	var m := Maat.DADEL
	var blad := m.y + Maat.TOONBANK
	var zak: float = {"glijdt0": 16.0, "glijdt1": 38.0, "glijdt2": 50.0}.get(stand, 0.0)
	var bult := func(x: float) -> float:
		var u := x - m.x
		var hoog := 3.0 + 15.0 * exp(-pow((u + 26.0) / 14.0, 4.0)) + 7.0 * exp(-pow(u / 10.0, 4.0)) + 15.0 * exp(-pow((u - 27.0) / 14.0, 4.0))
		if stand == "beweegt0": hoog += 6.0 * exp(-pow((u + 8.0) / 9.0, 2.0)) - 1.0
		if stand == "beweegt1": hoog += 6.0 * exp(-pow((u - 13.0) / 9.0, 2.0)) - 1.0
		return hoog * maxf(0.0, 1.0 - zak / 40.0)
	var top := func(x: float) -> float: return blad - 1.0 - bult.call(x) + zak
	var zoom := func(x: float) -> float: return m.y - 7.0 + 2.6 * sin(x * 0.36) + 1.4 * sin(x * 0.17 + 1.0) + (10.0 if zak > 40.0 else 5.0 if zak > 20.0 else 0.0)
	var x0 := m.x - Maat.HALF - 3
	var x1 := mini(269, m.x + Maat.HALF + 3)
	for x in range(x0, x1):
		var t: float = top.call(x + 0.5)
		var z: float = zoom.call(x + 0.5)
		for y in range(int(t), int(z)):
			var plooi := sin(x * 0.36 + 0.4) * clampf((y - blad - 2.0) / 20.0, 0.0, 1.0)
			var toon := 2 + (1 if plooi < -0.35 else -1 if plooi > 0.62 else 0)
			if y < blad + 2 and zak == 0.0: toon = 1 if y < t + 3.0 else 2
			if y < t + 1.0: toon = 0
			if x < x0 + 2 or y > z - 2.0: toon += 1
			v.zet(x, y, R.OKER, toon)
	# de vlekken: donkere ringen, een beetje open, met een warm hart
	for i in 40:
		var rij := i / 8
		var q := Vector2(x0 + 6 + (i % 8) * 12 + (6 if rij % 2 else 0) + (Ruis.punt(i, 1, 5) - 0.5) * 4.0, blad - 4 + rij * 12 + (Ruis.punt(i, 2, 5) - 0.5) * 4.0 + zak * 0.7)
		var r := 3.0 + Ruis.punt(i, 3, 5) * 1.2
		var gat := Ruis.punt(i, 4, 5) * TAU
		for y in range(int(q.y - r - 1), int(q.y + r + 2)):
			for x in range(int(q.x - r - 1), int(q.x + r + 2)):
				if not v.vol(x, y): continue
				var d := (Vector2(x + 0.5, y + 0.5) - q) / Vector2(1.0, 0.86)
				if d.length() > r: continue
				if d.length() > r - 1.7: 
					if absf(angle_difference(d.angle(), gat)) > 0.55: v.zet(x, y, R.VLEK, 1)
				else: v.zet(x, y, R.OKER, 4)
	v.omlijn(6)
	return v.plaat(m, licht)

# ------------------------------------------------------------------ het masker is Miem

const MASKER_S := 0.31
const MASKER_NUL := Vector2(211, 173)
static func masker_vak() -> Rect2: return Letters.vak("miem_los", MASKER_S, MASKER_NUL)

## Een kop met vlekken op een stokje. op: zoveel is hij gezakt achter het doek. bek: 0 dicht, 1 open met tanden, 2 tong uit, 3 scheel.
static func masker(p := {}) -> Art.Plaat:
	var bek: int = p.get("bek", 0)
	var zak: float = p.get("op", 0)
	var v := Vel.new(270, 290)
	var l := Letters.lijn("miem_los", MASKER_S, MASKER_NUL + Vector2(0, zak))
	var hals := 0
	for i in l.size(): if l[i].y < MASKER_NUL.y + zak: hals = i
	var stok: Array = []
	for i in range(maxi(0, hals - 3), l.size()): stok.append([l[i].x, l[i].y])
	v.st(stok, 2.0 * Letters.DIK * MASKER_S * 0.72, R.HOUT, 2)
	var m := MASKER_NUL + Vector2(48.0 * MASKER_S, -48.0 * MASKER_S + zak)
	for k: int in [-1, 1]:                                      # de oren
		v.ov(m.x + k * 10.5, m.y - 11.0, 5.0, 5.0, R.OKER, 2)
		v.ov(m.x + k * 10.5, m.y - 10.6, 2.6, 2.8, R.VLEK, 1, {"lijn": false, "kant": false})
	v.ov(m.x, m.y, 15.4, 13.2, R.OKER, 1, {"bol": true})
	for q: Array in [[-11.5, -4, 2.1], [11.5, -4, 2.1], [-8, -9.4, 1.9], [8, -9.4, 1.9], [0, -11, 1.8], [-13, 3, 1.7], [13, 3, 1.7], [-3.4, -8, 1.2], [3.4, -8, 1.2]]: v.ov(m.x + q[0], m.y + q[1], q[2], q[2] * 0.9, R.VLEK, 1, {"lijn": false, "kant": false})
	v.ov(m.x, m.y + 5.4, 8.4, 5.8, R.WIT, 1, {"lijn": false, "kant": false})
	for k: int in [-1, 1]:                                      # de gaten voor je ogen, met een lichte rand
		v.ov(m.x + k * 5.6, m.y - 2.2, 3.9, 3.9, R.WIT, 1, {"lijn": false, "kant": false})
		if bek == 3: v.ov(m.x + k * 4.2, m.y - 1.4 - k, 1.8, 1.9, R.IJZER, 8, {"lijn": false, "kant": false})
		else: v.ov(m.x + k * 5.6, m.y - 2.0, 2.4, 2.7, R.IJZER, 8, {"lijn": false, "kant": false})
	v.stempel(int(m.x) - 2, int(m.y) + 1, ["nnnnn", ".nnn.", "..n.."], {"n": [R.VLEK, 2]})
	if bek == 0: v.stempel(int(m.x) - 4, int(m.y) + 5, ["n...n...n", ".nnn.nnn."], {"n": [R.VLEK, 3]})
	else:
		v.ov(m.x + 0.5, m.y + 7.0, 6.0, 3.6 if bek == 1 else 3.0, R.VLEK, 5, {"lijn": false, "kant": false})
		for k: int in [-1, 1]: v.stempel(int(m.x) + (-4 if k < 0 else 2), int(m.y) + 4, ["ww", "w."] if k < 0 else [".ww", "..w"], {"w": [R.WIT, 0]})
		if bek == 2: v.ov(m.x + 1.0, m.y + 10.4, 2.8, 4.0, R.KLAP, 1)
	for k: int in [-1, 1]: for j in 2: v.st([[m.x + k * 8, m.y + 4 + j * 2.4], [m.x + k * 17, m.y + 3 + j * 4]], 0.9, R.WIT, 0, {"lijn": false, "kant": false})      # snorharen
	v.omlijn(6)
	return v.plaat(Maat.DADEL, licht)

# ------------------------------------------------------------------ dadels

## Een berg dadels: glimmende bruine ovalen, van onder naar boven.
static func _berg(v: Vel, m: Vector2, half: float, hoog: float, zaad: int) -> void:
	var rijen := int(hoog / 3.4)
	for r in rijen:
		var u := r / float(rijen)
		var b := half * sqrt(1.0 - u * u * 0.92)
		var n := maxi(1, int(b * 2.0 / 5.8))
		for i in n:
			var x := m.x - b + (i + 0.5 + (0.24 if r % 2 else -0.1)) * (2.0 * b / n)
			var y := m.y - 2.0 - r * 3.4 + (Ruis.punt(i, r, zaad) - 0.5) * 1.2
			v.ov(x, y, 3.3, 2.4, R.DADEL, 2 + Ruis.heel(i, r, zaad) % 2)
			for k in 2: v.zet(int(x) + k, int(y - 1.2), R.DADEL, 0 if k else 1)

## Op de toonbank: twee bakken met dadels, en ertussen een paar losse. Daar zit Rana: haar poten komen net over de rand (staplek rana_kraam).
static func dadels(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 270)
	var m := Vector2(Maat.DADEL.x, Maat.DADEL.y + Maat.TOONBANK)
	_berg(v, m + Vector2(0, 1), 11.0, 5.0, 3)
	for q: Array in [[-26, 12.5, 13, 1], [26, 12.5, 13, 2]]:
		_berg(v, m + Vector2(q[0], -5), q[1] - 1.5, q[2], q[3])
		v.vh([[m.x + q[0] - q[1], m.y - 7], [m.x + q[0] + q[1], m.y - 7], [m.x + q[0] + q[1] - 2, m.y], [m.x + q[0] - q[1] + 2, m.y]], R.RIET, func(x: int, y: int) -> int: return 4 if posmod(x + (y % 2) * 2, 4) == 0 else 2)
	v.omlijn(6)
	return v.plaat(Maat.DADEL, licht)

## Een papieren zak vol dadels, met een groen lint. Voetpunt: midden onder.
static func zak(_p := {}) -> Art.Plaat:
	var v := Vel.new(40, 50)
	var m := Vector2(20, 46)
	_berg(v, m + Vector2(0, -24), 9.0, 11.0, 7)
	v.vh([[m.x - 11, m.y - 27], [m.x - 7, m.y - 24], [m.x - 3, m.y - 27], [m.x + 1, m.y - 24], [m.x + 5, m.y - 27], [m.x + 10, m.y - 25], [m.x + 11.5, m.y - 12], [m.x + 11, m.y], [m.x - 11, m.y], [m.x - 12, m.y - 12]], R.RIET, func(x: int, y: int) -> int: return 3 if x < 14 else 1 if x > 27 else 3 if Ruis.vlek(x * 1.5, y, 6.0, 4) > 0.66 else 2)
	v.blok(m.x - 12, m.y - 15, m.x + 12, m.y - 12, R.GRAS, 4)
	v.stempel(int(m.x) - 4, int(m.y) - 18, ["aa...aa", "abb.bba", ".abcba.", "abb.bba", "aa...aa"], {"a": [R.GRAS, 3], "b": [R.GRAS, 4], "c": [R.GRAS, 6]})
	v.omlijn(6)
	return v.plaat(Vector2i(20, 46), licht)

## Een dadelpit, die rolt. beeld 0 tot 2.
static func pit(p := {}) -> Art.Plaat:
	var k: Dictionary = {"a": R.DADEL[1], "b": R.DADEL[2], "c": R.DADEL[4], "o": R.DADEL[6]}
	return Teken.vel([[".oooo.", "oabbco", "oaaoco", "obbbco", ".oooo."], ["..oo..", ".oabo.", "oaobbo", "oabbo.", ".ooo.."], [".ooo.", "oabbo", "oaobo", "obbco", "oabco", ".ooo."]][int(p.get("beeld", 0))], k)

# ------------------------------------------------------------------ de kratten van de haan

static func _krat(v: Vel, x0: int, y0: int, x1: int, y1: int, latten: int, toon: int, zaad: int) -> void:
	v.blok(x0, y0, x1, y1, R.HOUT, 6, {"kant": false})
	var hoog := (y1 - y0) / float(latten)
	for i in latten:
		v.blok(x0, y0 + i * hoog + (0 if i == 0 else 1), x1, y0 + (i + 1) * hoog - (0 if i == latten - 1 else 1), R.HOUT, func(x: int, y: int) -> int:
			var n := Ruis.punt(floori((x + y * 5) / 9.0), y, zaad)
			return toon + (1 if n < 0.16 else -1 if n > 0.93 else 0), {"lijn": false})
	for x: int in [x0 + 1, x1 - 7]:
		v.blok(x, y0, x + 6, y1, R.HOUT, toon - 1)
		for y: int in [y0 + 4, y1 - 5]: v.zet(x + 3, y, R.IJZER, 3)

## Drie kratten op elkaar, met sinaasappels in de middelste. Bovenop is het plat: daar staat de haan (Maat.HAAN), en zijn bord zit op het bovenste krat.
static func kratten(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	var m := Maat.KRATTEN
	v.ov(m.x - 5, m.y - 1, 40, 4.0, SCHADUW, 0, {"kant": false, "lijn": false})
	_krat(v, m.x - 33, m.y - 28, m.x + 31, m.y, 3, 3, 3)
	# de middelste is open van voren: daar liggen sinaasappels in
	v.blok(m.x - 25, m.y - 54, m.x + 30, m.y - 28, R.HOUT, 7, {"kant": false})
	for r in 2: for i in 5 + r: v.ov(m.x - 20 + i * 9 + (4 if r == 0 else 0), m.y - 40 + r * 7, 5.0, 4.8, ORANJE, 1, {"bol": true})
	for q: Array in [[-54, -48], [-34, -28]]: v.blok(m.x - 25, m.y + q[0], m.x + 30, m.y + q[1], R.HOUT, func(x: int, y: int) -> int: return 2 + (1 if Ruis.punt(floori((x + y * 5) / 9.0), y, 8) < 0.2 else 0))
	for x: int in [-25, 24]: v.blok(m.x + x, m.y - 54, m.x + x + 6, m.y - 28, R.HOUT, 2)
	_krat(v, m.x - 32, m.y - 90, m.x + 32, m.y - 54, 3, 3, 12)
	v.blok(m.x - 34, m.y - 91, m.x + 34, m.y - 87, R.HOUT, 1)
	v.omlijn(6)
	return v.plaat(m, licht)

const ORANJE: Array = [Color("#FFF0B8"), Color("#FFD27C"), Color("#FBB152"), Color("#F08F45"), Color("#D87244"), Color("#B55A46"), Color("#904846"), Color("#6E3943"), Color("#522E3C"), Color("#3C2433")]

## Het bord van de haan, op het bovenste krat gespijkerd. Van binnen 46 bij 24.
static func haanbord(p := {}) -> Art.Plaat:
	var t := Penseel.new(60, 40)
	t.bk(2, 2, 58, 36, R.HOUT, {"toon": 2, "rond": 2})
	Spullen._nerf(t, Rect2i(2, 2, 56, 34), R.HOUT, 9, 14)
	t.bk(6, 6, 53, 31, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(7, 7, 53, 31, [Spullen.BORD], {"lijn": false, "glad": true})
	for q: Array in [[4, 4], [55, 4], [4, 33], [55, 33]]: t.stip([q], R.IJZER[4])
	return TuinLicht.bord(t, Vector2i(30, 36), Rect2i(7, 7, 46, 24), p.get("licht", false))

# ------------------------------------------------------------------ de dichte mand

## Een rieten mand met een deksel, en eraan een half bordje: links is het afgescheurd. stand: "dicht", "wiebel0", "wiebel1", "kier" (twee oogjes), "krab" en "krab1" (de krab zwaait met zijn scharen).
static func mand(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new(270, 310)
	var m := Vector2(Maat.MAND)
	var scheef: float = {"wiebel0": -1.6, "wiebel1": 1.6}.get(stand, 0.0)
	var op: float = {"kier": 9.0}.get(stand, 0.0)
	var krab := stand.begins_with("krab")
	v.ov(m.x - 4, m.y - 1, 22, 3.2, SCHADUW, 0, {"kant": false, "lijn": false})
	var riet := func(x: int, y: int) -> int:
		var a := posmod(floori(x / 4.0) + floori(y / 3.0), 2)
		return (2 if a else 3) + (1 if posmod(y, 3) == 2 else 0) - (1 if x > m.x + 9 else 0) + (1 if x < m.x - 11 else 0)
	if op > 0.0:                                                # binnenin is het donker, met twee oogjes
		v.blok(m.x - 16, m.y - 36, m.x + 16, m.y - 25, R.DIEP, 6, {"kant": false})
		for k: int in [-1, 1]:
			v.ov(m.x + k * 4.5, m.y - 31.5, 3.0, 3.2, R.WIT, 0, {"lijn": false, "kant": false})
			v.blok(m.x + k * 4.5 - 1, m.y - 33, m.x + k * 4.5 + 1, m.y - 30, R.IJZER, 8, {"lijn": false, "kant": false})
	if krab:                                                    # het deksel is achterover geklapt, en de krab staat rechtop in de mand
		_deksel(v, m + Vector2(3, -31), 0.0, true)
		v.ov(m.x, m.y - 27, 17, 4.4, R.DIEP, 6, {"kant": false})
		_krab(v, m + Vector2(-1, -30), stand == "krab1")
	v.vh([[m.x - 17 + scheef, m.y - 27], [m.x + 17 + scheef, m.y - 27], [m.x + 19 + scheef * 0.5, m.y - 14], [m.x + 15, m.y], [m.x - 15, m.y], [m.x - 19 + scheef * 0.5, m.y - 14]], R.RIET, riet)
	v.st([[m.x - 17 + scheef, m.y - 26.5], [m.x + 17 + scheef, m.y - 26.5]], 3.2, R.RIET, 1)
	# het deksel, met een knop
	if not krab: _deksel(v, m + Vector2(scheef * 1.6, -29.0 - op), op * 0.2, false)
	# het halve bordje, met een touwtje aan de rand
	for x: int in [-6, 9]: v.st([[m.x + x, m.y - 26], [m.x + x, m.y - 21]], 1.2, R.RIET, 5, {"lijn": false})
	v.vh([[m.x - 11, m.y - 22], [m.x + 14, m.y - 22], [m.x + 14, m.y - 2], [m.x - 10, m.y - 2], [m.x - 13, m.y - 6], [m.x - 9.6, m.y - 9], [m.x - 13.4, m.y - 13], [m.x - 9.8, m.y - 17], [m.x - 12.6, m.y - 20]], R.HOUT, 2)
	v.vh([[m.x - 8, m.y - 20], [m.x + 12, m.y - 20], [m.x + 12, m.y - 4], [m.x - 7.6, m.y - 4], [m.x - 9.6, m.y - 7], [m.x - 6.4, m.y - 10], [m.x - 9.8, m.y - 13], [m.x - 6.6, m.y - 17]], [Spullen.BORD], 0, {"lijn": false, "kant": false})
	v.omlijn(6)
	return v.plaat(Maat.MAND, licht)

## Het deksel van de mand. achterover: je kijkt tegen de binnenkant.
static func _deksel(v: Vel, d: Vector2, links: float, achterover: bool) -> void:
	if achterover:
		v.ov(d.x + 4, d.y - 11, 19, 14, R.RIET, func(x: int, y: int) -> int: return 5 + (1 if posmod(x + y / 2, 4) == 0 else 0))
		v.ov(d.x + 4, d.y - 10, 15.5, 10.8, R.RIET, func(x: int, y: int) -> int: return 6 + (1 if posmod(x + y / 2, 4) == 0 else 0), {"lijn": false})
		return
	v.vh([[d.x - 19, d.y + 1 + links], [d.x - 14, d.y - 5 + links * 0.6], [d.x, d.y - 7], [d.x + 14, d.y - 5], [d.x + 19, d.y + 1], [d.x + 18, d.y + 3], [d.x - 18, d.y + 3 + links]], R.RIET, func(x: int, y: int) -> int: return 1 + (1 if posmod(x, 4) == 0 else 0) + (1 if y > d.y else 0))
	v.ov(d.x, d.y - 8, 3.2, 2.4, R.RIET, 3)

static func _krab(v: Vel, m: Vector2, hoog: bool) -> void:
	var o := {"a": [R.KLAP, 2], "b": [R.KLAP, 3], "c": [R.KLAP, 5], "w": [R.WIT, 0], "k": [R.IJZER, 8]}
	for k: int in [-1, 1]:
		var y := m.y - (13.0 if hoog == (k > 0) else 9.0)
		v.st([[m.x + k * 8, m.y - 2], [m.x + k * 13, m.y - 6], [m.x + k * 13, y]], 2.4, R.KLAP, 3)
		v.stempel(int(m.x + k * 13) - 3, int(y) - 5, [".a..a", "ab.ba", "abbba", ".bbb."] if k > 0 else ["a..a.", "ab.ba", "abbba", ".bbb."], o)
	v.ov(m.x, m.y - 2, 10.5, 6.4, R.KLAP, 2, {"bol": true})
	for k: int in [-1, 1]:
		v.st([[m.x + k * 3.6, m.y - 6], [m.x + k * 3.6, m.y - 10]], 1.4, R.KLAP, 3)
		v.stempel(int(m.x + k * 3.6) - 2, int(m.y) - 13, [".ww.", "wwkw", "wkkw", ".ww."], o)
	v.stempel(int(m.x) - 2, int(m.y) - 2, ["c..c", ".cc."], o)

# ------------------------------------------------------------------ slingers

## Vlaggetjes tussen de twee kramen, over de haan heen en boven de letters op de zeilen. stand: "rol" (opgerold, aan elke paal een bosje), of 0 tot 3 (ze waaien). Voetpunt: het midden van de grond.
static func slingers(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 270)
	var l := Vector2(Maat.VIS.x + 31, Maat.VIS.y - 167)
	var r := Vector2(Maat.DADEL.x - 31, Maat.DADEL.y - 167)
	for m: Vector2 in [l, r]:                                   # de paaltjes waar ze aan hangen, naast de borden
		v.blok(m.x - 1, m.y - 3, m.x + 1, m.y + 42, R.HOUT, 4, {"lijn": false})
		v.ov(m.x, m.y - 4, 2.2, 2.2, R.OKER, 2, {"lijn": false})
	if str(p.get("stand", "rol")) == "rol":
		for m: Vector2 in [l, r]:
			var kl := [R.KLAP, R.OKER, R.TEAL, R.WIT, R.BLAUW]
			for i in 5: v.ov(m.x + [-2, 2, -1, 3, 0][i], m.y + [1, 3, 6, 7, 10][i], 3.0, 2.6, kl[i], 2)
		v.omlijn(5)
		return v.plaat(Vector2i(135, Maat.GROND), licht)
	var k := int(p.get("stand", 0))
	for q: Array in [[l, r, 6.5, 13]]:
		var a: Vector2 = q[0]
		var z: Vector2 = q[1]
		var lijn := func(u: float) -> Vector2: return a.lerp(z, u) + Vector2(0, q[2] * 4.0 * u * (1.0 - u) + 0.7 * sin(u * 9.0 + k * TAU / 4.0))
		var n: int = q[3]
		for i in n:
			var m: Vector2 = lijn.call((i + 0.5) / n)
			var waai := 1.5 * sin(i * 1.3 + k * TAU / 4.0)
			var kl: Array = [R.KLAP, R.OKER, R.TEAL, R.WIT, R.BLAUW][i % 5]
			v.vh([[m.x - 3.6, m.y], [m.x + 3.6, m.y], [m.x + waai, m.y + 8.0]], kl, 1 + (1 if waai < 0.0 else 0))
		for i in int(z.x - a.x) + 1:
			var m: Vector2 = lijn.call(i / maxf(1.0, z.x - a.x))
			v.zet(int(m.x), int(m.y), R.HOUT, 5)
	return v.plaat(Vector2i(135, Maat.GROND), licht)
