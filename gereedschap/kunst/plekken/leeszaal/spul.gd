# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er verder in de leeszaal staat en hangt: de lampen, de ladder, de deur van binnen, de sok in de toeter, en het kleine leven dat in het boek wil.
##   Spul.lamp({"nr": 0, "aan": true})      de bollen, in de volgorde waarin ze aangaan
##   Spul.deur({"stand": "klem"})           "open" je ziet alleen haar rand, "dicht", "luik" dicht met het luikje open, "klem" de meeuw, de krab en het kikkertje zitten samen klem
const Vel := preload("res://plekken/werkplaats/vel.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Zaal := preload("zaal.gd")
const Beestjes := preload("res://kern/klein/beestjes.gd")

# ------------------------------------------------------------------ de lampen

const BOL := 7.4
const HAAK := 74

static func lamp(p := {}) -> Art.Plaat:
	var nr: int = p.get("nr", 0)
	var aan: bool = p.get("aan", false)
	var m: Vector2i = M.LAMPEN[nr]
	var v := Vel.new(270, 360)
	v.blok(m.x - 2, HAAK, m.x + 2, HAAK + 2, R.GOUD, 3, {"lijn": false})      # ze hangen aan de voorkant van een plank
	v.blok(m.x - 0.5, HAAK + 2, m.x + 0.5, m.y - 9, R.GOUD, 5, {"kant": false, "lijn": false})
	v.vh([[m.x - 4, m.y - 6], [m.x + 4, m.y - 6], [m.x + 2.4, m.y - 11], [m.x - 2.4, m.y - 11]], R.GOUD, 3)
	v.ov(m.x, m.y, BOL, BOL, R.STEEN, 3, {"bol": true})
	v.blok(m.x - 1.5, m.y + 7, m.x + 1.5, m.y + 9, R.GOUD, 3, {"lijn": false})
	v.omlijn(6)
	if aan:
		for y in range(-8, 9): for x in range(-8, 9):
			var a := Vector2(x + 0.5, y + 0.5).length()
			if a <= BOL: v.kleur(m.x + x, m.y + y, R.GLAS[0 if Vector2(x - 1.5, y + 1.5).length() < 4.0 else 1 if a < 6.0 else 2])
	var pl := v.plaat(m, Zaal.licht)
	if not aan: return pl
	var rand := 15                                                             # een zachte krans eromheen
	var hoog := maxi(rand, -pl.dy)                                             # het snoer steekt boven de krans uit
	var img := Image.create_empty(rand * 2 + 1, hoog + rand + 1, false, Image.FORMAT_RGBA8)
	for y in range(-rand, rand + 1): for x in range(-rand, rand + 1):
		var a := snappedf(0.52 * (1.0 - Vector2(x, y).length() / rand) + (0.03 if (x + y) & 1 else -0.03), 0.12)
		if a > 0.0: img.set_pixel(x + rand, y + hoog, Color(Palet.LICHT_D, a))
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx + rand, pl.dy + hoog))
	return Art.Plaat.new(img, -rand, -hoog)

# ------------------------------------------------------------------ de ladder

