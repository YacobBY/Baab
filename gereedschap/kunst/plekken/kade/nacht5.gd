# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de nacht van verhaal 5 (hoofdstukje 5) op de kade bij komt: een lange tafel met broden, een lijn met lantaarntjes, en een muur die het water in loopt, met aan het eind een deur. Alles staat in een
## eigen vel, dingen5, en is al nachtkleurig: verhaal 1 tot en met 4 merken er niets van.
##   tafel5({"leeg": false})        de tafel; leeg: alleen kruimels. Voetpunt: voxel TAFEL
##   vlag5({"licht": false})        het vlaggetje in het grootste brood; van binnen VLAG, leeg: het spel tekent er de letters op
##   lijn5({})                      het touw van de paal naar een stok. Voetpunt: linksboven in beeld
##   lampion5({"kleur": 0, "uit": false})      een lantaarntje; voetpunt: waar het aan de lijn hangt
##   schijnsel5({})                 het warme licht op de stenen, onder de lijn
##   blad5({"kant": "kopjes"})      het blad van Baba: kopjes (met de glazen erop), bord (omgedraaid: leeg hout), licht
##   karretje5({})  pakje5({"stand": "dicht"})  pakjebord5({"kleur": ""})  verfpot5({"kleur": "rood"})  wielamp5({"aan": true})
##   toren5({"ramen": 5, "laag": false})       in de toren gloeien de ramen op waar het lichtje al was, van boven naar beneden; laag: een tree lager
##   zeemuur5({"glim": -1})         de muur, en aan het eind de deur; glim 0 tot 5: er schijnt licht door de kieren
##   letterlicht({"wie": "chaa"})   een letter van goud op de muur, als zijn bootje thuis is
##   dana5({"beeld": 0, "mee": "bal"})      Dana, klein en in de nacht, met iets op haar neus: de gouden bal of het pakje. "maat": 0.67 = verder weg. Voetpunt: midden onder de boog, op de waterlijn
##   zakken5({"stand": ""})         drie zakken meel om tussen te slapen: leeg, of "slaapt0" en "slaapt1" (jij en Stip ertussen). Voetpunt: midden onder
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Vorm := preload("res://kern/vorm.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Penseel := preload("res://tas/penseel.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const R := preload("res://plekken/bakkerij/rijen.gd")
const Dolfijn := preload("res://beeld1/dolfijn.gd")

const NACHT := Vector3(0.36, 0.43, 0.70)       ## zoals tint in plek.gd
const WARM := Vector3(1.0, 0.86, 0.62)
const TAFEL := Vector2(58, 26)                 ## het midden van de voorkant, op de grond
const LANG := 44
const DIEP := 12
const HOOG := 11
const VLAG := Rect2i(150, 160, 40, 25)
const LIJN := [[176, 138], [184, 126], [212, 118], [255, 100]]      ## van de paal, onder de meeuw langs, naar de stok
const STOK := Vector2i(255, 240)
const LAMPIONNEN := [[187, 125, 1], [200, 121, 0], [213, 118, 2], [226, 113, 3], [239, 107, 0]]      ## x, y, kleur. Van links naar rechts
const KLEUREN := [Color("#FFD27A"), Color("#FF9E7A"), Color("#9FE0C0"), Color("#FFB0C8")]
const BLAD := Rect2i(176, 228, 58, 28)
const BLADHOUT := Rect2i(180, 232, 50, 20)
const PAKJE := Vector2i(214, 232)
const PAKJEHOUT := Rect2i(192, 234, 44, 22)

## Van dag naar nacht, met het licht van lampen op `lampen` (pixels vanaf het voetpunt), elk `straal` ver.
static func _nacht(pl: Art.Plaat, lampen: Array, straal := 70.0, sterk := 0.85) -> Art.Plaat:
	var img: Image = pl.img.duplicate()
	for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a == 0.0 or c.is_equal_approx(Palet.LICHT) or c.is_equal_approx(Palet.LICHT_D): continue
		var g := 0.0
		for l: Vector2 in lampen: g = maxf(g, 1.0 - (Vector2(x + pl.dx, y + pl.dy) - l).length() / straal)
		g = floorf(clampf(g * 1.25, 0.0, 1.0) * sterk * 5.0 + (0.5 if (x + y) % 2 == 0 else 0.0)) / 5.0
		var k := NACHT.lerp(WARM, minf(g, 1.0))
		img.set_pixel(x, y, Color(c.r * k.x, c.g * k.y, c.b * k.z, c.a))
	return Art.Plaat.new(img, pl.dx, pl.dy)

static func _vel(v: Vel, voet: Vector2i, lampen: Array, straal := 60.0, sterk := 0.9) -> Art.Plaat:
	return _nacht(v.plaat(voet, func(_x: int, _y: int) -> float: return 1.0), lampen, straal, sterk)

# ------------------------------------------------------------------ de tafel

static func _brood(v: Array, x: float, z: float, rx: float, ry: float, rz: float, korst: Color, streep: Color) -> void:
	var van := v.size()
	Vorm.ell(v, x, HOOG + ry * 0.55, z, rx, ry, rz, korst, {"ymin": HOOG})
	for i in range(van, v.size()):                             # inkepingen in de korst, en een lichte bovenkant
		var q: Dictionary = v[i]
		if q["y"] > HOOG + ry * 1.1 and posmod(int(q["x"]) - int(x), 4) == 0: q["k"] = streep
		elif q["y"] < HOOG + 1: q["k"] = korst.darkened(0.25)

static func tafel5(p := {}) -> Art.Plaat:
	var v: Array = []
	var hout: Array = Palet.HOUT
	for x: int in [-LANG / 2 + 2, LANG / 2 - 4]: for z: int in [-DIEP + 1, -2]: Vorm.bx(v, x, 0, z, 2, HOOG - 2, 2, hout[4])
	Vorm.bx(v, -LANG / 2, HOOG - 2, -DIEP, LANG, 2, DIEP, hout[2])
	# een wit laken, met een rode rand die aan de voorkant omlaag hangt
	Vorm.bx(v, -LANG / 2 - 1, HOOG, -DIEP, LANG + 2, 1, DIEP, Color("#FFF8EA"))
	for x in range(-LANG / 2 - 1, LANG / 2 + 1):
		for y in 4: v.append({"x": x, "y": HOOG - 1 - y, "z": 0, "k": Color("#E5796A") if y == 3 or posmod(x, 8) == 0 else Color("#FFF8EA")})
	for z in range(-DIEP, 1): for y in 4: v.append({"x": LANG / 2 + 1, "y": HOOG - 1 - y, "z": z, "k": Color("#E5796A") if y == 3 or posmod(z, 8) == 0 else Color("#FFF8EA")})
	if not p.get("leeg", false):
		var k: Array = [Color("#F0B062"), Color("#DD9148"), Color("#F8CB88")]
		_brood(v, -11, -6, 7.5, 6.5, 5.5, k[1], k[2])            # het grootste, met het vlaggetje
		_brood(v, 1, -8, 4.2, 4.0, 3.2, k[0], k[2])
		_brood(v, 2, -3, 3.2, 3.0, 2.6, k[1], k[2])
		_brood(v, 9, -8.5, 5.4, 3.2, 2.4, k[1], k[2])
		_brood(v, 18, -8, 3.4, 3.4, 3.0, k[0], k[2])
		_brood(v, -19, -3, 2.8, 2.6, 2.4, k[0], k[2])
		_brood(v, -19, -9, 2.6, 2.8, 2.4, k[1], k[2])
	else: for i in 26: v.append({"x": Ruis.heel(i, 1, 4) % (LANG - 4) - LANG / 2 + 2, "y": HOOG + 1, "z": -DIEP + 1 + Ruis.heel(i, 2, 4) % (DIEP - 2), "k": Color("#DD9148")})
	return _nacht(Art.bak(v), [] if p.get("leeg", false) else [Vector2(-30, -60), Vector2(6, -56), Vector2(40, -50)], 86.0, 1.0)

static func vlag5(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 260)
	var g := VLAG
	v.st([[g.position.x - 3, g.end.y + 19], [g.position.x - 3, g.position.y - 5]], 2.4, R.HOUT, 1)
	v.vh([[g.position.x - 3, g.position.y - 2], [g.end.x + 8, g.position.y - 1], [g.end.x + 3, g.get_center().y - 0.5], [g.end.x + 8, g.end.y], [g.position.x - 3, g.end.y + 1]], R.KORAAL, 2)
	for y in range(g.position.y, g.end.y - 1): for x in range(g.position.x + 1, g.end.x - 1): v.kleur(x, y, Color("#5A4A62"))
	v.omlijn(6)
	var pl := _vel(v, g.position, [Vector2(20, 0)], 60.0, 1.0)
	for y in range(g.position.y, g.end.y - 1): for x in range(g.position.x + 1, g.end.x - 1): pl.img.set_pixel(x - g.position.x - pl.dx, y - g.position.y - pl.dy, Color("#2E2740"))
	if not p.get("licht", false): return pl
	for x in range(g.position.x, g.end.x): for y in range(g.position.y - 1, g.end.y): if x in [g.position.x, g.end.x - 1] or y in [g.position.y - 1, g.end.y - 1]: pl.img.set_pixel(x - g.position.x - pl.dx, y - g.position.y - pl.dy, Palet.LICHT if y == g.position.y - 1 else Palet.LICHT_D)
	return _gloed(pl, Rect2(Vector2.ZERO, g.size), 8)

## Een zacht schijnsel om `om` heen (pixels vanaf het voetpunt), achter de plaat.
static func _gloed(pl: Art.Plaat, om: Rect2, ver_: int, k := Palet.LICHT) -> Art.Plaat:
	var img := Image.create_empty(pl.img.get_width() + ver_ * 2, pl.img.get_height() + ver_ * 2, false, Image.FORMAT_RGBA8)
	for y in img.get_height(): for x in img.get_width():
		var q := Vector2(x + pl.dx - ver_ + 0.5, y + pl.dy - ver_ + 0.5)
		var d := Vector2(maxf(0.0, maxf(om.position.x - q.x, q.x - om.end.x)), maxf(0.0, maxf(om.position.y - q.y, q.y - om.end.y))).length()
		var a := snappedf(0.5 * (1.0 - d / ver_), 0.1)
		if a > 0.0: img.set_pixel(x, y, Color(k, a))
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(ver_, ver_))
	return Art.Plaat.new(img, pl.dx - ver_, pl.dy - ver_)

