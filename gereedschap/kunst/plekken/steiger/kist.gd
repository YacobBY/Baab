# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De grote kist waar van alles in rommelt.
##   kist({"stand": "dicht"})     dicht, rammel0 en rammel1, sleutel (hij steekt in het slot), kier, open (met het touw erin), leeg (het touw is eruit); "muis": true = Moenier zit erin, met een noot; "licht": het bord geeft licht
##   onder_doek({"rammel": 0})    in 27: achter het tafeltje, onder een zeil
##   lijn({})                     de lijn van krijt eromheen
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const Muis := preload("res://plekken/markt/muis.gd")
const Spul := preload("res://plekken/steiger/spul.gd")
const M := preload("res://plekken/steiger/maten.gd")
const R := preload("res://plekken/steiger/rijen.gd")

const HALF := 42                       ## zo breed is hij, naar allebei de kanten
const BOVEN := 44                      ## zo hoog is de bak, zonder deksel

static func _plank(x: int, y: int, toon: int, zaad: int) -> int:
	var n := Ruis.punt(floori((x + y * 5) / 11.0), y, zaad)
	return toon + (1 if n < 0.17 else -1 if n > 0.93 else 0)

static func kist(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new(270, 330)
	var schuif: int = {"rammel0": -1, "rammel1": 1}.get(stand, 0)
	var m := Vector2(M.KIST) + Vector2(schuif, 0)
	var op: float = {"kier": 4.0, "rammel0": 1.0, "rammel1": 3.0}.get(stand, 0.0)
	var open := stand in ["open", "leeg"]
	var y1 := m.y - BOVEN
	if open:                                                   # het deksel staat rechtop achter de bak, met zijn binnenkant naar ons toe
		v.blok(m.x - HALF - 1, y1 - 30, m.x + HALF + 1, y1 - 4, R.HOUT, func(x: int, y: int) -> int: return _plank(x, y, 5 if posmod(y - int(y1), 9) else 7, 3), {"rond": 6.0})
		for k: int in [-28, 28]: v.blok(m.x + k - 3, y1 - 30, m.x + k + 3, y1 - 4, R.IJZER, 5)
		v.blok(m.x - HALF + 1, y1 - 7, m.x + HALF - 1, y1 + 4, R.DIEP, 5, {"kant": false})
		if stand == "open": _rol(v, Vector2(m.x - 13, y1 - 3), 1.0)
		if p.get("muis", false):
			var pl := Muis.moenier({"stand": p.get("doet", "kijkt"), "hap": "kruimel"})
			for y in pl.img.get_height(): for x in pl.img.get_width():
				var c := pl.img.get_pixel(x, y)
				var q := Vector2i(int(m.x) + 24 + pl.dx + x, int(y1) + 3 + pl.dy + y)
				if c.a > 0.5 and q.y < y1 + 3: v.kleur(q.x, q.y, c)
	# de bak: brede planken, en ijzeren banden
	v.blok(m.x - HALF, y1, m.x + HALF, m.y, R.HOUT, func(x: int, y: int) -> int: return 6 if posmod(y - int(y1), 15) == 14 else _plank(x, y, 3, 8), {"rond": 1.5})
	for k: int in [-HALF, HALF - 7]: v.blok(m.x + k, y1, m.x + k + 7, m.y, R.IJZER, 3)
	v.blok(m.x - HALF, m.y - 4, m.x + HALF, m.y, R.IJZER, 4)
	for q: Array in [[-HALF + 3.5, 8], [-HALF + 3.5, 24], [-HALF + 3.5, 38], [HALF - 3.5, 8], [HALF - 3.5, 24], [HALF - 3.5, 38]]: v.ov(m.x + q[0], y1 + q[1], 1.4, 1.4, R.IJZER, 1, {"lijn": false})
	if not open:                                               # het deksel, bol
		if op > 0.0: v.blok(m.x - HALF + 1, y1 - op, m.x + HALF - 1, y1, R.DIEP, 6, {"kant": false})
		v._vorm(Rect2(m.x - HALF - 2, y1 - 17 - op, HALF * 2 + 4, 18), func(q: Vector2) -> bool:
			var u := absf(q.x - m.x) / (HALF + 2.0)
			return q.y < y1 + 1.0 - op and u < 1.0 and q.y > y1 - op - 16.0 + 6.0 * pow(u, 5.0), R.HOUT, func(x: int, y: int) -> int: return _plank(x, y, 2 if y < y1 - 8 - op else 3, 5), {})
		for k: int in [-28, 22]: v.blok(m.x + k, y1 - 16 - op, m.x + k + 6, y1 + 1 - op, R.IJZER, 3)
		v.blok(m.x - HALF - 2, y1 - 2 - op, m.x + HALF + 2, y1 + 1 - op, R.IJZER, 4, {"rond": 1.0})
	# het bord, met een lichte lijst
	var h := Rect2i(M.KISTHOUT.position + Vector2i(schuif, 0), M.KISTHOUT.size)
	Spul.hout(v, h, p.get("licht", false), 2)
	# het slot: van koper, boven het bord. Is de kist open, dan hangt het los opzij
	var s := Vector2(m.x, y1 - 1 - op) if not open else Vector2(m.x + 36, y1 + 9)
	v.slinger([[s.x - 4, s.y - 2], [s.x - 4, s.y - 7], [s.x, s.y - 9.5], [s.x + 4, s.y - 7], [s.x + 4, s.y - 2 if not open else s.y - 6]], 2.4, R.IJZER, 2)
	v.blok(s.x - 7, s.y - 4, s.x + 7, s.y + 7, R.KOPER, 3, {"rond": 2.5})
	v.ov(s.x, s.y + 0.5, 1.6, 1.6, R.KOPER, 8, {"lijn": false, "kant": false})
	v.st([[s.x, s.y + 1], [s.x, s.y + 4]], 1.4, R.KOPER, 8, {"lijn": false, "kant": false})
	if stand == "sleutel": Spul.sleutel_op(v, s + Vector2(0, 1), 0.0)
	v.omlijn(6)
	return v.plaat(M.KIST, Spul.licht)

## Een opgerold touw, schuin van voren: drie ringen op elkaar.
static func _rol(v: Vel, m: Vector2, s: float) -> void:
	for j in 3:
		var y := m.y - j * 4.6 * s
		v.ov(m.x, y, (17.0 - j) * s, 6.0 * s, R.RIET, func(x: int, yy: int) -> int: return 3 + (2 if posmod(x + yy * 2 + j * 2, 5) == 0 else 0))
	v.ov(m.x, m.y - 10.4 * s, 9.0 * s, 2.6 * s, R.RIET, 7, {"kant": false})

## Het touw los: rol = op de steiger, met een eind eraan; boeg = vast aan de knop van de boot, en het hangt slap in het water. Voetpunt: M.TOUW.
static func touw(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 330)
	var m := Vector2(M.TOUW)
	var streep := func(l: Array) -> void:
		var punten := Vel.vloeiend(l)
		v._vorm(Vel._kader(punten).grow(3.0), func(q: Vector2) -> bool: return Vel.tot_lijn(q, punten) <= 1.7, R.RIET, func(x: int, y: int) -> int: return 2 + (2 if posmod(x + y, 4) == 0 else 0), {"kant": false})
	if p.get("waar", "rol") == "rol":
		streep.call([[m.x + 14, m.y - 4], [m.x + 22, m.y - 1], [m.x + 30, m.y - 5], [m.x + 34, m.y - 3]])
		_rol(v, m - Vector2(0, 6), 1.0)
	else:
		var b := Vector2(M.DRIJFT) + Vector2(-61, -53)
		streep.call([[b.x, b.y], [b.x - 9, b.y + 12], [b.x - 7, b.y + 27], [b.x - 13, b.y + 40], [b.x - 22, b.y + 45]])
		v.slinger([[b.x - 3, b.y - 2], [b.x + 2, b.y - 5], [b.x + 5, b.y], [b.x + 1, b.y + 4], [b.x - 3, b.y + 1]], 2.6, R.RIET, 3)
	v.omlijn(6)
	return v.plaat(M.TOUW, Spul.licht)

## In 27 ligt er een zeil overheen. rammel: 0 stil, 1 en 2 er beweegt iets onder.
static func onder_doek(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 330)
	var m := Vector2(M.KISTDOEK)
	var k: int = p.get("rammel", 0)
	var bult := Vector2([0, -9, 8][k], [0, -5, -4][k])
	var l := [[m.x - 32, m.y], [m.x - 29, m.y - 16], [m.x - 27, m.y - 36], [m.x - 19, m.y - 43], [m.x + bult.x, m.y - 46 + bult.y], [m.x + 19, m.y - 43], [m.x + 27, m.y - 36], [m.x + 29, m.y - 16], [m.x + 32, m.y]]
	var rond := Vel.vloeiend(l)
	v.vh(rond, R.BLAUW, func(x: int, y: int) -> int:
		var u := (x - m.x) / 30.0
		var plooi := sin(u * 9.0 + 0.6 * sin(y * 0.2)) * clampf((y - m.y + 36.0) / 22.0, 0.0, 1.0)
		return 4 + (1 if plooi > 0.5 else 0) - (1 if plooi < -0.6 else 0) + (1 if u < -0.6 else 0) - (1 if y < m.y - 39 else 0))
	v.st([[m.x - 28, m.y - 14], [m.x - 10, m.y - 11], [m.x + 10, m.y - 11], [m.x + 28, m.y - 14]], 2.6, R.RIET, 3)
	v.ov(m.x, m.y - 11, 4, 3, R.RIET, 2)
	for q: Array in [[-5, -3], [5, -2]]: v.st([[m.x, m.y - 10], [m.x + q[0], m.y + q[1]]], 2.0, R.RIET, 3)
	v.omlijn(6)
	return v.plaat(M.KISTDOEK, Spul.licht)

static func lijn(_p := {}) -> Art.Plaat:
	var m := Vector2(M.LIJN)
	var img := Image.create_empty(140, 50, false, Image.FORMAT_RGBA8)
	for i in 700:
		var h := TAU * i / 700.0
		var q := Vector2(70, 25) + Vector2(cos(h) * (56.0 + sin(h * 5.0) * 1.2), sin(h) * (17.0 + sin(h * 3.0 + 1.0) * 0.8))
		for d: Vector2i in [Vector2i.ZERO, Vector2i.DOWN]:
			var w := Vector2i(q) + d
			if Ruis.punt(w.x, w.y, 5) > 0.22: img.set_pixel(w.x, w.y, Color("#FFFDF6", 0.92 if Ruis.punt(w.x, w.y, 6) > 0.3 else 0.6))
	return Art.Plaat.new(img, int(m.x) - 70 - M.LIJN.x, int(m.y) - 25 - M.LIJN.y)
