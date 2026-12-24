# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De strook langs de muur: het lage witte hekje, de stokjes met hun lege bordje, en jouw glas thee.
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Dakspullen := preload("res://plekken/dak/spullen.gd")
const R := preload("res://plekken/tuin/rijen.gd")
const Licht := preload("res://plekken/tuin/licht.gd")
const Maat := preload("res://plekken/tuin/maten.gd")

static func hekje(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 220)
	var y := Maat.HEK.y
	for q: Array in [[y - 12, 0], [y - 6, 1]]: v.blok(66, q[0], 222, q[0] + 2.6, R.WIT, 3 + q[1], {"lijn": false})
	for i in 23:
		var x := 69.0 + i * 6.8
		var scheef := (Ruis.punt(i, 1, 61) - 0.5) * 1.0
		var hoog := 13.0 + roundf(Ruis.punt(i, 2, 61) * 1.4)
		v.vh([[x - 1.9, y], [x - 1.9 + scheef, y - hoog + 2.0], [x + scheef, y - hoog], [x + 1.9 + scheef, y - hoog + 2.0], [x + 1.9, y]], R.WIT, 1, {"lijn": false})
	for x: int in [67, 220]:                                                  # de twee palen aan het eind: daar staat het glas op, of zit het kleintje
		v.blok(x - 3, y - 14, x + 3, y + 1, R.WIT, 1)
		v.blok(x - 4, y - 16, x + 4, y - 13, R.WIT, 0)
	v.omlijn(6)
	return v.plaat(Maat.HEK, Licht.op)

## Een stokje van 42 hoog, met links een leeg bordje eraan. Voetpunt: waar het stokje in de aarde staat. los: met een hoopje aarde eronder.
static func stok(p := {}) -> Art.Plaat:
	var t := Penseel.new(40, 70)
	t.schuif = Vector2(30, 48)
	if p.get("los", false):
		t.ov(-8, 17, 18, 4.4, R.AARDE, {"toon": 4})
		t.ov(-7, 16, 13, 2.8, R.AARDE, {"toon": 3, "lijn": false})
	t.bk(-1, -42, 1, 17, R.HOUT, {"toon": 4})
	t.bk(0, -42, 1, 17, R.HOUT, {"toon": 2, "op": true, "glad": true})
	for y: int in [-33, -20, -8]: t.bk(-1, y, 1, y + 1, R.HOUT, {"toon": 6, "op": true, "glad": true})      # de knopen van een stuk bamboe
	t.vh([[-21, 2.2], [1.4, 1.4], [2.4, 3.4], [2.2, 15], [-21, 15.6], [-21.8, 13]], R.HOUT, {"toon": 2})
	t.bk(-20, 3, 0, 14, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(-19, 4, 0, 14, [Dakspullen.BORD], {"lijn": false, "glad": true})
	return Licht.plaat(t.klaar(), Vector2i(30, 48))

## Een glaasje thee met munt, van dezelfde soort als op het dak. leeg: alleen het blaadje ligt er nog in. damp: 1 tot 3, een sliertje dat opstijgt.
static func glas(p := {}) -> Art.Plaat:
	var t := Penseel.new(24, 40)
	t.schuif = Vector2(12, 37)
	thee(t, 0.0, 0.0, not p.get("leeg", false))
	var img := t.klaar()
	var k: int = p.get("damp", 0)
	if k > 0: for i in 6:
		var y := 37 - 18 - k * 3 - i
		var x := 12 + roundi(1.6 * sin((y + k * 3) * 0.8))
		if i < 7 - k: for q: Vector2i in [Vector2i(x, y), Vector2i(x + 1, y)]: img.set_pixelv(q, Color(R.WIT[0], [0.7, 0.55, 0.35][k - 1]))
	return Licht.plaat(img, Vector2i(12, 37))

static func thee(t: Penseel, x: float, y: float, vol: bool) -> void:
	const THEE := [Color("#FFE3A0"), Color("#F9C267"), Color("#E99C4A"), Color("#CF7A3C")]
	t.vh([[x - 4.4, y - 14], [x + 4.4, y - 14], [x + 3.2, y], [x - 3.2, y]], R.ZEE, {"toon": 1})
	if vol:
		t.vh([[x - 3.6, y - 10.6], [x + 3.6, y - 10.6], [x + 2.6, y - 1], [x - 2.6, y - 1]], THEE, {"toon": 2, "lijn": false, "glad": true})
		t.vh([[x + 0.8, y - 10.6], [x + 3.0, y - 10.6], [x + 2.2, y - 2], [x + 0.6, y - 2]], THEE, {"toon": 1, "lijn": false, "glad": true})
		t.ov(x - 1.0, y - 14.4, 2.8, 1.6, R.GROEN, {"toon": 4, "hoek": -24})
		t.ov(x + 1.6, y - 15.0, 2.4, 1.4, R.GROEN, {"toon": 3, "hoek": 28})
	else:
		t.vh([[x - 2.9, y - 3.6], [x + 2.9, y - 3.6], [x + 2.6, y - 1], [x - 2.6, y - 1]], THEE, {"toon": 2, "lijn": false, "glad": true})
		t.ov(x + 0.4, y - 3.4, 2.2, 1.2, R.GROEN, {"toon": 4, "lijn": false})
		t.st([[x + 2.6, y - 11], [x + 2.0, y - 6]], 1.0, [R.ZEE[0]], {"lijn": false, "glad": true})