# ------------------------------------------------------------------ de lijn met lantaarntjes

static func lijn5(_p := {}) -> Art.Plaat:
	var v := Vel.new(276, 300)
	v.st([[STOK.x, STOK.y], [STOK.x, LIJN[3][1] - 6]], 3.4, R.HOUT, 2)
	v.ov(STOK.x, LIJN[3][1] - 8, 3.4, 3.4, R.OKER, 1)
	v.slinger(LIJN, 1.4, R.RIET, 4, {"lijn": false, "kant": false})
	return _vel(v, Vector2i.ZERO, LAMPIONNEN.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1] + 8)), 26.0, 0.9)

static func lampion5(p := {}) -> Art.Plaat:
	var k: Color = KLEUREN[p.get("kleur", 0)]
	var uit: bool = p.get("uit", false)
	var v := Vel.new(40, 40)
	var m := Vector2(20, 13)
	v.st([[m.x, 4], [m.x, 8]], 1.0, R.IJZER, 5)
	v.blok(m.x - 3, 7, m.x + 3, 9, R.HOUT, 5, {})
	for y in range(9, 19): for x in range(12, 28):
		var u := (Vector2(x + 0.5, y + 0.5) - m - Vector2(0, 1)) / Vector2(5.8, 5.2)
		if u.length() > 1.0: continue
		var c := k if posmod(x - 20, 3) != 0 else k.darkened(0.12)
		if u.length() < 0.55: c = Palet.LICHT
		v.kleur(x, y, c if not uit else Color(k.r * 0.34, k.g * 0.36, k.b * 0.56))
	v.blok(m.x - 2, 18, m.x + 2, 20, R.HOUT, 5, {})
	var pl := v.plaat(Vector2i(20, 4), func(_x: int, _y: int) -> float: return 3.0)
	return pl if uit else _gloed(pl, Rect2(-4, 6, 8, 8), 9, k)

