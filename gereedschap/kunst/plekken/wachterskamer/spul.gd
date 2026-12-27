# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de kamer van de wachter staat en hangt. Alles staat op het doek waar het op de plek ook staat (maten.gd). Een bord is leeg hout: het spel tekent er de letters op. licht: het geeft licht.
##   plank({"stof": 0})             met een rond plekje zonder stof, en zijn bord eronder. stof 1 en 2: het stof dwarrelt op
##   snoepdoos({"stand": "dicht"})  dicht · kier (het deksel wipt) · open: vol snoep      snoepje({"kleur": 0})   0 tot 4
##   brillendoos({"stand": "dicht", "hoek": 0.0})    aan zijn haakje; dicht · open: er ligt een bosje stof in · pof: het stof vliegt eruit
##   trommel({"stand": "kruk"})     kruk: alleen het krukje met zijn bord · rust tokA tokB drup lichtje: de trommel van dieren/trommel.gd erop
##   dienblad({"drup": 0})          een theeglas op een dienblad; drup 1 tot 3: er valt een druppel in
##   kussen({"stand": ""})          bobbelig · plat (Baba ploft erop) · glijdt · doos: het kleed ligt ernaast, en je ziet de snoepdoos · kleed: alleen het kleed
##   mand({})                       de lege mand      slak({"stand": "zit"})   Sabir, zoals hij gewoon zit · zit_in2: ingetrokken      zafirbord({})   een bordje op een pootje
##   lichtje({"stand": "gaapt"})    de twee lichtjes van Jaa: gaapt (ze hangen nog) · 0 en 1: opgerold in het stof, en ze ademen
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const Kamer := preload("res://plekken/wachterskamer/kamer.gd")
const M := preload("res://plekken/wachterskamer/maten.gd")
const R := preload("res://plekken/wachterskamer/rijen.gd")
const SNOEP := [[Color("#F0697A"), Color("#FFB3BA")], [Color("#F2B33C"), Color("#FFE39A")], [Color("#58B8A8"), Color("#B6EADD")], [Color("#8C7BD0"), Color("#CFC5F6")], [Color("#EE8A4A"), Color("#FFCFA0")]]

static func licht(x: int, y: int) -> float: return Kamer.licht(x, y)
static func hel(_x: int, _y: int) -> float: return 0.0
static func nerf(x: int, y: int, toon: int, zaad: int) -> int:
	var n := Ruis.punt(floori((x + y * 5) / 13.0), y, zaad)
	return toon + (1 if n < 0.15 else -1 if n > 0.94 else 0)

## Een bord met leeg, donker hout erin.
static func bord(v: Vel, om: Rect2i, hout: Rect2i, rij: Array, aan: bool) -> void:
	v.blok(om.position.x, om.position.y, om.end.x, om.end.y, rij, func(x: int, y: int) -> int: return nerf(x, y, 3, 23), {"rond": 2.0})
	hol(v, hout, aan)
static func hol(v: Vel, hout: Rect2i, aan: bool) -> void:
	for y in range(hout.position.y - 1, hout.end.y + 1): for x in range(hout.position.x - 1, hout.end.x + 1):
		if hout.has_point(Vector2i(x, y)): v.kleur(x, y, Spullen.BORD)
		elif aan: v.kleur(x, y, R.RAND)
		else: v.zet(x, y, R.HOUT, 6)

# ------------------------------------------------------------------ aan de wand

static func plank(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 220)
	var k := M.PLANK
	for x: int in [k.position.x + 9, k.end.x - 13]: v.vh([[x, k.end.y], [x + 4, k.end.y], [x + 4, k.end.y + 9], [x + 2, k.end.y + 9]], R.HOUT, 4)
	v.blok(k.position.x, k.position.y, k.end.x, k.end.y, R.HOUT, func(x: int, y: int) -> int: return nerf(x, y, 2, 4), {})
	# stof, met een rond plekje waar er niets ligt
	for x in range(k.position.x + 1, k.end.x - 1):
		var af := absf(x + 0.5 - M.PLEKJE.x)
		if af > 23.0: for i in 1 + Ruis.heel(x, 1, 5) % 2: v.kleur(x, k.position.y - i, Color("#D9CFC9") if i == 0 else Color("#EAE3DC"))
		elif af > 21.0: v.kleur(x, k.position.y, Color("#B59C90"))
		else: v.zet(x, k.position.y, R.HOUT, 0)
	bord(v, M.PLANKBORD, M.PLANKHOUT, R.RIET, p.get("licht", false))
	v.omlijn(6)
	var pl := v.plaat(Vector2i(k.get_center().x, M.PLANKBORD.end.y), licht)
	var stof: int = p.get("stof", 0)
	return pl if stof == 0 else _wolk(pl, [[-22, -47, 4], [21, -48, 5], [12, -50, 3]] if stof == 1 else [[-26, -55, 5], [25, -57, 5], [8, -60, 4], [-10, -58, 3]], 0.8 if stof == 1 else 0.45)

