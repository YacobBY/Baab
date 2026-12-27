# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er op de rots los staat en ligt. Voetpunt van alles: midden onder, waar het de grond raakt; bij het zeewier de haak, en bij het touw waar Nabil het vasthoudt.
##   mand({"touw": false})          de lege mand van Nabil, zo groot als een bad (die van kern/dieren/wachter@mand.gd). touw: aan zijn touw, klaar om omhoog te gaan
##   touw()                         van daar recht omhoog, tot ver boven het beeld
##   lampje({"beeld": 0, "bel": false})     het lampje van de wachter: een kleine lamp met een wiel vol ruitjes. bel: met het gouden belletje van hoofdstukje 21
##   walvis({"beeld": 0, "blaast": 0})      een stuk van zijn rug, met het gat waar hij door ademt
##   plas({"krab": "rust"})         met de krab erin: rust, knipA, knipB, loopA; "" = zonder
##   zeewier({"stand": "hangt0"})   hangt0, hangt1, valt0 tot 2, en dan ligt het op de steen: ligt. De haak zit in de muur (achter.gd)
##   wierhoop({"plat": 0})          een hoop zo groot als een bed (35); plat: er viel net iemand in
##   treebord({"licht": false})     een bordje aan een paaltje bij de onderste tree
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Kade := preload("res://plekken/kade/modellen.gd")
const Dier := preload("res://kern/dier.gd")
const M := preload("res://plekken/rots/maten.gd")
const R := preload("res://plekken/rots/rijen.gd")

static func licht(_x: int, _y: int) -> float: return 0.0

static var _mand = null
static func mand(p := {}) -> Art.Plaat:
	if _mand == null: _mand = Dier.laad("wachter@mand")
	var pl: Art.Plaat = _mand.plaat("leeg", 0)
	if p.get("touw", false): return pl
	var hoog := 30                                              # alleen de mand zelf, met het touw in een rolletje over de rand
	var af := -hoog - pl.dy
	var img := pl.img.get_region(Rect2i(0, af, pl.img.get_width(), pl.img.get_height() - af))
	var b := img.get_width()
	for y in 10: for x in b:                                     # wat er van de drie touwen boven de rand uitsteekt is weg
		if img.get_pixel(x, y).a > 0.0 and y < 5 + int(5.0 * absf(x - b * 0.5) / (b * 0.5)) and absf(x - b * 0.5) < b * 0.5 - 8: img.set_pixel(x, y, Color(0, 0, 0, 0))
	var v := Vel.new(80, 60)
	for i in 3: v.slinger([[52, 22 + i], [58 + i, 20], [63 + i, 26], [61 + i, 36], [56 + i, 36], [55 + i, 28]], 2.4, R.RIET, 2 + i, {"lijn": i == 0})
	v.omlijn(6)
	var rol := v.plaat(Vector2i(40, 50), licht)
	return _samen(Art.Plaat.new(img, pl.dx, -hoog), rol)