## Warm licht op de stenen en over wie er zit: een brede vlek, met een stippelrand. Het ligt achter alles wat er staat.
static func schijnsel5(_p := {}) -> Art.Plaat:
	const B := Vector2i(236, 118)
	var img := Image.create_empty(B.x, B.y, false, Image.FORMAT_RGBA8)
	for y in B.y: for x in B.x:
		var q := (Vector2(x + 0.5, y + 0.5) - Vector2(B) * 0.5)
		var d := Vector2(q.x / 116.0, (q.y - q.x * 0.22) / 44.0).length()
		var a := floorf((0.46 * (1.0 - d)) * 10.0 + (0.5 if (x + y) % 2 == 0 else 0.0)) / 10.0
		if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, minf(a, 0.4)))
	return Art.Plaat.new(img, -B.x / 2, -B.y / 2)

# ------------------------------------------------------------------ wat er op en bij de tafel komt

## Een leeg bord, recht van voren. hout = waar de letters komen.
static func _bord(v: Vel, r: Rect2i, hout: Rect2i, rij: Array) -> void:
	v.blok(r.position.x, r.position.y, r.end.x, r.end.y, rij, 2, {"rond": 3.0})
	for y in range(hout.position.y - 1, hout.end.y): for x in range(hout.position.x - 1, hout.end.x): v.kleur(x, y, Color("#4A3A58") if x == hout.position.x - 1 or y == hout.position.y - 1 else Color("#2E2740"))

