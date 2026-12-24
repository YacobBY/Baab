# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Losse platen van Baba, Rana en Nabil voor waar je maar een stukje van ze ziet: spel/beeld/figuren.png + .json. `bak.sh figuren`
## (0, 0) is steeds waar ze ergens overheen of uit komen: het midden van de rand, van de vensterbank, van de opening van de mand. In het spel staat dat punt in de json van de plek.
##   nabil/rand#0                zijn hoofd boven een rechte rand, tot aan zijn ogen; #knipper #blij
##   nabil/rand_pakt#0           hetzelfde, met zijn slurf omhoog: daar houdt hij zijn bord mee op
##   nabil/bord                  dat bord, nog leeg: (0, 0) is het midden van de onderkant, en binnen de lijst is het 42 bij 18, net als het bord boven zijn kruk
##   nabil/slurf                 alleen zijn slurf, over de rand;  nabil/slurf_mand  nabil/slurf_kussens   met iets eraan. Er steekt niets onder de rand uit
##   baba/raam#0                 zijn kop en zijn poten over de vensterbank van een muur die naar rechtsonder kijkt; #knipper #praat #schrik
##   rana/oren                   alleen haar oren en haar strik, achter een laken: haar voorhoofd zit er nog aan;   rana/kussens   haar kop en twee poten, uit de kussens
##   rana/staart  en  #1         haar staart, die uit de mand steekt en wiebelt;   rana/slaapt  en  #1   opgerold op een kussen, en haar adem
## Praten is afwisselen: nabil/rand_praat#0 en #1 (van Nabil zie je geen mond, dus flappert hij met zijn oren), rand_blij_praat, rand_pakt_praat, rand_pakt_blij_praat, en baba/raam_praat.
## In de json staat bij "anker" waar het puntje van zijn slurf is. Spiegelen mag (scale.x = -1): het licht komt dan van de andere kant, en dat valt zo klein niet op.
const Art := preload("res://kern/art.gd")
const Atlas := preload("res://kern/gasten_atlas.gd")
const Dier := preload("res://kern/dier.gd")
const Zet := preload("res://kern/dieren/_zet.gd")
const Palet := preload("res://kern/palet.gd")

## Allebei de ogen even groot: hij kijkt recht naar ons.
const RECHT := {
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", ".....", "....."], [".....", ".XXX.", "XX.XX", "X...X", ".....", "....."]],
	3: [[".....", ".....", ".....", "X...X", "XX.XX", ".XXX."], [".....", ".....", ".....", "X...X", "XX.XX", ".XXX."]],
}

static func bak(uit: String) -> void:
	var at := Atlas.new()
	var punten := {}
	_nabil(at, punten)
	_bord(at)
	_baba(at)
	_rana(at)
	at.bewaar(uit, "figuren", 384, {"anker": punten})

# ------------------------------------------------------------------ gereedschap

## Zet een plaat neer met (0, 0) op `voet` (kunstpixels vanaf het voetpunt van het dier).
static func _zet(at: Object, naam: String, pl: Art.Plaat, voet: Vector2i) -> void: at.zet(naam, pl.img, pl.dx - voet.x, pl.dy - voet.y)

## Waar een punt van het dier ligt, vanaf (0, 0) van de plaat.
static func _punt(d: Object, naam: String, voet: Vector2i) -> Array:
	var p: Vector3 = d._naar(d._punt[naam], 0)
	return [roundi(p.x) - voet.x, roundi(p.y) - voet.y]

## Haalt weg waar `weg(px, q, g)` waar is: px = de pixel vanaf het voetpunt, q = het punt op het dier dat je daar ziet, g = welk deel het is ("kop", "lijf", "poot2" ...).
static func _snij(d: Object, z: Dictionary, weg: Callable) -> Dictionary:
	var uit := z.duplicate()
	uit["gr"] = z["gr"].duplicate()
	var delen: Array = []                         # dezelfde volgorde als in _kijk van dier_rond.gd
	for v: Dictionary in d._vorm: if not v["g"] in delen: delen.append(v["g"])
	for y: int in z["h"]:
		for x: int in z["b"]:
			var j: int = y * z["b"] + x
			if z["gr"][j] < 0: continue
			var px := Vector2(x + z["x0"] + 0.5, y + z["y0"] + 0.5)
			var u: float = px.x / d.SX
			var i: float = px.y / d.SY
			var t: float = z["t"][j] - i / 3.0
			if weg.call(px, Vector3((i + u) * 0.5 + t, t, (i - u) * 0.5 + t), delen[z["gr"][j]]): uit["gr"][j] = -1
	return uit