static func _wolk(pl: Art.Plaat, bollen: Array, sterk: float) -> Art.Plaat:
	var vak := Rect2i(pl.dx, pl.dy, pl.img.get_width(), pl.img.get_height())
	for b: Array in bollen: vak = vak.merge(Rect2i(b[0] - b[2] - 1, b[1] - b[2] - 1, b[2] * 2 + 2, b[2] * 2 + 2))
	var img := Image.create_empty(vak.size.x, vak.size.y, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx, pl.dy) - vak.position)
	for y in vak.size.y: for x in vak.size.x:
		var d := -9.0
		for b: Array in bollen: d = maxf(d, b[2] - (Vector2(x + 0.5, y + 0.5) + Vector2(vak.position) - Vector2(b[0], b[1])).length())
		if d > 1.5 or d > 0.0 and (x + y) % 2 == 0: img.set_pixel(x, y, Color(Color("#F1EAE4") if d > 2.5 else Color("#D3C8C6"), sterk))
	return Art.Plaat.new(img, vak.position.x, vak.position.y)

## De snoepdoos: rood met een gouden deksel. `nul` = midden onder.
static func _doos(v: Vel, nul: Vector2i, stand: String, aan: bool, met_hout := true) -> void:
	var s := M.SNOEP.size
	var x0 := nul.x - s.x / 2
	var x1 := x0 + s.x
	var y1 := nul.y
	var y0 := y1 - s.y + 7
	if stand == "open":
		v.blok(x0 - 1, y0 - 21, x1 + 1, y0 - 2, R.OKER, func(x: int, y: int) -> int: return 4 if y > y0 - 19 and y < y0 - 5 and x > x0 + 2 and x < x1 - 3 else 2, {"rond": 3.0})      # het deksel, van binnen
		var i := 0
		for q: Array in [[-23, 0], [-13, -3], [-2, -1], [9, -4], [20, -1], [-18, -6], [-7, -8], [4, -8], [15, -7]]:
			var k: Array = SNOEP[i % 5]
			v.ov(nul.x + q[0], y0 + 1 + q[1], 5.4, 5.0, [k[1], k[0], k[0].darkened(0.25), k[0].darkened(0.4)], 1, {"bol": true})
			i += 1
	v.blok(x0, y0, x1, y1, R.KORAAL, func(x: int, y: int) -> int: return 2 if posmod(x + y, 12) < 5 else 3, {"rond": 2.0})
	if stand != "open":
		var op := 6 if stand == "kier" else 0
		if op > 0: v.blok(x0 + 3, y0 - op, x1 - 3, y0 + 1, [R.HOUT[8]], 0, {"kant": false, "lijn": false})
		v.blok(x0 - 1, y0 - 7 - op, x1 + 1, y0 + 1 - op, R.OKER, 2, {"rond": 3.0})
		v.ov(nul.x, y0 - 8 - op, 4.0, 2.6, R.OKER, 1, {})
	if met_hout: hol(v, Rect2i(nul.x - M.SNOEPHOUT.size.x / 2, y1 - M.SNOEP.end.y + M.SNOEPHOUT.position.y, M.SNOEPHOUT.size.x, M.SNOEPHOUT.size.y), aan)

static func snoepdoos(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 220)
	var nul := Vector2i(M.SNOEP.get_center().x, M.SNOEP.end.y)
	_doos(v, nul, p.get("stand", "dicht"), p.get("licht", false))
	v.omlijn(6)
	return v.plaat(nul, licht)