static func _hout(pl: Art.Plaat, voet: Vector2i, hout: Rect2i, licht: bool) -> Art.Plaat:
	for y in range(hout.position.y, hout.end.y): for x in range(hout.position.x, hout.end.x): pl.img.set_pixel(x - voet.x - pl.dx, y - voet.y - pl.dy, Color("#2E2740"))
	if not licht: return pl
	for x in range(hout.position.x - 1, hout.end.x + 1): for y in range(hout.position.y - 1, hout.end.y + 1):
		if not hout.has_point(Vector2i(x, y)): pl.img.set_pixel(x - voet.x - pl.dx, y - voet.y - pl.dy, Palet.LICHT if y < hout.position.y or x >= hout.end.x else Palet.LICHT_D)
	return _gloed(pl, Rect2(Vector2(hout.position - voet), hout.size), 9)

static func blad5(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	var kant: String = p.get("kant", "bord")
	var voet := Vector2i(BLAD.get_center().x, BLAD.end.y)
	if kant == "kopjes":                                       # plat op de tafel: je ziet de rand, en vijf glazen thee
		v.vh([[voet.x - 26, voet.y - 6], [voet.x - 20, voet.y - 13], [voet.x + 22, voet.y - 13], [voet.x + 27, voet.y - 6], [voet.x + 22, voet.y - 2], [voet.x - 22, voet.y - 2]], R.HOUT, 2)
		for q: Array in [[-13, -10], [2, -11], [15, -10], [-5, -5], [9, -5]]:
			v.blok(voet.x + q[0] - 3, voet.y + q[1] - 9, voet.x + q[0] + 4, voet.y + q[1], R.THEE, 2, {"rond": 1.0})
			v.blok(voet.x + q[0] - 3, voet.y + q[1] - 11, voet.x + q[0] + 4, voet.y + q[1] - 8, R.OKER, 1, {"lijn": false})
		v.omlijn(6)
		return _vel(v, voet, [Vector2(0, -30)], 56.0, 1.0)
	_bord(v, BLAD, BLADHOUT, R.HOUT)
	v.omlijn(6)
	return _hout(_vel(v, voet, [Vector2(0, -30)], 56.0, 1.0), voet, BLADHOUT, kant == "licht")

static func karretje5(_p := {}) -> Art.Plaat:
	var v := Vel.new(60, 60)
	for x: int in [16, 44]:
		v.ov(x, 47, 7, 7, R.HOUT, 4)
		v.ov(x, 47, 3, 3, R.OKER, 3)
	v.st([[46, 34], [57, 22]], 2.6, R.HOUT, 3)
	v.blok(6, 30, 52, 42, R.KORAAL, func(x: int, _y: int) -> int: return 2 if posmod(x, 12) < 6 else 4, {"rond": 2.0})
	v.blok(9, 24, 49, 31, R.BLIK, 1, {"rond": 2.0})              # de bakplaat, met drie stukken deeg
	for x: int in [17, 29, 41]: v.ov(x, 25, 4.6, 3.2, R.DEEG, 0, {})
	v.omlijn(6)
	return _vel(v, Vector2i(29, 54), [Vector2(10, -40)], 56.0, 0.9)

static func pakje5(p := {}) -> Art.Plaat:
	var v := Vel.new(60, 60)
	var open: bool = p.get("stand", "dicht") == "open"
	v.blok(16, 22, 44, 44, R.PETROL, 2, {"rond": 1.5})
	v.blok(28, 22, 32, 44, R.KORAAL, 3, {})
	if open:                                                   # het deksel ernaast, en er blinkt een klein gouden belletje in
		v.blok(18, 22, 42, 26, [R.HOUT[8]], 0, {"kant": false})
		v.vh([[42, 24], [54, 32], [50, 38], [40, 32]], R.PETROL, 3)
		v.ov(30, 20, 5.0, 5.0, R.GOUD, 1, {"bol": true})
		v.blok(23, 23, 37, 25, R.GOUD, 2, {"rond": 1.0})
		v.ov(30, 26, 1.6, 1.6, R.GOUD, 5)
	else:
		v.blok(14, 19, 46, 25, R.PETROL, 1, {"rond": 1.5})
		v.blok(28, 19, 32, 25, R.KORAAL, 2, {})
		for s: int in [-1, 1]:
			v.vh(Vel.vloeiend([[30, 19], [30 + s * 5, 10], [30 + s * 12, 10], [30 + s * 11, 17], [30, 19]]), R.KORAAL, 2)
		v.ov(30, 17.5, 2.8, 2.8, R.KORAAL, 3)
	v.omlijn(6)
	return _vel(v, Vector2i(30, 44), [Vector2(0, -40)], 60.0, 1.0)

const KLEUR := {"rood": Color("#FF8A6A"), "geel": Color("#FFD85C"), "blauw": Color("#6FB4FF")}
static func pakjebord5(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	var h := PAKJEHOUT
	var r := h.grow(4)
	var voet := Vector2i(h.get_center().x, r.end.y)
	for x: int in [h.position.x + 6, h.end.x - 7]: v.st([[x, r.position.y - 5], [x, r.position.y + 1]], 1.4, R.RIET, 3)
	_bord(v, r, h, R.HOUT)
	v.omlijn(6)
	return _hout(_vel(v, voet, [Vector2(0, -40)], 60.0, 1.0), voet, h, p.get("licht", false))

static func verfpot5(p := {}) -> Art.Plaat:
	var k: Color = KLEUR[p.get("kleur", "geel")]
	var v := Vel.new(50, 50)
	v.slinger([[12, 20], [14, 6], [25, 2], [36, 6], [38, 20]], 1.6, R.IJZER, 3)
	v.blok(11, 18, 39, 44, R.BLIK, func(x: int, _y: int) -> int: return 1 if x > 32 else 3 if x < 16 else 2, {"rond": 3.0})
	v.blok(11, 26, 39, 37, [k, k.lightened(0.15), k, k.darkened(0.12), k.darkened(0.24), k.darkened(0.3), k.darkened(0.4), k.darkened(0.5), k.darkened(0.6)], 2, {})
	v.ov(25, 18, 14, 5, R.BLIK, 1)
	v.omlijn(6)
	var pl := _vel(v, Vector2i(25, 44), [Vector2(0, -30)], 60.0, 1.0)
	for y in range(13, 24): for x in range(12, 39):              # de verf zelf: zoals hij straks op het bordje staat
		if ((Vector2(x + 0.5, y + 0.5) - Vector2(25, 18)) / Vector2(11.4, 3.4)).length() < 1.0: pl.img.set_pixel(x - 25 - pl.dx, y - 44 - pl.dy, k if y > 16 else k.lightened(0.25))
	return pl

## Een lantaarn op een stok: bij wie het pakje kan krijgen.
static func wielamp5(p := {}) -> Art.Plaat:
	var v := Vel.new(40, 70)
	v.st([[12, 64], [12, 12]], 2.6, R.HOUT, 3)
	v.st([[12, 13], [24, 13]], 2.0, R.HOUT, 3)
	v.st([[24, 13], [24, 18]], 1.0, R.IJZER, 3)
	v.blok(18, 18, 30, 21, R.IJZER, 3, {})
	v.blok(19, 21, 29, 32, R.OKER, 4, {})
	v.blok(18, 32, 30, 35, R.IJZER, 4, {})
	v.omlijn(6)
	var aan: bool = p.get("aan", true)
	var pl := _vel(v, Vector2i(12, 64), [Vector2(12, -38)] if aan else [], 40.0, 1.0)
	if not aan: return pl
	for y in range(22, 32): for x in range(20, 29): pl.img.set_pixel(x - 12 - pl.dx, y - 64 - pl.dy, Palet.LICHT if x in range(22, 27) and y in range(24, 30) else Palet.LICHT_D)
	return _gloed(pl, Rect2(7, -43, 10, 11), 14)

# ------------------------------------------------------------------ de toren, en de deur in het water

const RAMEN := [57, 46, 35, 25, 15]            ## zo hoog zitten ze boven de voet, van boven naar beneden: elke nacht een lager. Het onderste is dat van deze nacht
static func toren5(p := {}) -> Art.Plaat:
	var n: int = p.get("ramen", 1)
	var laag: bool = p.get("laag", false)
	var img := Image.create_empty(36, 80, false, Image.FORMAT_RGBA8)
	const M := Vector2i(18, 74)
	var aan := []
	if laag: aan = [RAMEN[4] - 7]
	else: for i in n: aan.append(RAMEN[i] if n > 1 else RAMEN[4])
	for i in aan.size():
		var hier: int = aan[i]
		var vol := laag or i == aan.size() - 1                   # waar hij nu is brandt het fel; waar hij was gloeit het na
		for y in 80: for x in 36:
			var a := snappedf((0.62 if vol else 0.3) * (1.0 - Vector2(x - M.x - 1, (y - M.y + hier) * 1.1).length() / 12.0) + (0.03 if (x + y) & 1 else -0.03), 0.1)
			if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, maxf(a, img.get_pixel(x, y).a)))
	for i in aan.size():
		var vol := laag or i == aan.size() - 1
		for y in range(-3, 4 if not laag else 1): for x in range(-2, 4):
			var rand: bool = x in [-2, 3] or y == -3
			img.set_pixel(M.x + x, M.y - int(aan[i]) + y, Color("#8A8FB8") if rand else (Palet.LICHT if vol else Palet.LICHT_D))
	return Art.Plaat.new(img, -M.x, -M.y)

