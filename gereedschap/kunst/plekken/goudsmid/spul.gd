# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er op de grond ligt en in het water beweegt: het gat van de goudsmid met zijn zand en zijn kleedje, het hoopje met de roze neus, het potje gouden verf, wat er van de tafel rolt, de twee helften
## van het bordje, de krab, Dana met de gouden bal, en een blauwe pet. Voetpunten: maten.gd.
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Dak := preload("res://plekken/dak/spullen.gd")
const Dolfijn := preload("res://beeld1/dolfijn.gd")
const Klein := preload("res://kern/klein/beestjes.gd")
const Figuren := preload("res://onderdelen/figuren11.gd")
const Achter := preload("res://plekken/goudsmid/achter.gd")
const Winkel := preload("res://plekken/goudsmid/winkel.gd")
const M := preload("res://plekken/goudsmid/maten.gd")
const R := preload("res://plekken/goudsmid/rijen.gd")
const STEEN: Array = [Color("#4A3B4C"), Color("#3E3142"), Color("#332838"), Color("#2A212F"), Color("#221A27"), Color("#1B151F"), Color("#17121B"), Color("#130F17"), Color("#100C13"), Color("#0D0A10")]

static func licht(_x: int, _y: int) -> float: return 1.0

# ------------------------------------------------------------------ het gat