## In een papiertje, met een draai aan allebei de kanten.
static func snoepje(p := {}) -> Art.Plaat:
	var v := Vel.new(24, 20)
	var k: Array = SNOEP[p.get("kleur", 0)]
	var rij: Array = [k[1], k[0], k[0].darkened(0.25), k[0].darkened(0.45), k[0].darkened(0.6)]
	for s: int in [-1, 1]: v.vh([[12 + s * 3, 10], [12 + s * 9, 6], [12 + s * 8, 10], [12 + s * 9, 14]], rij, 1)
	v.ov(12, 10, 5.0, 4.4, rij, 1, {"bol": true})
	for i in 3: v.zet(10 + i * 2, 12 - i * 2, rij, 0)
	v.omlijn(3)
	return v.plaat(Vector2i(12, 10), func(_x: int, _y: int) -> float: return 0.0)

static func brillendoos(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 220)
	var d := M.DOOS
	var stand: String = p.get("stand", "dicht")
	var dx := roundi(sin(deg_to_rad(float(p.get("hoek", 0.0)))) * 32.0)       # hij zwaait aan zijn haakje: van voren schuift hij een stukje opzij
	v.st([[M.HAAK.x, M.HAAK.y], [d.position.x + 12 + dx, d.position.y + 2]], 1.6, R.OKER, 4)
	v.st([[M.HAAK.x, M.HAAK.y], [d.end.x - 12 + dx, d.position.y + 2]], 1.6, R.OKER, 4)
	v.blok(M.HAAK.x - 4, M.HAAK.y - 6, M.HAAK.x + 4, M.HAAK.y + 1, R.HOUT, 3, {"rond": 2.0})
	v.slinger([[M.HAAK.x, M.HAAK.y - 3], [M.HAAK.x + 1, M.HAAK.y + 3], [M.HAAK.x + 4, M.HAAK.y + 1]], 2.0, R.OKER, 1)
	if stand != "dicht":                                                      # het deksel staat omhoog, en van binnen is hij zacht en blauw
		v.blok(d.position.x + 2 + dx, d.position.y - 13, d.end.x - 2 + dx, d.position.y + 6, R.DEKEN, func(_x: int, y: int) -> int: return 3 if y > d.position.y - 9 else 2, {"rond": 7.0})
		v.blok(d.position.x + 5 + dx, d.position.y - 1, d.end.x - 5 + dx, d.position.y + 6, R.DEKEN, 6, {"kant": false})
		if stand == "open":
			for q: Array in [[-6, -1, 6, 4], [2, -3, 7, 5], [9, 0, 5, 3.4]]: v.ov(d.get_center().x + q[0] + dx, d.position.y + q[1], q[2], q[3], R.GRIJS, 2, {"lijn": false})
			for i in 5: v.zet(d.get_center().x - 9 + i * 5 + dx, d.position.y - 5 - (i % 2) * 2, R.GRIJS, 1)
	v.blok(d.position.x + dx, d.position.y, d.end.x + dx, d.end.y, R.PETROL, func(x: int, y: int) -> int: return 2 + (1 if y > d.end.y - 5 else 0), {"rond": 6.0})
	var h := M.DOOSHOUT
	hol(v, Rect2i(h.position + Vector2i(dx, 0), h.size), p.get("licht", false))
	v.omlijn(6)
	var pl := v.plaat(Vector2i(d.get_center().x, d.end.y), licht)
	return pl if stand != "pof" else _wolk(pl, [[-8, -48, 7], [6, -53, 9], [18, -46, 6], [-2, -62, 5]], 0.75)

## De twee lichtjes van Jaa. Ze hangen nog onder het bord van de plank, of ze liggen opgerold in het stof naast het lege plekje.
static func lichtje(p := {}) -> Art.Plaat:
	const GOUD := [Color("#FFF7D8"), Color("#FFE08A"), Color("#F2BC52"), Color("#C98A3C"), Color("#8C5B34")]
	var v := Vel.new(60, 30)
	var stand: String = p.get("stand", "0")
	for i in 2:
		var m := Vector2(20 + i * 13, 16) if stand == "gaapt" else Vector2(23.7 + i * 4.8, 20)
		if stand == "gaapt":
			v.ov(m.x, m.y, 4.6, 4.6, GOUD, 1, {"bol": true})
			for x: int in [-2, 2]: v.kleur(int(m.x) + x, int(m.y) - 1, GOUD[4])
			v.ov(m.x + 0.5, m.y + 2.0, 1.4, 1.6, [GOUD[4]], 0, {"kant": false, "lijn": false})
		else:
			var h := 2.9 if stand == "0" else 3.5
			v.ov(m.x, 20 - h, 2.6, h, GOUD, 1, {})
			for x: int in [-1, 1]: v.kleur(roundi(m.x - 0.5) + x, 17, GOUD[4])      # oogjes dicht
	v.omlijn(3)
	return v.plaat(Vector2i(26, 20), func(_x: int, _y: int) -> float: return 0.0)