const MUURLANG := 27                            ## voxels, van de poort het water in
const DEURVAN := 10                             ## daar begint de deur
static func zeemuur5(p := {}) -> Art.Plaat:
	var glim: int = p.get("glim", -1)
	var v: Array = []
	const S := [Color("#FFF7E8"), Color("#FBEEDA"), Color("#F3E1C6"), Color("#E6D0B1"), Color("#D2B897")]
	for i in MUURLANG:
		for y in range(-5, 21):
			var u := i - DEURVAN
			var in_deur := u >= 0 and u < 10 and y < (13 if u in [0, 9] else 15 if u in [1, 8] else 16) and y >= -2
			var rand := not in_deur and u >= -2 and u < 12 and y < 18 and y >= -2
			var k: Color = S[4] if posmod(y, 6) == 0 or posmod(i + (5 if posmod(floori(y / 6.0), 2) else 0), 11) == 0 else S[1] if Ruis.punt(i / 5, y / 6, 3) > 0.3 else S[2]
			if y < 1: k = Color("#8FA98C") if y > -2 else Color("#6D8F86")      # wier, tot waar het water komt
			if rand: k = S[0] if y > 0 else Color("#A9BFA0")
			if in_deur: k = [Color("#4FA6A0"), Color("#3F8E8C"), Color("#36797A")][posmod(u, 3)] if not y in [3, 11] else Color("#5D576E")
			v.append({"x": 0 if not in_deur else -1, "y": y, "z": -i - 1, "k": k})
		Vorm.bx(v, -4, 21, -i - 1, 6, 2, 1, S[0])
	var pl := Art.bak(v)
	var kieren := []
	for i in MUURLANG: for y in range(-2, 16):
		var u := i - DEURVAN
		if u >= 0 and u < 10 and (u in [0, 9] and y < 13 or u in [1, 8] and y in [13, 14] or u > 1 and u < 8 and y == 15 or u == 5): kieren.append(Vector2i(roundi((-1 - (-i - 1)) * 2.0), roundi(-1 - i - 1 - y * 2.0)))
	pl = _nacht(pl, [Vector2(28, -34)] if glim >= 0 else [], 20.0 + glim * 4.0, 0.7)
	# waar het water komt houdt de muur op, met een randje schuim
	for y in pl.img.get_height(): for x in pl.img.get_width():
		var q := Vector2i(x + pl.dx, y + pl.dy)
		var water := -q.x * 0.5 + 1.0 + (1.0 if posmod(q.x, 9) < 4 else 0.0)
		if q.y > water: pl.img.set_pixel(x, y, Color(0, 0, 0, 0))
		elif q.y > water - 1.0 and pl.img.get_pixel(x, y).a > 0.0 and posmod(q.x, 7) < 5: pl.img.set_pixel(x, y, Color("#A9C4E6"))
	if glim >= 0:
		var sterk: float = [0.35, 0.6, 0.85, 1.0, 0.85, 0.6][glim]
		for q: Vector2i in kieren: for s in 2: for t in 2:
			var w := q + Vector2i(s, t) - Vector2i(pl.dx, pl.dy)
			if Rect2i(Vector2i.ZERO, pl.img.get_size()).has_point(w) and pl.img.get_pixelv(w).a > 0.0: pl.img.set_pixelv(w, Color("#3F8E8C").lerp(Palet.LICHT, sterk) if sterk < 1.0 else Palet.LICHT)
		pl = _gloed(pl, Rect2(20, -44, 18, 22), 4 + int(sterk * 8.0), Palet.LICHT_D)
	return pl