## stand: 0 tot 2, het zand komt omhoog · "open", een gat met een rand van zand · "kleed", hij schoof het dicht en legde er een kleedje over. Voetpunt: M.GAT.
static func gat(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var m := Vector2(M.GAT)
	var stand := str(p.get("stand", "open"))
	if stand == "kleed":
		v.ov(m.x, m.y + 1, 32, 9.5, R.TEAL, 2)
		for q: Array in [[27.0, 7.8, R.WIT, 2], [25.0, 7.0, R.FLUWEEL, 3], [13.0, 3.8, R.OKER, 2], [11.0, 3.0, R.FLUWEEL, 3]]: v.ov(m.x, m.y + 1, q[0], q[1], q[2], q[3], {"lijn": false})
		v.omlijn(6)
		return v.plaat(M.GAT, licht)
	if stand != "open":
		var k := int(stand)
		Achter.hoop(v, m + Vector2(0, 4), [10.0, 16.0, 22.0][k], 7 + k, [0.4, 0.5, 0.55][k])
		v.omlijn(5)
		return v.plaat(M.GAT, licht)
	_ring(v, m)
	v.omlijn(4)
	return v.plaat(M.GAT, licht)

## Het zand om het gat heen: hobbelig, met kluiten.
static func _ring(v: Vel, m: Vector2) -> void:
	v._vorm(Rect2(m.x - 32, m.y - 13, 64, 28), func(q: Vector2) -> bool:
		var u := (q - m) / Vector2(25.0, 7.6)
		var h := u.angle()
		return u.length() < 1.0 + 0.13 * sin(h * 5.0 + 1.0) + 0.10 * sin(h * 9.0) and Vector2((q.x - m.x) / 19.5, (q.y - m.y + 0.6) / 4.9).length() > 1.0, R.OPGEGRAVEN, func(x: int, y: int) -> int: return 1 + (1 if Ruis.punt(floori(x / 2.0), floori(y / 2.0), 4) < 0.3 else 0) + (1 if y > m.y + 5 or y < m.y - 5 else 0), {"kant": false, "lijn": false})
	v._vorm(Rect2(m.x - 21, m.y - 7, 42, 13), func(q: Vector2) -> bool: return Vector2((q.x - m.x) / 19.5, (q.y - m.y + 0.6) / 4.9).length() <= 1.0, STEEN, func(_x: int, y: int) -> int: return 1 if y > m.y else 3, {"kant": false, "lijn": false})
	for i in 5:                                                # losse kluiten ernaast
		var h: float = [0.15, 0.9, 2.1, 2.9, 3.6][i]
		var q := m + Vector2(cos(h) * 30.0, sin(h) * 9.0)
		v.ov(q.x, q.y, 1.8, 1.3, R.OPGEGRAVEN, 2, {"lijn": false})

## Een hoopje zand. neus: hoe ver zijn roze neus eruit steekt, 0 tot 2; bril: met een randje van zijn brilletje erbij. Voetpunt: midden onder.
static func hoopje(p := {}) -> Art.Plaat:
	var v := Vel.new(80, 60)
	var m := Vector2(40, 48)
	var neus: int = p.get("neus", 0)
	if neus > 0:
		var y := m.y - 13.0 - neus * 7.0
		v.ov(m.x, y + 7, 9.0, 9.0, R.VACHT, 2, {"bol": true})
		if neus > 1: for k: int in [-1, 1]:                     # de brillenglazen, vol zand
			v.ov(m.x + k * 5.0, y + 2.5, 4.4, 4.2, R.OUDGOUD, 4)
			v.ov(m.x + k * 5.0, y + 2.5, 3.0, 2.9, R.OPGEGRAVEN, 1, {"lijn": false})
		v.ov(m.x, y + 7.5, 5.4, 4.2, R.VACHT, 1, {"lijn": false})
		v.ov(m.x, y + 5.4, 3.4, 2.7, R.NEUS, 1, {"bol": true})
		for k: int in [-1, 1]: v.st([[m.x + k * 5, y + 8], [m.x + k * 11, y + 7]], 0.9, R.PAPIER, 3, {"lijn": false, "kant": false})
	Achter.hoop(v, m, 17.0 + p.get("breed", 0), 11, 0.6)
	if neus > 0: for k: int in [-1, 1]: v.ov(m.x + k * 9, m.y - 9, 3.6, 2.6, R.NEUS, 2, {"bol": true})      # en twee roze graafpootjes op de rand
	v.omlijn(5)
	return v.plaat(Vector2i(m), licht)

## Een klein potje gouden verf, met een kwastje erop. Voetpunt: midden onder.
static func potje(p := {}) -> Art.Plaat:
	var v := Vel.new(60, 60)
	var m := Vector2(30, 48)
	v.blok(m.x - 9, m.y - 15, m.x + 9, m.y, R.PAPIER, func(x: int, _y: int) -> int: return 3 if x < m.x - 4 else 1, {"rond": 3.0})
	v.blok(m.x - 7, m.y - 10, m.x + 7, m.y - 3, R.OUDGOUD, 2, {"lijn": false})
	v.ov(m.x, m.y - 15, 9.4, 3.2, R.OUDGOUD, 1)
	v.vh([[m.x + 4, m.y - 13], [m.x + 8, m.y - 12], [m.x + 7.4, m.y - 6], [m.x + 5, m.y - 7]], R.OUDGOUD, 1)      # een druppel over de rand
	v.omlijn(6)
	Winkel._glim(v, p.get("stand", ""), [[int(m.x) - 7, int(m.y) - 20, 3], [int(m.x) + 10, int(m.y) - 15, 2]])
	return v.plaat(Vector2i(m), licht)

# ------------------------------------------------------------------ wat er rolt

## Een gouden lepel. draai: 0 tot 3, in kwart slagen; 0 ligt plat. Voetpunt: midden onder.
static func lepel(p := {}) -> Art.Plaat:
	var v := Vel.new(40, 40)
	var m := Vector2(20, 22)
	var h: float = p.get("draai", 0) * PI / 4.0
	var a := m + Vector2(-9, 1).rotated(h)
	var z := m + Vector2(7, 0).rotated(h)
	v.st([[a.x, a.y], [z.x, z.y]], 2.0, R.OUDGOUD, 2)
	v.ov(z.x, z.y, 4.6, 3.6, R.OUDGOUD, 2, {"bol": true})
	v.zet(int(z.x), int(z.y), R.OUDGOUD, 4)
	v.omlijn(6)
	return v.plaat(Vector2i(20, 26), licht)

## De gouden bal, zoals hij rolt en vliegt. draai: 0 tot 3. Voetpunt: midden onder.
static func rolbal(p := {}) -> Art.Plaat:
	var v := Vel.new(40, 40)
	Winkel._bol(v, Vector2(20, 20), 8.0, p.get("draai", 0))
	v.omlijn(6)
	return v.plaat(Vector2i(20, 28), licht)

# ------------------------------------------------------------------ de twee helften van het bordje

## links en rechts: welke helft er ligt. open: zoveel pixels ligt elke helft van de scheur af. Voetpunt: M.WAT.
static func watbord(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var open: int = p.get("open", 0)
	var h := M.WATHOUT
	var kant := []                                             # de scheur, van boven naar beneden: allebei de helften hebben dezelfde
	for i in 9: kant.append(Vector2(M.SCHEUR + [0, 2.4, -1.6, 1.8, -2.4, 0.6, -1.4, 2.2, 0][i], h.position.y - 4 + i * (h.size.y + 8) / 8.0))
	for wie: String in ["links", "rechts"]:
		if not p.get(wie, true): continue
		var schuif := Vector2(-open if wie == "links" else open, 0)
		var om := func(rand: float) -> Array:
			var l: Array = kant.map(func(q: Vector2) -> Array: return [clampf(q.x, 0, 270) + schuif.x, clampf(q.y, h.position.y - rand, h.end.y + rand)])
			var x := (h.position.x - rand if wie == "links" else h.end.x + rand) + schuif.x
			return l + [[x, h.end.y + rand], [x, h.position.y - rand]]
		v.vh(om.call(4.0), R.HOUT, func(x: int, y: int) -> int: return Winkel._nerf(x, y, 2, 11))
		var in_ := PackedVector2Array(om.call(0.0).map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])))
		for y in range(h.position.y, h.end.y): for x in range(0, 90): if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), in_): v.kleur(x, y, Dak.BORD)
	v.omlijn(6)
	if p.get("licht", false):                                  # een smal randje licht om het hout
		for x in range(h.position.x - 1, h.end.x + 1): for y: int in [h.position.y - 1, h.end.y]: v.kleur(x, y, Color("#FFE08A"))
		for y in range(h.position.y, h.end.y): for x: int in [h.position.x - 1, h.end.x]: v.kleur(x, y, Color("#FFE08A"))
	return v.plaat(M.WAT, licht)