# ------------------------------------------------------------------ op de vensterbank

## Een plaat van een dier dat al gebakken is (spel/beeld/dieren), met zijn voetpunt.
static func _dier(wie: String, naam: String) -> Art.Plaat:
	var pad := ProjectSettings.globalize_path("res://").path_join("../../spel/beeld/dieren/" + wie)
	var vel := Image.load_from_file(pad + ".png")
	vel.convert(Image.FORMAT_RGBA8)
	var q: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pad + ".json"))["platen"]["%s/%s/0" % [wie, naam]]
	return Art.Plaat.new(vel.get_region(Rect2i(q["x"], q["y"], q["b"], q["h"])), q["dx"], q["dy"])

static func slak(p := {}) -> Art.Plaat: return _dier("slak", p.get("stand", "zit"))

## De mand zonder de wachter erin.
static func mand(_p := {}) -> Art.Plaat: return _dier("wachter@mand", "leeg")

static func zafirbord(p := {}) -> Art.Plaat:
	var v := Vel.new(276, 220)
	var b := M.ZAFIRBORD
	v.blok(b.get_center().x - 2, b.end.y - 4, b.get_center().x + 2, b.end.y, R.HOUT, 4)
	bord(v, Rect2i(M.ZAFIRHOUT).grow(3), M.ZAFIRHOUT, R.RIET, p.get("licht", false))
	v.omlijn(6)
	return v.plaat(Vector2i(b.get_center().x, b.end.y), func(_x: int, _y: int) -> float: return 0.0)

# ------------------------------------------------------------------ op de vloer

static func trommel(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "kruk")
	var v := Vel.new(120, 340)
	var k := M.KRUKBORD
	for x: int in [k.position.x + 2, k.end.x - 7]: v.vh([[x, M.ZITTING + 4], [x + 5, M.ZITTING + 4], [x + 5, M.KRUK.y], [x, M.KRUK.y]], R.HOUT, 4)
	bord(v, Rect2i(k.position, k.size - Vector2i(0, 0)), M.KRUKHOUT, R.HOUT, p.get("licht", false))
	v.blok(k.position.x - 4, M.ZITTING - 3, k.end.x + 4, M.ZITTING + 3, R.HOUT, func(x: int, y: int) -> int: return nerf(x, y, 1, 3), {"rond": 2.5})
	v.omlijn(6)
	var pl := v.plaat(M.KRUK, hel)
	if stand == "kruk": return pl
	var t := _dier("trommel", stand)
	var vak := Rect2i(pl.dx, pl.dy, pl.img.get_width(), pl.img.get_height()).merge(Rect2i(M.TROMMEL.x - M.KRUK.x + t.dx, M.TROMMEL.y - M.KRUK.y + t.dy, t.img.get_width(), t.img.get_height()))
	var img := Image.create_empty(vak.size.x, vak.size.y, false, Image.FORMAT_RGBA8)
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx, pl.dy) - vak.position)
	img.blend_rect(t.img, Rect2i(Vector2i.ZERO, t.img.get_size()), M.TROMMEL - M.KRUK + Vector2i(t.dx, t.dy) - vak.position)
	return Art.Plaat.new(img, vak.position.x, vak.position.y)