# ------------------------------------------------------------------ de letters op de muur

const MINI := {
	"chaa": ["..L...", "......", "gg....", ".ggggg", "..gg..", ".g....", "g.....", ".gggg."],
	"djiem": ["gg....", ".ggggg", "..gg..", ".g....", "g..L..", ".gggg."],
	"dhaal": ["..L..", ".....", "..g..", "...g.", "....g", "gggg."],
	"faa": ["......L.", "........", ".....gg.", "g....g.g", "g.....gg", ".gggggg."],
}
static func letterlicht(p := {}) -> Art.Plaat:
	var rijen: Array = MINI[p.get("wie", "chaa")]
	var k: int = p.get("beeld", 0)
	const M := Vector2i(10, 10)
	var img := Image.create_empty(21, 21, false, Image.FORMAT_RGBA8)
	for y in 21: for x in 21:
		var a := snappedf(0.62 * pow(maxf(0.0, 1.0 - Vector2(x - M.x, (y - M.y) * 1.12).length() / [8.8, 9.8, 8.0][k]), 1.15) + (0.03 if (x + y) & 1 else -0.03), 0.1)
		if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, a))
	var hoek := M - Vector2i(rijen[0].length() / 2, rijen.size() / 2)
	for j in rijen.size(): for i in rijen[j].length():
		if rijen[j][i] != ".": img.set_pixelv(hoek + Vector2i(i, j), Palet.LICHT if rijen[j][i] == "L" else Color("#FFE27A") if j < 3 or k == 1 else Color("#FFCB52"))
	return Art.Plaat.new(img, -M.x, -M.y)