const BREED := 15.0
static func ladder(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := float(M.LADDER.x)
	var o := float(M.LADDER.y)
	var t := float(M.LADDERTOP)
	for y in range(int(o) - 12, int(t) + 6, -13): v.blok(m - BREED * 0.5 + 1, y, m + BREED * 0.5 - 1, y + 3, R.HOUT, 3)
	for kant: float in [-1.0, 1.0]:
		v.blok(m + kant * BREED * 0.5 - 1.5, t, m + kant * BREED * 0.5 + 1.5, o - 3, R.HOUT, 1 if kant > 0 else 2)
		v.ov(m + kant * BREED * 0.5, o - 2, 2.6, 2.6, R.GOUD, 3)
		v.slinger([[m + kant * BREED * 0.5, t + 1], [m + kant * BREED * 0.5, t - 4], [m + kant * BREED * 0.5 - 3, t - 5]], 1.8, R.GOUD, 3)
	v.omlijn(6)
	return v.plaat(M.LADDER, Zaal.licht)

# ------------------------------------------------------------------ de deur, van binnen

const LUIK := [234, 126, 262, 142]          ## het luikje hoog in de deur: links, boven, rechts, onder

## Dezelfde deur als aan de grote trap (plekken/grotetrap/deur.gd), maar van binnen: licht leer met een stiksel, en de rug nu links.
static func deur(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "open")
	var v := Vel.new(270, 360)
	var q: Array = M.DEUR
	var voet := Vector2i((q[0] + q[2]) / 2, q[3])
	if stand == "open":                                                       # ze staat naar buiten open: je ziet alleen haar rug, van opzij
		v.vh([[q[0], q[1]], [q[0] + 6, q[1] + 4], [q[0] + 6, q[3] - 5], [q[0], q[3]]], R.NOOT, 3)
		for y: float in [122.0, 148.0, 174.0, 198.0]: v.blok(q[0], y, q[0] + 6, y + 3, R.NOOT, 1, {"lijn": false})
		v.omlijn(6)
		return v.plaat(voet, Zaal.licht)
	v.blok(q[0], q[1], q[2], q[3], R.NOOT, func(x: int, y: int) -> int:
		var vlek := Ruis.vlek(x * 1.2, y * 1.2, 11.0, 4)
		return 3 if vlek < 0.36 else 1 if vlek > 0.74 else 2)
	v.blok(q[0], q[1], q[0] + 8, q[3], R.NOOT, func(x: int, _y: int) -> int: return 4 if x < q[0] + 2 else 2 if x == q[0] + 5 else 3, {"lijn": true})
	for y: float in [122.0, 148.0, 174.0, 198.0]: v.blok(q[0] - 1, y, q[0] + 9, y + 4, R.NOOT, 1, {"lijn": true})
	for y in range(q[1] + 4, q[3] - 4, 4): for x: int in [q[0] + 12, q[2] - 4]: v.blok(x, y, x + 1, y + 2, R.STEEN, 1, {"kant": false, "lijn": false})      # het stiksel
	for x in range(q[0] + 12, q[2] - 4, 4): for y: int in [q[1] + 4, q[3] - 6]: v.blok(x, y, x + 2, y + 1, R.STEEN, 1, {"kant": false, "lijn": false})
	_ring(v, q[2] - 9.0, 172.0, 3.8)
	var l: Array = LUIK
	v.blok(l[0] - 2, l[1] - 2, l[2] + 2, l[3] + 2, R.IJZER, 2, {"lijn": true})
	if stand == "dicht":
		v.blok(l[0], l[1], l[2], l[3], R.NOOT, func(_x: int, y: int) -> int: return 5 if (y - l[1]) % 5 == 4 else 3, {"lijn": true})
		v.ov(l[0] + 4, (l[1] + l[3]) * 0.5, 1.6, 1.6, R.IJZER, 1, {"kant": false})
	else:
		for y in range(l[1], l[3]): for x in range(l[0], l[2]): v.kleur(x, y, [Color("#A9D2F0"), Color("#BDDDF2"), Color("#D5E6EC")][clampi((y - l[1]) / 6, 0, 2)])
	v.omlijn(6)
	var pl := v.plaat(voet, Zaal.licht)
	if stand == "klem":                                                       # drie tegelijk door een luikje: een meeuw, een krab en een kikkertje
		var los := Image.create_empty(pl.img.get_width(), pl.img.get_height(), false, Image.FORMAT_RGBA8)
		var g := load("res://plekken/kade/modellen.gd").meeuw({"doet": "roept"}) as Art.Plaat
		for b: Array in [[beestje({"wie": "krab", "doet": "knipA", "groot": 0.56}), [236, 144]], [beestje({"wie": "kikker", "doet": "kwaak", "groot": 0.6}), [261, 145]], [g, [249, 144]]]:
			var d: Art.Plaat = b[0]
			los.blend_rect(d.img, Rect2i(Vector2i.ZERO, d.img.get_size()), Vector2i(b[1][0], b[1][1]) - voet + Vector2i(d.dx, d.dy) - Vector2i(pl.dx, pl.dy))
		for y in los.get_height(): for x in los.get_width():                      # wat onder de rand van het luikje zit zie je niet: ze zitten er nog half achter
			if y + pl.dy + voet.y < l[3] + 1: pl.img.set_pixel(x, y, pl.img.get_pixel(x, y).blend(los.get_pixel(x, y)))
	return pl

static func _ring(v: Vel, x: float, y: float, r: float) -> void:
	v.ov(x, y - r - 1.0, 2.2, 2.2, R.IJZER, 2)
	for i in 24: v.zet(int(x + cos(TAU * i / 24.0) * r), int(y + sin(TAU * i / 24.0) * r), R.IJZER, 2 + int(i > 4 and i < 12))

# ------------------------------------------------------------------ klein leven

static var _kas := {}

## De krab of het kikkertje, op ware grootte. doet: zie HOUDINGEN in kern/gasten_beestjes.gd.
static func beestje(p := {}) -> Art.Plaat:
	var wie: String = p.get("wie", "krab")
	var groot: float = p.get("groot", 0.72)
	var s := "%s%.2f" % [wie, groot]
	if not _kas.has(s):
		_kas[s] = Beestjes.new()
		_kas[s].naam = wie
		_kas[s].groot = groot
	return _kas[s].plaat(p.get("doet", "rust"), 3)

## De meeuw van de kade, met een vis in haar snavel. doet: "vis" ze zit, "tikt" ze tikt ermee tegen het raam; en alles wat ze op de kade kan.
static func meeuw(p := {}) -> Art.Plaat:
	var doet: String = p.get("doet", "rust")
	var pl := load("res://plekken/kade/modellen.gd").meeuw({"doet": "rust" if doet in ["vis", "tikt"] else doet}) as Art.Plaat
	if not doet in ["vis", "tikt"]: return pl
	var img := Image.create_empty(pl.img.get_width() + 14, pl.img.get_height() + 4, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(12, 0))
	# haar snavel: de meest linkse oranje pixel
	var punt := Vector2i(12, 8)
	for x in range(img.get_width() - 1, 11, -1): for y in range(0, img.get_height() - 8): if img.get_pixel(x, y).a > 0.9 and img.get_pixel(x, y).r > 0.85 and img.get_pixel(x, y).b < 0.5: punt = Vector2i(x, y)
	var vis := ["..bb...b", ".bbbbbbb", "bkbbbbb.", ".wwwwwbb", "..ww...b"]
	for y in 5: for x in 8:
		var c: String = vis[y][x]
		if c != ".": img.set_pixel(clampi(punt.x - 5 + x, 0, img.get_width() - 1), clampi(punt.y - 2 + y, 0, img.get_height() - 1), {"b": R.BLAUW[3], "k": R.IJZER[6], "w": R.BLAUW[1]}[c])
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), pl.dx - 12 + r.position.x - (2 if doet == "tikt" else 0), pl.dy + r.position.y + (1 if doet == "tikt" else 0))

