# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De boot van verhaal 6, van opzij, met haar boeg naar rechts ({"kant": -1}: naar links) en 148 lang ({"lang": 120}: korter; mast en zeil blijven even groot). Op zee en op de steiger is het dezelfde: beide plekken nemen haar hiervandaan.
## Het voetpunt van alles is hetzelfde: het midden onder aan de kiel. Leg de stukken op een plaats neer, van achter naar voren: binnen, mast, zeil, vlag, (wie erin zit), romp.
##   romp({"water": true})       in het water: wat onder de waterlijn (WATER) zit is weg, en er ligt een randje schuim langs. "schuim": 0 tot 2 = drie beeldjes, 0 is stil
##   romp({"blok": true})        droog op een blok, met haar kiel
##   romp({"bord": true})        met een leeg bordje op de boeg (BOEGBORD, van binnen BOEGHOUT). "licht": het bordje geeft licht
##   binnen()                    de andere kant van de boot en de bankjes: dat komt achter wie erin zit
##   mast()                      met de ra waar het zeil aan hangt
##   zeil({"bol": 0})            0 = slap, 1 = een beetje bol, 2 = bol. Het lege vlak voor de letters is ZEILVAK
##   vlag({"waait": 0, "blauw": false})    vier beeldjes. Het lege vlak is VLAGVAK. "slap": true = ze hangt langs de mast
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const R := preload("res://plekken/zee/rijen.gd")

const WATER := 12                               ## zoveel rijen boven de kiel is de waterlijn
const MAST := 183                               ## de top van de mast
const ZEILVAK := Rect2i(-41, -155, 82, 34)      ## vanaf het voetpunt
const VLAGVAK := Rect2i(4, -185, 52, 22)
const BOEGBORD := Rect2i(12, -49, 54, 34)
const BOEGHOUT := Rect2i(16, -45, 46, 26)
const BAAN: Array[Color] = [Color("#38486F"), Color("#6E83AE")]
const LANG := 148.0
const O := Vector2i(100, 214)                   ## het voetpunt op het doek

static func licht(_x: int, _y: int) -> float: return 1.0

## De rand van de boot: hoog bij de boeg en een beetje bij de achterkant. x vanaf het midden.
static func rand(x: float) -> float:
	var u := x / 74.0
	return -34.0 - 5.0 * u * u - (9.0 * pow(maxf(0.0, u), 3.0))
## En haar kiel.
static func kiel(x: float) -> float:
	var u := absf(x + 4.0) / 70.0
	return -37.0 * pow(clampf(u, 0.0, 1.0), 7.0)

## De plaat zoals gevraagd: gespiegeld als de boeg naar links wijst. Een bordje is leeg, dus daar gaat niets van achterstevoren; zijn vak ligt dan op vak(BOEGHOUT, p).
static func _kant(pl: Art.Plaat, p: Dictionary) -> Art.Plaat:
	if int(p.get("kant", 1)) > 0: return pl
	pl.img.flip_x()
	return Art.Plaat.new(pl.img, 1 - pl.dx - pl.img.get_width(), pl.dy)
static func vak(r: Rect2i, p := {}) -> Rect2i:
	var x := roundi(r.position.x * (float(p.get("lang", LANG)) / LANG)) if r.position.x > 0 else r.position.x
	return Rect2i(x if int(p.get("kant", 1)) > 0 else 1 - x - r.size.x, r.position.y, r.size.x, r.size.y)