# ------------------------------------------------------------------ Dana, met iets op haar neus

static func dana5(p := {}) -> Art.Plaat:
	var i: int = p.get("beeld", 0)
	var maat: float = p.get("maat", 1.0)
	var pl := Dolfijn.springt({"beeld": i, "nacht": true, "maat": maat})
	# haar neus op de boog, zoals in dolfijn.gd, en wat ze draagt daar net voor
	var c := Curve2D.new()
	var b: Array = Dolfijn.BOOG
	c.add_point(b[0] * maat, Vector2.ZERO, (b[1] - b[0]) * maat)
	c.add_point(b[3] * maat, (b[2] - b[3]) * maat, Vector2.ZERO)
	var heel := c.get_baked_length()
	var neus := lerpf(8.0 * maat, heel + 15.0 * maat, i / 5.0)
	if i == 0 or i > 3: return pl                  # onder water
	var hier := c.sample_baked(clampf(neus, 0.0, heel))
	var verder := (c.sample_baked(clampf(neus + 2.0, 0.0, heel)) - c.sample_baked(clampf(neus - 2.0, 0.0, heel))).normalized()
	var bal: bool = p.get("mee", "bal") == "bal"
	var m := (hier + verder * (4.0 if bal else 6.0) * maat + Vector2(0, -1)).round()
	var straal := 3.4 if bal else maxf(3.0, 5.0 * maat)
	var uit := Image.create_empty(76, 60, false, Image.FORMAT_RGBA8)
	const MIDDEN := Vector2i(38, 42)
	uit.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), MIDDEN + Vector2i(pl.dx, pl.dy))
	for y in range(-9, 10): for x in range(-9, 10):
		var q := Vector2(x, y)
		var k := Color(0, 0, 0, 0)
		if bal:
			if q.length() <= straal: k = Color("#FFF1B8") if (q - Vector2(1, -1)).length() < 1.2 else Color("#F9CF55") if q.length() < 2.4 else Color("#E9AC36")
			elif q.length() <= straal + 1.1: k = Color("#5A3A2A")
		else:
			var s := int(straal)
			if absi(x) <= s and absi(y) <= s - 1: k = Color("#F07A66") if absi(x) <= 0 or absi(y + 1) <= 0 else Color("#5FA79C") if x < s - 1 else Color("#86CDBE")
			elif absi(x) <= s + 1 and absi(y) <= s: k = Color("#141A3C")
			if y in [-s - 1, -s] and absi(x) in [1, 2]: k = Color("#FF9B84")      # de strik
		var w := MIDDEN + Vector2i(m) + Vector2i(x, y)
		if k.a > 0.0 and Rect2i(Vector2i.ZERO, uit.get_size()).has_point(w): uit.set_pixelv(w, k)
	return Art.Plaat.new(uit, -MIDDEN.x, -MIDDEN.y)

# ------------------------------------------------------------------ de zakken meel, om tussen te slapen