## Het dier in deze houding, van voren, met `snij` als bij _snij.
static func _beeld(d: Object, houding: String, snij: Callable) -> Art.Plaat:
	d._bouw(houding)
	return d._teken(_snij(d, d._kijk(0), snij), 0, false)

# ------------------------------------------------------------------ Nabil

const AF := 7                      ## links hiervan staat zijn slurf op de rand, rechts hangt wat eraan zit

static func _nabil(at: Object, punten: Dictionary) -> void:
	var d: Object = Dier.laad("nabil")
	d.oogkaart = RECHT
	for q: Array in [["rand", "gluurt"], ["rand_pakt", "gluurt_pakt"]]:
		var wie: String = "nabil/" + str(q[0])
		for beeld: Array in [["#0", ""], ["#knipper", "_knipper"], ["#blij", "_blij"], ["_praat#0", "_praat"], ["_blij_praat#0", "_blij_praat"]]:
			var h: String = q[1] + str(beeld[1])
			d._bouw(h)
			var oog: Vector3 = (d._naar(d._punt["oog"], 0) + d._naar(d._punt["oog_ver"], 0)) * 0.5
			var m := Vector2i(roundi(oog.x), roundi(oog.y + 4.0))              # de rand ligt net onder zijn ogen
			_zet(at, wie + str(beeld[0]), _beeld(d, h, func(px: Vector2, _q: Vector3, _g: String) -> bool: return px.y > m.y), m)
			if h == "gluurt_pakt": punten[wie] = _punt(d, "bek", m)
		at.ook(wie + "_praat#1", wie + "#0")
		at.ook(wie + "_blij_praat#1", wie + "#blij")
	for q: String in ["", "_mand", "_kussens"]:
		var heel := _beeld(d, "slurfje" + q, func(_px: Vector2, _w: Vector3, _g: String) -> bool: return false)
		var laag := 0                                                     # zo diep hangt wat eraan zit: daar leggen we de rand, dan steekt er niets onderuit
		for y in heel.img.get_height(): for x in range(AF - heel.dx, heel.img.get_width()): if heel.img.get_pixel(x, y).a > 0.0: laag = maxi(laag, heel.dy + y)
		var voet := Vector2i(0, laag)
		_zet(at, "nabil/slurf" + q, _beeld(d, "slurfje" + q, func(px: Vector2, _w: Vector3, _g: String) -> bool: return px.x < AF and px.y > laag), voet)
		if q == "": punten["nabil/slurf"] = _punt(d, "bek", voet)

## Het bord dat hij krijgt: donker hout in een lichte lijst van vier planken, zoals dat van de hut.
const BORD := Vector2i(42, 18)
const NERF := [[6, 1, 15, 1, 0], [27, 3, 11, 1, 2], [9, 24, 10, 1, 4], [21, 22, 15, 1, 2], [38, 24, 6, 1, 4], [1, 7, 2, 1, 4], [2, 17, 2, 1, 4], [1, 12, 1, 1, 2], [46, 5, 2, 1, 0], [47, 11, 2, 1, 2], [46, 18, 3, 1, 0]]      ## x, y, breed, hoog en tint