static func romp(p := {}) -> Art.Plaat:
	var v := Vel.new(200, 230)
	var f := float(p.get("lang", LANG)) / LANG
	var nat: bool = p.get("water", false)
	if p.get("blok", false):
		for x: int in [roundi(-44 * f), roundi(34 * f)]:
			v.vh([[O.x + x - 8, O.y + 4], [O.x + x + 18, O.y + 4], [O.x + x + 14, O.y - 10], [O.x + x - 4, O.y - 10]], R.HOUT, 4)
	for px in range(roundi(-74 * f), roundi(74 * f) + 1):
		var x := px / f
		var boven := rand(x)
		var onder := kiel(x)
		if onder - boven < 2.0: continue
		for y in range(int(boven), int(onder)):
			var d := (y - boven) / 34.0                      # 0 = de rand, 1 = de kiel
			var plank := floori((y - boven) / 7.0)
			var t := 2 + plank / 2
			if posmod(int(y - boven), 7) == 6: t += 2
			elif posmod(int(y - boven), 7) == 0: t -= 1
			if x < -50: t += 1
			if x > 48: t -= 1
			if Ruis.punt(floori((px + plank * 17) / 9.0), plank, 6) < 0.12: t += 1
			if (px + 74 + plank * 23) % 46 == 0: t += 1
			var rij: Array = R.KLAP if plank != 1 else R.DOEK
			if plank == 1: t -= 1
			if d > 0.80: rij = R.VERF
			v.zet(O.x + px, O.y + y, rij, t)
	# het dolboord en de stevens
	var lijst: Array = []
	for x in range(-75, 76, 5): lijst.append([O.x + x * f, O.y + rand(x)])
	v.st(lijst, 5.0, R.HOUT, func(_x: int, y: int) -> int: return 2)
	v.slinger([[O.x + 77 * f, O.y - 54], [O.x + 75 * f, O.y - 44], [O.x + 69 * f, O.y - 28], [O.x + 58 * f, O.y - 12]], 5.0, R.HOUT, 3)
	v.slinger([[O.x - 76 * f, O.y - 45], [O.x - 74 * f, O.y - 34], [O.x - 66 * f, O.y - 16]], 4.4, R.HOUT, 4)
	v.ov(O.x + 77 * f, O.y - 55, 3.4, 3.4, R.HOUT, 2)
	if not nat: v.st([[O.x - 58 * f, O.y - 2], [O.x + 46 * f, O.y - 2]], 4.0, R.HOUT, 4)
	v.ov(O.x - 52 * f, O.y - 27, 5.0, 5.0, R.HOUT, 2)            # een rond gaatje met een touwtje erdoor
	v.ov(O.x - 52 * f, O.y - 27, 2.6, 2.6, R.HOUT, 7, {"kant": false})
	if p.get("bord", false):
		var b := vak(BOEGBORD, {"lang": LANG * f})
		v.blok(O.x + b.position.x, O.y + b.position.y, O.x + b.end.x, O.y + b.end.y, R.OKER if p.get("licht", false) else R.HOUT, 1 if p.get("licht", false) else 2, {"rond": 2.0})
	v.omlijn(7)
	if p.get("bord", false):
		var h := vak(BOEGHOUT, {"lang": LANG * f})
		h.position.x = vak(BOEGBORD, {"lang": LANG * f}).position.x + 4
		for y in range(h.position.y, h.end.y): for x in range(h.position.x, h.end.x): v.kleur(O.x + x, O.y + y, R.BORD[4])
	if nat: _nat(v, int(p.get("schuim", 0)), f)
	return _kant(v.plaat(O, licht), p)

## Weg wat onder water zit, en een randje schuim erlangs.
static func _nat(v: Vel, schuim: int, f: float) -> void:
	for y in range(O.y - WATER, O.y + 8): for x in 200: v.wis(x, y)
	for x in range(roundi(-70 * f), roundi(70 * f) + 1):
		var op := 0 if schuim == 0 else roundi(1.2 + 1.4 * sin(x * 0.21 + schuim * 2.1) + (3.0 * maxf(0.0, (x / f - 40) / 30.0)))
		for y in range(O.y - WATER - op, O.y - WATER + 1): v.kleur(O.x + x, y, Color("#FFFFFA"))
		if Ruis.punt(floori((x + schuim * 3) / 5.0), 3, 8) < 0.62: v.kleur(O.x + x, O.y - WATER + 1, Color("#D5F2F0"))
	if schuim > 0:                                        # het spat bij de boeg, en er loopt een spoor achteruit
		for i in 9:
			var q := Vector2(64 * f + i * 2.2, -13 - 9.0 * sin((i + schuim) * 1.1) * (i / 9.0))
			v.ov(O.x + q.x, O.y + q.y, 2.0, 1.7, R.VACHT, 0, {"lijn": false, "kant": false})
		for i in 6: v.kleur(O.x - roundi(72 * f) - i * 4 - schuim, O.y - WATER + (i % 2), Color("#FFFFFA"))