const VACHT := [Color("#C9CBEA"), Color("#AEB1DC"), Color("#8E92C8"), Color("#6F73AC")]            ## jij, in de nacht
const STIPJE := [Color("#9A7A98"), Color("#7E6086"), Color("#624A72"), Color("#D59C9C")]           ## en Stip
static func zakken5(p := {}) -> Art.Plaat:
	var stand := str(p.get("stand", ""))
	var v := Vel.new(110, 64)
	var zak := func(x: float, y: float, b: float, h: float, plat: float) -> void:
		v.vh(Vel.vloeiend([[x - b * 0.85, y], [x - b, y - h * 0.4], [x - b * 0.8, y - h * 0.82 + plat], [x - b * 0.5, y - h], [x + b * 0.5, y - h], [x + b * 0.8, y - h * 0.82 + plat], [x + b, y - h * 0.4], [x + b * 0.85, y], [x, y + 2], [x - b * 0.85, y]]), R.JUTE, func(px: int, py: int) -> int: return 4 if px < x - b * 0.55 else 1 if px > x + b * 0.45 else 2 + (1 if (px * 3 + py * 5) % 17 == 0 else 0))
		v.vh(Vel.vloeiend([[x - 5, y - h + 1], [x - 8, y - h - 6], [x, y - h - 4], [x + 8, y - h - 6], [x + 5, y - h + 1], [x - 5, y - h + 1]]), R.JUTE, 2)      # dichtgebonden, met een oortje
		v.st([[x - 5, y - h + 1], [x + 5, y - h + 1]], 1.6, R.KORAAL, 3)
	zak.call(22.0, 46.0, 18.0, 30.0, 0.0)
	zak.call(86.0, 46.0, 18.0, 28.0, 0.0)
	if stand == "":
		v.omlijn(6)
		zak.call(54.0, 54.0, 21.0, 25.0, 1.0)
		v.omlijn(6)
		return _vel(v, Vector2i(55, 56), [Vector2(26, -44)], 74.0, 0.75)
	v.omlijn(6)
	var pl := _vel(v, Vector2i(55, 56), [Vector2(26, -44)], 74.0, 0.5)
	var img := Image.create_empty(110, 64, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(55 + pl.dx, 56 + pl.dy))
	var adem := 0 if stand == "slaapt0" else 1
	_kopje(img, Vector2(43, 33 - adem), VACHT, true)
	_kopje(img, Vector2(67, 35 - (1 - adem)), STIPJE, false)
	var voor := Vel.new(110, 64)                              # de voorste zak ligt als een deken voor jullie
	voor.vh(Vel.vloeiend([[29, 53], [26, 45], [34, 40], [54, 38], [74, 40], [83, 45], [80, 53], [54, 57], [29, 53]]), R.JUTE, func(px: int, py: int) -> int: return 4 if px < 36 else 1 if py < 42 else 2 + (1 if (px * 3 + py * 5) % 17 == 0 else 0))
	voor.vh(Vel.vloeiend([[80, 47], [88, 43], [87, 49], [89, 54], [80, 50], [80, 47]]), R.JUTE, 2)
	voor.st([[80, 46], [80, 51]], 1.6, R.KORAAL, 3)
	voor.omlijn(6)
	var vp := _vel(voor, Vector2i(55, 56), [Vector2(26, -44)], 74.0, 0.6)
	img.blend_rect(vp.img, Rect2i(Vector2i.ZERO, vp.img.get_size()), Vector2i(55 + vp.dx, 56 + vp.dy))
	return Art.Plaat.new(img, -55, -56)

## Een kopje dat slaapt, met dichte ogen: het konijn met zijn oren achterover op de zak, of Stip met haar grote ronde oren.
static func _kopje(img: Image, m: Vector2, k: Array, konijn: bool) -> void:
	var rand := Color("#2A2A55")
	var delen: Array = [[m, 10.5, 8.5, 0]]
	if konijn: delen = [[m + Vector2(-9, -9), 3.6, 9.5, 1, -0.75], [m + Vector2(-1, -13), 3.6, 9.5, 1, -0.2]] + delen
	else: delen = [[m + Vector2(-9, -8), 6.4, 6.4, 1], [m + Vector2(9, -8), 6.4, 6.4, 1]] + delen
	for ronde in 2: for d: Array in delen:
		for y in range(-24, 24): for x in range(-24, 24):
			var q := Vector2(x, y).rotated(-float(d[4]) if d.size() > 4 else 0.0)
			var ver := Vector2(q.x / (d[1] + (1.0 if ronde == 0 else 0.0)), q.y / (d[2] + (1.0 if ronde == 0 else 0.0))).length()
			if ver > 1.0: continue
			var w := Vector2i((d[0] + Vector2(x, y)).round())
			if not Rect2i(0, 0, img.get_width(), img.get_height()).has_point(w): continue
			var kl: Color = rand
			if ronde == 1:
				kl = k[0] if x - y > d[1] * 0.7 else k[1] if x - y > -d[1] * 0.8 else k[2]
				if d[3] == 1 and Vector2(q.x / (d[1] * 0.5), q.y / (d[2] * 0.62)).length() < 1.0: kl = Color("#C98FA6") if konijn else k[3]
			img.set_pixelv(w, kl)
	for s: int in [-1, 1]:                                     # dichte ogen: twee boogjes omlaag
		for q: Vector2i in [Vector2i(-2, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 0)]: img.set_pixelv(Vector2i(m) + Vector2i(s * 5, 0) + q, rand)
	for q: Vector2i in [Vector2i(0, 3), Vector2i(1, 3), Vector2i(-1, 3), Vector2i(0, 4)]: img.set_pixelv(Vector2i(m) + q, Color("#E58FA0"))