static func _bord(at: Object) -> void:
	var h := Palet.HOUT
	var b := BORD.x + 8
	var img := Image.create_empty(b, BORD.y + 8, false, Image.FORMAT_RGBA8)
	for q: Array in [[1, 0, b - 2, 26, h[5]], [0, 1, b, 24, h[5]], [1, 0, b - 2, 1, h[4]], [b - 1, 1, 1, 24, h[4]],       # de rand eromheen, met rechtsboven het licht
			[1, 1, b - 2, 3, h[1]], [1, 22, b - 2, 3, h[3]], [1, 1, 3, 24, h[2]], [b - 4, 1, 3, 24, h[1]]]:                    # vier planken
		img.fill_rect(Rect2i(q[0], q[1], q[2], q[3]), q[4])
	for q: Array in NERF: img.fill_rect(Rect2i(q[0], q[1], q[2], q[3]), h[q[4]])
	img.fill_rect(Rect2i(4, 4, BORD.x, BORD.y), h[6].darkened(0.08))
	img.fill_rect(Rect2i(4, 4, BORD.x, 1), h[6].lightened(0.08))
	at.zet("nabil/bord", img, -b / 2, 1 - img.get_height())

# ------------------------------------------------------------------ Baba

## De vensterbank: de muur ligt op x BANK.x, en de rand op hoogte BANK.y. Zijn poten hangen eroverheen; de rest van hem staat binnen.
const BANK := Vector2(3.0, 11.6)

static func _baba(at: Object) -> void:
	var d: Object = Dier.laad("baba")
	for q: Array in [["#0", "raam"], ["#knipper", "raam_knipper"], ["#praat", "raam_praat"], ["#schrik", "raam_schrik"]]:
		var pl := _beeld(d, q[1], func(_px: Vector2, w: Vector3, g: String) -> bool:
			if g in ["poot2", "poot3"]: return w.x < BANK.x - 1.0 and w.y + BANK.x - w.x < BANK.y
			return g in ["staart", "poot0", "poot1", "strik"] or g != "kop" and w.y + maxf(0.0, BANK.x - w.x) < BANK.y)
		_zet(at, "baba/raam" + q[0], pl, Vector2i(roundi(BANK.x * d.SX), roundi((BANK.x - 2.0 * BANK.y) * d.SY)))
	at.ook("baba/raam_praat#0", "baba/raam#praat")
	at.ook("baba/raam_praat#1", "baba/raam#0")

# ------------------------------------------------------------------ Rana

const ACHTER := 6                  ## zoveel van haar voorhoofd zit achter het laken: het eind daarvan is haar voetpunt

static func _rana(at: Object) -> void:
	var d: Object = Dier.laad("rana")
	var staart: Object = Dier.laad("rana")
	# haar kop recht van voren: alleen de oren, of haar hele kop met twee poten eronder
	const KOP := ["kop", "oor-1", "oor1", "strik", "knoop"]
	d.oogkaart = RECHT
	d._bouw("oren")
	var oog: Vector3 = (d._naar(d._punt["oog"], 0) + d._naar(d._punt["oog_ver"], 0)) * 0.5
	var m := Vector2i(roundi(oog.x), roundi(oog.y - 5.0) + ACHTER)
	_zet(at, "rana/oren", _beeld(d, "oren", func(px: Vector2, _q: Vector3, g: String) -> bool: return not g in KOP or px.y > m.y), m)
	d._bouw("kopje")
	oog = (d._naar(d._punt["oog"], 0) + d._naar(d._punt["oog_ver"], 0)) * 0.5
	var k := Vector2i(roundi(oog.x), roundi(oog.y + 12.0))
	_zet(at, "rana/kussens", _beeld(d, "kopje", func(_px: Vector2, _q: Vector3, g: String) -> bool: return not g in KOP + ["poot2", "poot3"]), k)
	# haar staart
	for q: Array in [["", "staartje"], ["#1", "staartje_om"]]:
		_zet(at, "rana/staart" + q[0], _beeld(staart, q[1], func(_px: Vector2, _q: Vector3, g: String) -> bool: return g != "staart"), Vector2i.ZERO)
	at.ook("rana/staart#0", "rana/staart")
	# opgerold op een kussen
	for q: Array in [["", "droomt"], ["#1", "droomt_adem"]]: _zet(at, "rana/slaapt" + q[0], _beeld(staart, q[1], func(_px: Vector2, _q: Vector3, _g: String) -> bool: return false), Vector2i.ZERO)
	at.ook("rana/slaapt#0", "rana/slaapt")