static func binnen(p := {}) -> Art.Plaat:
	var v := Vel.new(200, 230)
	var f := float(p.get("lang", LANG)) / LANG
	for px in range(roundi(-68 * f), roundi(66 * f)):
		var x := px / f
		var boven := rand(x) - 8.0 + 6.0 * absf(x) / 74.0
		for y in range(int(boven), int(rand(x)) + 6):
			v.zet(O.x + px, O.y + y, R.HOUT, 5 + (1 if posmod(int(y - boven), 6) == 5 else 0) + (1 if y > boven + 9.0 else 0))
	var lijst: Array = []
	for x in range(-72, 73, 6): lijst.append([O.x + x * f, O.y + rand(x) - 8.0 + 6.0 * absf(x) / 74.0])
	v.st(lijst, 3.0, R.HOUT, 3)
	v.omlijn(7)
	return _kant(v.plaat(O, licht), p)

static func mast(_p := {}) -> Art.Plaat:
	var v := Vel.new(200, 230)
	v.vh([[O.x - 2.6, O.y - 20], [O.x + 2.8, O.y - 20], [O.x + 2.0, O.y - MAST], [O.x - 1.6, O.y - MAST]], R.HOUT, 2)
	v.ov(O.x + 0.4, O.y - MAST, 3.2, 3.0, R.HOUT, 2)
	v.st([[O.x - 47, O.y - 158], [O.x + 48, O.y - 158]], 3.4, R.HOUT, 3)
	for x: int in [-1, 1]: v.st([[O.x + x * 2, O.y - MAST + 6], [O.x + x * 45, O.y - 159]], 1.0, R.RIET, 5, {"lijn": false})
	v.omlijn(7)
	return v.plaat(O, licht)

static func zeil(p := {}) -> Art.Plaat:
	var bol: int = p.get("bol", 0)
	var v := Vel.new(200, 230)
	for x in range(-45, 46):
		var u := x / 45.0
		var boven := -157
		var onder: float = -115.0 + [2.6 * sin(x * 0.21) + 1.0, 4.0 * (1.0 - u * u), 7.0 * (1.0 - u * u)][bol]
		if absf(u) > 0.93 and bol > 0: onder -= 2.0
		for y in range(boven, int(onder)):
			var h := (y + 157.0) / 42.0
			var t: float = 1.0
			if bol == 0: t += 0.9 * sin(x * 0.21 + 1.4) * smoothstep(0.55, 1.0, h) + (0.8 if h < 0.07 else 0.0)      # plooien, alleen onderaan: achter de letters is het doek effen
			else: t += 1.4 * smoothstep(0.62, 1.0, absf(u - 0.15)) + (0.9 if h > 0.90 else 0.0)
			v.zet(O.x + x, O.y + y, R.DOEK, clampi(roundi(t), 0, 4))
		for y in 2: v.zet(O.x + x, O.y + int(onder) - 4 + y, R.BLAUW, 3)
	for y in range(ZEILVAK.position.y - 1, ZEILVAK.end.y + 1): for x in range(ZEILVAK.position.x - 1, ZEILVAK.end.x + 1):      # een donkerblauwe baan: op wit doek zie je gouden letters niet
		v.kleur(O.x + x, O.y + y, BAAN[0] if ZEILVAK.has_point(Vector2i(x, y)) else BAAN[1])
	for x in range(-42, 44, 12): v.st([[O.x + x, O.y - 161], [O.x + x, O.y - 157]], 2.0, R.RIET, 3, {"lijn": false})
	v.omlijn(5)
	return v.plaat(O, licht)

static func vlag(p := {}) -> Art.Plaat:
	var k: int = p.get("waait", 0)
	var rij: Array = R.BLAUW if p.get("blauw", false) else R.GRIJS
	var v := Vel.new(200, 230)
	if p.get("slap", false):
		v.vh([[O.x + 2, O.y - 187], [O.x + 11, O.y - 180], [O.x + 14, O.y - 169], [O.x + 10, O.y - 160], [O.x + 5, O.y - 162], [O.x + 2, O.y - 166]], rij, func(x: int, _y: int) -> int: return 5 + (1 if x % 4 < 2 else 0))
	else:
		for x in range(2, 60):
			var g := 1.3 * sin(x * 0.17 - k * PI / 2.0) * smoothstep(2.0, 40.0, x)
			for y in range(-188, -160):
				var rand := y < -185 or y > -164 or x > 56
				var t: float = (6.0 if p.get("blauw", false) else 7.0) - (2.0 - 0.9 * sin(x * 0.17 - k * PI / 2.0 + 1.2) if rand else 0.0)      # in het midden een kleur, en donker: daar komen gouden letters op
				v.zet(O.x + x, O.y + y + roundi(g), rij, roundi(t))
	v.omlijn(6)
	return v.plaat(O, licht)