## De sok van de leeuw: gestreept, warm, en precies zo groot als de mond van de toeter. stand: "in" hij zit erin, "vliegt" uitgestrekt in de lucht, "ligt" op de vloer.
static func sok(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "in")
	var v := Vel.new(80, 80)
	var streep := func(n: int) -> Callable: return func(x: int, y: int) -> int: return 2 if (x + y * n) / 3 % 2 == 0 else 4
	if stand == "in":
		v.ov(40, 40, 5.4, 9.0, R.ROOD, func(_x: int, y: int) -> int: return 2 if y / 3 % 2 == 0 else 4)
		v.vh([[36, 44], [40, 47], [39, 56], [34, 59], [30, 56], [34, 52]], R.ROOD, func(_x: int, y: int) -> int: return 2 if y / 3 % 2 == 0 else 4)
		v.ov(32.4, 57, 3.0, 2.6, R.STEEN, 1)
	else:
		v.st([[30, 38], [44, 38], [52, 44]], 8.4, R.ROOD, streep.call(0))
		v.ov(53, 45, 4.4, 4.2, R.STEEN, 1)
		v.blok(26, 34, 30, 43, R.STEEN, 2)
	v.omlijn(6)
	return v.plaat(Vector2i(40, 40) if stand != "ligt" else Vector2i(40, 48), func(_x: int, _y: int) -> float: return 0.6)