## De krab van de markt (onderdelen/figuren11.gd tekent hem ook los). bordje: hij steekt de helft van zijn mand omhoog. doet: rust, knipA, knipB. Voetpunt: M.KRAB.
static func krab(p := {}) -> Art.Plaat:
	var k := Klein.new()
	k.naam = "krab"
	k.groot = 0.85
	var pl: Art.Plaat = k.plaat(str(p.get("doet", "rust")), 3)
	return Figuren._stapel([Figuren._bordje(Vector2i(-1, -13)), pl]) if p.get("bordje", false) else pl

# ------------------------------------------------------------------ Dana

## vangt: haar kleine sprong, met de gouden bal op haar neus. beeld: 0 tot 5
static func dana_vangt(p := {}) -> Art.Plaat:
	var i: int = p.get("beeld", 0)
	var pl := Dolfijn.springt({"beeld": i, "maat": p.get("maat", 1.0)})
	var v := Vel.new(120, 100)
	var bal: Vector2 = [Vector2(12, -34), Vector2(6, -30), Vector2(-6, -27), Vector2(-15, -20), Vector2(-20, -14), Vector2(-22, -30)][i]
	Winkel._bol(v, Vector2(60, 70) + bal * float(p.get("maat", 1.0)), 5.0, i % 4)
	v.omlijn(6)
	var b := v.plaat(Vector2i(60, 70), licht)
	var img := Image.create_empty(120, 100, false, Image.FORMAT_RGBA8)
	for q: Art.Plaat in [pl, b]: img.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), Vector2i(60 + q.dx, 70 + q.dy))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - 60, r.position.y - 70)

## De bal boven haar neus, waar het lichtje van Dhaal komt. licht: hij straalt. Voetpunt: zijn midden.
static func danabal(p := {}) -> Art.Plaat:
	var v := Vel.new(60, 60)
	var m := Vector2(30, 30)
	Winkel._bol(v, m, 6.4)
	v.omlijn(6)
	var k: int = p.get("licht", 0)
	if k > 0: for i in 8:
		var h := i * TAU / 8.0 + (0.2 if k == 2 else 0.0)
		for j in range(10, 14 + (i + k) % 2 * 2):
			var q := m + Vector2(cos(h), sin(h)) * j
			v.kleur(int(q.x), int(q.y), Color("#FFF3BE"))
	return v.plaat(Vector2i(m), licht)

## Een blauwe pet die over de daken waait. draai: 0 of 1. Voetpunt: zijn midden.
static func pet(p := {}) -> Art.Plaat:
	var v := Vel.new(50, 40)
	var m := Vector2(25, 20)
	var h: float = [-0.25, 0.3][p.get("draai", 0)]
	var om := func(l: Array) -> Array: return l.map(func(q: Array) -> Array:
		var w := m + Vector2(q[0], q[1]).rotated(h)
		return [w.x, w.y])
	v.vh(om.call([[-10, 2], [-12, -4], [-7, -8], [4, -9], [11, -6], [10, 2]]), R.BLAUW, func(_x: int, y: int) -> int: return 2 if y < m.y - 3 else 3)
	v.vh(om.call([[-10, 1], [10, 1], [10, 4], [-10, 4]]), R.BLAUW, 5)
	v.vh(om.call([[-10, 3], [2, 3], [-6, 7], [-16, 7]]), R.BLAUW, 6)
	v.omlijn(7)
	return v.plaat(Vector2i(m), licht)

## Helemaal vooraan in de hoek: een kist met spullen die nog gepoetst moeten worden. Op een korte telefoon en een tablet ligt daar de balk.
static func kist(_p := {}) -> Art.Plaat:
	var v := Vel.new(100, 80)
	v.ov(34, 30, 13, 13, R.OUDGOUD, 3, {"bol": true})
	v.st([[58, 34], [70, 10]], 3.0, R.OUDGOUD, 3)
	v.ov(71, 9, 5, 6, R.OUDGOUD, 2, {"bol": true})
	v.vh([[8, 34], [80, 34], [78, 72], [10, 72]], R.HOUT, func(x: int, y: int) -> int: return 5 if posmod(y - 34, 13) == 12 else Winkel._nerf(x, y, 2, 17))
	v.blok(8, 32, 80, 37, R.HOUT, 1)
	v.omlijn(6)
	return v.plaat(Vector2i(44, 72), licht)