## Twee platen met hetzelfde voetpunt op elkaar.
static func _samen(a: Art.Plaat, c: Art.Plaat) -> Art.Plaat:
	var r := Rect2i(a.dx, a.dy, a.img.get_width(), a.img.get_height()).merge(Rect2i(c.dx, c.dy, c.img.get_width(), c.img.get_height()))
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for q: Art.Plaat in [a, c]:
		var bron := q.img.duplicate() as Image
		bron.convert(Image.FORMAT_RGBA8)
		img.blend_rect(bron, Rect2i(Vector2i.ZERO, bron.get_size()), Vector2i(q.dx, q.dy) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

const TOUW := [Color("#F3DCA6"), Color("#E3C084"), Color("#A97C46"), Color("#7A5636")]
static func touw(_p := {}) -> Art.Plaat:
	var hoog := M.TOUW.y + 120
	var img := Image.create_empty(5, hoog, false, Image.FORMAT_RGBA8)
	for y in hoog: for x in 5:
		var streng := posmod(y + x, 5)
		img.set_pixel(x, y, TOUW[3] if x in [0, 4] else TOUW[2] if streng == 0 else TOUW[0] if streng == 2 and x == 3 else TOUW[1])
	return Art.Plaat.new(img, -2, -hoog)

static func lampje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new(40, 50)
	var o := Vector2(20, 44)
	v.vh([[o.x - 6, o.y], [o.x + 6, o.y], [o.x + 4, o.y - 4], [o.x - 4, o.y - 4]], R.OKER, 4)
	v.blok(o.x - 7, o.y - 20, o.x + 7, o.y - 4, R.OKER, 5, {"rond": 2.0})
	for y in range(int(o.y) - 18, int(o.y) - 9): for x in range(int(o.x) - 5, int(o.x) + 5): v.kleur(x, y, Palet.LICHT if Vector2(x - o.x + 0.5, y - o.y + 13).length() < 3.4 + k * 0.7 else Palet.LICHT_D)
	for i in 8:                                                  # het wiel met de ruitjes: een regenboogje om de voet
		var kl := Color.from_hsv(fposmod(0.105 + i / 8.0, 1.0), 0.52, 0.96)
		var x := int(o.x) - 8 + i * 2
		for y in range(int(o.y) - 8, int(o.y) - 4): v.kleur(x, y, kl)
		for y in range(int(o.y) - 8, int(o.y) - 4): v.kleur(x + 1, y, kl.darkened(0.12))
	v.vh([[o.x - 7, o.y - 20], [o.x + 7, o.y - 20], [o.x + 2, o.y - 25], [o.x - 2, o.y - 25]], R.OKER, 3)
	for i in 9:                                                  # het hengsel
		var a := PI + PI * i / 8.0
		v.zet(int(o.x + cos(a) * 4.0), int(o.y - 25 + sin(a) * 5.0), R.OKER, 5)
	if p.get("bel", false):
		v.ov(o.x + 9, o.y - 17, 3.4, 3.4, R.OKER, 1)
		v.kleur(int(o.x) + 9, int(o.y) - 15, Color("#7A5636"))
	v.omlijn(8)
	return v.plaat(Vector2i(o), licht)

static func walvis(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var blaast: int = p.get("blaast", 0)
	var v := Vel.new(140, 150)
	var o := Vector2i(70, 130)
	var zak := k
	for y in range(o.y - 60, o.y + 1): for x in range(o.x - 44, o.x + 13):      # wat rechts van x 270 valt zie je toch niet
		var q := Vector2(x + 0.5 - o.x - 8, y + 0.5 - o.y - zak) / Vector2(46.0, 56.0)
		if q.length() > 1.0: continue
		var af := (q - Vector2(-0.30, -0.62)).length()
		var t := 1.6 + af * 3.4 + (1.0 if y > o.y - 8 else 0.0)
		v.zet(x, y, R.WALVIS, clampi(Vel.trap(t, x, y), 0, 9))
	v.omlijn(7)
	for y in range(o.y + 1, o.y + 3): for x in range(o.x - 50, o.x + 13): v.wis(x, y)
	v.st([[o.x - 9, o.y - 51 + zak], [o.x - 2, o.y - 53 + zak]], 2.6, R.WALVIS, 8, {"lijn": false})      # het gat waar hij door ademt
	for q: Array in [[-20, -34, 2.6], [-26, -24, 1.8], [-13, -28, 1.6], [2, -38, 2.2]]: v.ov(o.x + q[0], o.y + q[1] + zak, q[2], q[2] * 0.7, R.WALVIS, 1, {"lijn": false, "kant": false})
	for x in range(o.x - 44, o.x + 13):                          # schuim langs hem
		var op := roundi(1.2 * sin(x * 0.31 + k * 2.0))
		if x > o.x - 41 + absi(op): for y in 2: v.kleur(x, o.y - 1 + op + y, Color("#FFFFFA") if y == 0 else Color("#DDEFF2"))
	if blaast > 0:
		var h: float = [0.0, 14.0, 26.0, 34.0][blaast]
		var c := Vector2(o.x - 5, o.y - 55)
		if blaast < 3: v.st([[c.x, c.y], [c.x, c.y - h * 0.7]], 4.0, R.MISTWATER, 1, {"lijn": false})
		for i in 4 + blaast * 2:
			var a := (i / float(3 + blaast * 2) - 0.5) * 2.0
			v.ov(c.x + a * h * 0.55, c.y - h * (1.0 - 0.30 * a * a) + (4.0 if blaast == 3 else 0.0), 3.2 + (i % 3), 3.0 + (i % 2), R.MISTWATER, 0, {"lijn": false})
	return v.plaat(o, licht)

static func plas(p := {}) -> Art.Plaat:
	var v := Vel.new(80, 60)
	var o := Vector2i(40, 40)
	v.ov(o.x, o.y - 8, 26, 10.5, R.NAT, 6, {"lijn": false, "kant": false})
	for y in range(o.y - 18, o.y + 3): for x in range(o.x - 25, o.x + 25):
		var r := ((Vector2(x + 0.5 - o.x, y + 0.5 - o.y + 8) + Vector2(1.6 * sin(y * 0.6), 0)) / Vector2(23.5, 8.6)).length()
		if r < 1.0: v.kleur(x, y, R.MISTWATER[1 if Ruis.punt((x + y * 5) / 8, y, 6) > 0.8 else 4 if r > 0.86 else 3 if y < o.y - 9 else 2])
	for q: Array in [[-23, -12, 5, 4], [-14, -17, 6, 4], [21, -14, 6, 5], [24, -5, 5, 4], [-24, -4, 4, 3]]: v.ov(o.x + q[0], o.y + q[1], q[2], q[3], R.ROTS, 2, {"bol": true})
	v.slinger([[o.x + 10, o.y - 2], [o.x + 15, o.y - 5], [o.x + 20, o.y + 1]], 2.6, R.WIER, 3)
	var pl := v.plaat(o, licht)
	var doet := str(p.get("krab", "rust"))
	if doet == "": return pl
	var k: Art.Plaat = Kade.krab({"doet": doet})
	return _samen(pl, Art.Plaat.new(k.img, k.dx - 1, k.dy - 5))

static func _pluk(v: Vel, x: float, y: float, lang: float, n: int, zwaai: float) -> void:
	for i in n:
		var u := (i + 0.5) / n - 0.5
		var l := lang * (1.0 - 0.6 * absf(u)) * (0.85 + 0.15 * (i % 2))
		v.slinger([[x + u * 6, y], [x + u * 15 + zwaai, y + l * 0.45], [x + u * 17 - zwaai * 0.5, y + l * 0.8], [x + u * 15 + zwaai, y + l]], 3.4, R.WIER, 2 + (i * 5) % 4, {"lijn": i % 2 == 0})
		v.ov(x + u * 16 + zwaai, y + l * 0.5, 2.0, 2.0, R.WIER, 1, {"lijn": false})

static func zeewier(p := {}) -> Art.Plaat:
	var stand := str(p.get("stand", "hangt0"))
	var v := Vel.new(80, 100)
	var o := Vector2i(40, 20)
	match stand:
		"hangt0", "hangt1": _pluk(v, o.x, o.y, 30.0, 6, 0.0 if stand == "hangt0" else 1.8)
		"valt0": _pluk(v, o.x, o.y + 8, 28.0, 6, -1.4)
		"valt1": _pluk(v, o.x, o.y + 20, 20.0, 6, 1.6)
		_:
			for i in 9:
				var u := (i + 0.5) / 9.0 - 0.5
				v.ov(o.x + u * 30, o.y + 35 - 5.0 * (1.0 - 4.0 * u * u) + (2.0 if stand == "valt2" else 0.0) * (i % 2), 4.6, 3.6, R.WIER, 2 + (i * 5) % 4, {"lijn": i % 2 == 0})
			if stand == "valt2": for i in 6: v.kleur(o.x - 20 + i * 8, o.y + 24 - (i % 3) * 3, Color("#FFFFFA"))
	v.omlijn(7)
	return v.plaat(o, licht)

static func wierhoop(p := {}) -> Art.Plaat:
	var plat: int = p.get("plat", 0)
	var v := Vel.new(140, 70)
	var o := Vector2i(70, 58)
	v.ov(o.x, o.y - 2, 50, 5, R.NAT, 7, {"lijn": false, "kant": false})
	for rij in 4: for i in 14 - rij * 2:
		var u := (i + 0.5) / (14 - rij * 2) - 0.5
		var h := (rij * 7.0) * (1.0 - 0.36 * plat) * (1.0 - 1.4 * u * u)
		var x := o.x + u * (94 - rij * 14 + plat * 8)
		v.ov(x, o.y - 5 - h, 7.0, 4.8, R.WIER, 2 + (i * 7 + rij * 3) % 4, {"lijn": (i + rij) % 2 == 0})
		if (i + rij) % 3 == 0: v.ov(x + 2, o.y - 7 - h, 2.0, 2.0, R.WIER, 0, {"lijn": false})
	for i in 7: v.slinger([[o.x - 42 + i * 14, o.y - 9], [o.x - 38 + i * 14, o.y - 15 + (i % 2) * 4], [o.x - 32 + i * 14, o.y - 10], [o.x - 30 + i * 14, o.y - 3]], 2.8, R.WIER, 1 + i % 3)
	v.omlijn(7)
	return v.plaat(o, licht)

const TREEHOUT := Rect2i(-23, -49, 46, 32)      ## het lege hout, vanaf het voetpunt
static func treebord(p := {}) -> Art.Plaat:
	var v := Vel.new(90, 80)
	var o := Vector2i(45, 70)
	var h := TREEHOUT
	for x: int in [-13, 10]: v.blok(o.x + x, o.y - 18, o.x + x + 4, o.y, R.HOUT, 4)
	v.blok(o.x + h.position.x - 5, o.y + h.position.y - 5, o.x + h.end.x + 5, o.y + h.end.y + 5, R.OKER if p.get("licht", false) else R.HOUT, 1 if p.get("licht", false) else 2, {"rond": 3.0})
	v.omlijn(7)
	for y in range(h.position.y, h.end.y): for x in range(h.position.x, h.end.x): v.kleur(o.x + x, o.y + y, R.BORD[5])
	return v.plaat(o, licht)