static func dienblad(p := {}) -> Art.Plaat:
	var v := Vel.new(140, 320)
	var m := Vector2(M.BLAD)
	var drup: int = p.get("drup", 0)
	v.ov(m.x, m.y - 2, 14, 4.4, R.OKER, 3, {})
	v.ov(m.x, m.y - 3, 11.5, 2.8, R.OKER, 1, {"lijn": false})
	# het glas: smal in het midden, met een bodempje thee
	v.vh(Vel.vloeiend([[m.x - 6, m.y - 21], [m.x - 4, m.y - 13], [m.x - 6, m.y - 6], [m.x - 4, m.y - 3], [m.x + 4, m.y - 3], [m.x + 6, m.y - 6], [m.x + 4, m.y - 13], [m.x + 6, m.y - 21]]) + [[m.x - 6, m.y - 21]], R.DRUP, func(x: int, y: int) -> int: return 1 if x > m.x + 2 else 2)
	v.vh([[m.x - 4.6, m.y - 9], [m.x + 4.6, m.y - 9], [m.x + 5, m.y - 6], [m.x + 3.6, m.y - 4], [m.x - 3.6, m.y - 4], [m.x - 5, m.y - 6]], R.THEE, 1, {"lijn": false})
	if drup == 1: v.ov(m.x, m.y - 44, 2.0, 2.8, R.DRUP, 2, {})
	if drup == 2: v.ov(m.x, m.y - 28, 2.0, 2.8, R.DRUP, 2, {})
	if drup == 3: for q: Array in [[-7, -26], [0, -29], [7, -26]]: v.ov(m.x + q[0], m.y + q[1], 1.5, 1.5, R.DRUP, 1, {"kant": false})
	v.omlijn(6)
	return v.plaat(M.BLAD, licht)

static func kussen(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "")
	var v := Vel.new(276, 330)
	var m := Vector2(M.KUSSEN)
	if stand == "doos": _doos(v, M.KUSSEN, "dicht", false)
	if stand in ["doos", "kleed"]:                                            # het kleed gleed eraf: een hoopje opzij
		v.vh(Vel.vloeiend([[m.x - 34, m.y + 1], [m.x - 38, m.y - 4], [m.x - 30, m.y - 10], [m.x - 20, m.y - 8], [m.x - 14, m.y - 11], [m.x - 6, m.y - 5], [m.x + 4, m.y - 3], [m.x + 6, m.y + 1], [m.x - 34, m.y + 1]]), R.DEKEN, _kleed)
	else:
		var hoog: float = {"": 27.0, "plat": 23.0, "glijdt": 25.0}[stand]
		var s := 6.0 if stand == "glijdt" else 0.0
		if stand == "glijdt": _doos(v, M.KUSSEN, "dicht", false)
		# de hoeken van de doos prikken er een beetje doorheen: daarom is hij zo bobbelig
		v.vh(Vel.vloeiend([[m.x - 32 - s, m.y + 1], [m.x - 35 - s, m.y - 7], [m.x - 31 - s, m.y - hoog + 5], [m.x - 25 - s, m.y - hoog], [m.x - 14 - s, m.y - hoog + 3.5], [m.x - s, m.y - hoog + 1], [m.x + 13 - s * 2, m.y - hoog + 3.5], [m.x + 25 - s * 3, m.y - hoog], [m.x + 31 - s * 3, m.y - hoog + 5], [m.x + 35 - s * 3, m.y - 7], [m.x + 32 - s * 2, m.y + 1], [m.x - 32 - s, m.y + 1]]), R.DEKEN, _kleed)
		for q: Array in [[-22, -9], [0, -12], [21, -9]]:                        # de knopen
			v.ov(m.x + q[0] - s, m.y + q[1], 2.6, 2.6, R.OKER, 2, {})
			for i: int in [-1, 1]: v.st([[m.x + q[0] - s + i * 4, m.y + q[1] - 3], [m.x + q[0] - s + i * 8, m.y + q[1] - 5]], 1.2, R.DEKEN, 5, {"lijn": false, "kant": false})
	for i in 4:                                                               # kwastjes langs de onderkant
		var x := m.x - 33 + i * (22 if not stand in ["doos", "kleed"] else 9)
		v.blok(x, m.y - 1, x + 3, m.y + 3, R.OKER, 3, {"lijn": false})
	v.omlijn(6)
	return v.plaat(M.KUSSEN, func(_x: int, _y: int) -> float: return 0.0)

static func _kleed(x: int, y: int) -> int:
	return 1 if posmod(x + y, 13) < 3 else 3 if posmod(x - y, 13) < 2 else 2
