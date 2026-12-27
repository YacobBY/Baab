# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De poort zelf: twee deuren van groen hout, laag en breed, met op allebei samen een koperen haak: de letter diepe Haa. En het bord erboven, en het water dat eronderdoor klotst.
##   poort({"stand": "dicht"})      dicht, rammel0 en rammel1, kier, half, open: dan zie je de steiger, met iets op een blok onder een zeil; leeg = open, zonder de boot (die is dan een los ding: boot.gd)
##   haak({"stand": "dof"})         dof, glimt, blinkt (er loopt een glimp over), los0 en los1 (hij springt eraf)
##   adem({"maat": 1})              een vlek adem op het koper, 0 tot 2; doorzichtig
##   plas({"beeld": 0})             het water voor de poort, 0 tot 3; hoog: 1 = er komt een golf
##   bord({"licht": false})         van binnen 62 bij 26, leeg en donker: het spel tekent er de letters op
##   zonlicht({})                   het licht dat door de open poort over het water en de grond valt
## De lijn van de haak komt uit spel/kern/letters.json (haa_dik_los). Verandert die daar, bak dan opnieuw.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const TuinLicht := preload("res://plekken/tuin/licht.gd")
const Letters := preload("res://plekken/markt/letters.gd")
const Achter := preload("res://plekken/zeepoort/achter.gd")
const Boot := preload("res://plekken/zeepoort/boot.gd")
const M := preload("res://plekken/zeepoort/maten.gd")
const R := preload("res://plekken/zeepoort/rijen.gd")

const VOET := Vector2i(M.HART, M.GROND)
const LETTER := "haa_dik_los"
const S := 0.42                        ## kunstpixels per letterhonderdste
const NUL := Vector2(M.HART - 34.5, 186)       ## waar (0, 0) van de letter ligt, op de plek
static func licht(_x: int, _y: int) -> float: return 0.0
static func vak() -> Rect2: return Letters.vak(LETTER, S, NUL)

static func poort(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new(270, 270)
	var weg: float = {"kier": 0.12, "half": 0.5, "open": 0.82, "leeg": 0.82}.get(stand, 0.0)      # zover is elke deur opengedraaid
	if weg > 0.0:
		_uitzicht(v)
		if stand != "leeg": Boot.schilder(v, "zeil")
	for k: int in [-1, 1]: _deur(v, k, weg, {"rammel0": -1, "rammel1": 1}.get(stand, 0))
	for y in 270: for x in 270: if v.vol(x, y) and not Achter.in_poort(x + 0.5, y + 0.5): v.wis(x, y)
	return v.plaat(VOET, licht)

## Een deur. Hij draait van ons af: dan wordt hij smaller, en zijn onderkant komt iets hoger.
static func _deur(v: Vel, k: int, weg: float, rammel: int) -> void:
	var breed := M.HALF * (1.0 - weg)
	for y in range(M.BOOG - M.TOP, M.GROND):
		for i in ceili(breed):
			var x := M.HART + k * (M.HALF - i) - (1 if k > 0 else 0)
			var u := M.HALF - (i + 0.5) * M.HALF / breed          # zover van het midden zat dit stukje toen hij dicht was
			var yy := y - (i / breed) * 8.0 * weg * clampf((y - M.BOOG) / float(M.GROND - M.BOOG), 0.0, 1.0)      # onderaan loopt hij weg naar achteren
			var bron := _hout(k * u, y + 0.5, rammel)
			if bron.is_empty(): continue
			if bron[0] is Color:
				if weg == 0.0: v.kleur(x, roundi(yy), bron[0])
				else: v.zet(x, roundi(yy), R.POORT, 6)
			else: v.zet(x, roundi(yy), bron[0], bron[1] + (2 if weg > 0.0 and k < 0 else 1 if weg > 0.0 else 0) + (3 if i >= ceili(breed) - 1 and weg > 0.0 else 0))

const KIER := Color("#2B3C46")          ## door de kieren zie je het donker, en onderaan het water

## Het hout, gezien van voren: [rij, toon], of [Color] in een kier. x vanaf het midden.
static func _hout(x: float, y: float, rammel: int) -> Array:
	var onder := M.GROND - 5.0 - (1.0 if rammel != 0 else 0.0)
	if y > onder: return [KIER]                                    # eronderdoor komt het water
	if y > onder - 1.0: return [R.POORT, 7]
	if absf(x) < 0.7 + 0.8 * absi(rammel): return [KIER]
	var u := absf(x) - 1.0
	var q := y - M.BOOG
	for b: float in [4.0, 50.0]:                                   # twee dwarsbalken, met koppen van spijkers
		if q > b and q < b + 9.0:
			if absf(fposmod(u, 14.0) - 7.0) < 1.1 and absf(q - b - 4.5) < 1.1: return [R.IJZER, 4]
			return [R.POORT, 1 if q < b + 1.4 else 5 if q > b + 7.6 else 2 + (1 if Ruis.punt(int(x + 90) / 7, int(q), 3) < 0.2 else 0)]
	var plank := floori(u / 9.5)
	var f := fposmod(u, 9.5)
	if f < 1.0 and plank > 0: return [R.POORT, 6]
	var n := Ruis.punt(floori((y + plank * 7) / 11.0), int(x + 90), 17)
	var nat := 1 if y > M.GROND - 22 + 6 * Ruis.punt(plank, 3, 8) else 0      # onderaan is hij donker van het zout
	return [R.POORT, 3 + (plank + (1 if x > 0 else 0)) % 2 + nat + (1 if n < 0.14 else -1 if n > 0.93 else 0) + (1 if f > 8.4 else -1 if f < 2.0 else 0)]

## Wat je door de open poort ziet: licht dat laag over de zee komt, en een steiger.
static func _uitzicht(v: Vel) -> void:
	const KUST := 196
	for y in range(M.BOOG - M.TOP, M.GROND):
		for x in range(M.HART - M.HALF, M.HART + M.HALF):
			if not Achter.in_poort(x + 0.5, y + 0.5): continue
			if y < KUST: v.kleur(x, y, [Color("#CFE0EA"), Color("#E0E7E6"), Color("#F0EBDC"), Color("#FCEDD0"), Color("#FFF1C8")][clampi(Vel.trap((y - 148) / 10.0, x, y), 0, 4)])
			else:
				var diep := y - KUST
				var glim := Ruis.punt(floori((x + Ruis.heel(y, 1, 3) % 9) / (4.0 + diep / 5.0)), y, 8)
				v.zet(x, y, R.ZEE, clampi(1 + diep / 9 - (2 if glim > 0.86 else 0) + (1 if glim < 0.08 else 0), 0, 5))
	# de steiger: hij komt onder de poort door, en loopt van ons weg
	for y in range(218, M.GROND):
		var u := (y - 218) / float(M.GROND - 218)
		for x in range(int(lerpf(96, 84, u)), int(lerpf(190, 198, u))):
			var plank := floori((y - 218) / 5.0)
			var naad := posmod(y - 218, 5) == 4
			v.zet(x, y, R.HOUT, 5 if naad else 2 + (1 if Ruis.punt(x / 9 + plank * 5, plank, 6) < 0.3 else 0) + (1 if Ruis.punt(x, y, 4) < 0.05 else 0) - (1 if posmod(y - 218, 5) == 0 else 0))
	for x: int in [97, 189]: v.blok(x - 2, 208, x + 2, 224, R.HOUT, 3, {})

# ------------------------------------------------------------------ de haak

## Een ronde koperen haak, precies op de lijn van de letter: boven een streep die in de muur van de linkerdeur begint, en dan een grote bocht.
static func haak(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dof")
	var rij: Array = R.DOF if stand == "dof" else R.KOPERGLANS
	var v := Vel.new(270, 280)
	var l := Array(Letters.lijn(LETTER, S, NUL))
	var hart := vak().get_center()
	if stand.begins_with("los"):                                 # hij springt los, en draait om zijn bout
		var om: Vector2 = l[0]
		var a: float = {"los0": 0.22, "los1": 0.5}[stand]
		l = l.map(func(q: Vector2) -> Vector2: return om + (q - om).rotated(a))
	var punten := l.map(func(q: Vector2) -> Array: return [q.x, q.y])
	const DIK := Letters.DIK * S
	var kader := Vel._kader(punten).grow(DIK + 2.0)
	# zijn schaduw op het hout
	v._vorm(Rect2(kader.position + Vector2(-2, 3), kader.size), func(q: Vector2) -> bool: return Vel.tot_lijn(q - Vector2(-2, 3), punten) <= DIK - 0.6, R.POORT, 7, {"kant": false, "lijn": false})
	# het koper zelf: rond, dus het licht loopt over de lijn heen
	for y in range(int(kader.position.y), int(kader.end.y) + 1):
		for x in range(int(kader.position.x), int(kader.end.x) + 1):
			var q := Vector2(x + 0.5, y + 0.5)
			var beste := INF
			var dicht := Vector2.ZERO
			for i in punten.size() - 1:
				var c := Geometry2D.get_closest_point_to_segment(q, l[i], l[i + 1])
				if c.distance_squared_to(q) < beste:
					beste = c.distance_squared_to(q)
					dicht = c
			beste = sqrt(beste)
			if beste > DIK: continue
			var op := (q - dicht).dot(Vector2(0.45, -0.89)) / DIK      # licht van rechtsboven
			var t := 2 if op > 0.2 else 3 if op > -0.35 else 4
			if op > 0.45 and beste < DIK * 0.82: t = 1
			if stand != "dof" and op > 0.3 and op < 0.72: t = 0
			if beste > DIK - 1.0: t = 6 if op < 0.4 else 5
			if stand == "dof" and Ruis.vlek(x * 1.3, y * 1.3, 5.0, 7) > 0.62: t += 1
			if stand == "blinkt" and absf((q - hart).dot(Vector2(0.7, 0.7)) + 6.0) < 4.0 and t < 5: t = 0
			v.zet(x, y, rij, t)
	# de bout waar hij aan vastzit
	v.ov(l[0].x, l[0].y, 5.4, 5.4, rij, 3, {"bol": true})
	v.ov(l[0].x, l[0].y, 1.8, 1.8, rij, 6, {"kant": false, "lijn": false})
	return v.plaat(VOET, licht)

const ADEM := [11.0, 17.0, 24.0]
static func adem(p := {}) -> Art.Plaat:
	var r: float = ADEM[p.get("maat", 1)]
	var n := int(r) * 2 + 6
	var img := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	for y in n: for x in n:
		var q := Vector2(x + 0.5 - n * 0.5, (y + 0.5 - n * 0.5) * 1.12)
		var d := q.length() / r + (Ruis.vlek(x * 1.0, y * 1.0, 6.0, 5) - 0.5) * 0.24
		var a := floorf(0.86 * minf(1.0, (1.0 - d) * 2.4) * 6.0 + (0.5 if (x + y) % 2 == 0 else 0.0)) / 6.0
		if a > 0.0: img.set_pixel(x, y, Color(0.97, 0.98, 1.0, minf(a, 0.84)))
	return Art.Plaat.new(img, -n / 2, -n / 2)

# ------------------------------------------------------------------ het water, en het licht

static func plas(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var hoog: float = p.get("hoog", 0.0)
	var v := Vel.new(270, 300)
	for y in range(M.GROND - 5, M.GROND + 34):
		for x in range(40, 240):
			var diep := y + 0.5 - M.GROND
			if diep < 0.0 and not Achter.in_poort(x + 0.5, y): continue
			var rand := (Vector2(x + 0.5 - M.HART, maxf(0.0, diep)) / Vector2(66.0 + 9.0 * hoog, 21.0 + 8.0 * hoog + sin(k * PI / 2.0))).length() + (Ruis.vlek(x * 1.0 + k * 0.8, y * 2.2, 8.0, 5) - 0.5) * 0.22
			if rand > 1.0: continue
			if rand > 0.93 or diep < 1.0 and diep >= 0.0 and posmod(x + k * 3, 11) < 6: v.kleur(x, y, Color("#F7FCFF"))      # een randje schuim
			else:
				var golf := fposmod(diep * 0.55 + sin(x * 0.09 + k * PI / 2.0) * 0.9 - k * 0.5, 4.0)
				v.zet(x, y, R.GRIJS, 2 if golf < 0.7 else 5 if diep < 0.0 else 4 if rand < 0.55 else 3)
	return v.plaat(M.PLAS, licht)

static func zonlicht(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(270, 336 - M.MUUR, false, Image.FORMAT_RGBA8)
	for y in range(M.MUUR, 336):
		for x in 270:
			var a := 0.0
			if y < M.GROND:
				if Achter.in_poort(x + 0.5, y + 0.5): continue
				var buiten := Vector2(maxf(0.0, absf(x + 0.5 - M.HART) - M.HALF), maxf(0.0, M.BOOG - M.TOP * sqrt(maxf(0.0, 1.0 - pow((x + 0.5 - M.HART) / M.HALF, 2.0))) - y)).length()
				a = 0.5 * maxf(0.0, 1.0 - buiten / 13.0)
			else:
				var u := (y - M.GROND) / float(336 - M.GROND)
				a = 0.62 * (1.0 - u * u) * clampf((M.HALF + u * 46.0 - absf(x + 0.5 - M.HART)) / (3.0 + u * 14.0), 0.0, 1.0)
			a = floorf(a * 7.0 + (0.5 if (x + y) % 2 == 0 else 0.0)) / 7.0
			if a > 0.0: img.set_pixel(x, y - M.MUUR, Color(Color("#FFF0C2"), a))
	return Art.Plaat.new(img, -M.HART, M.MUUR - M.GROND - 1)

# ------------------------------------------------------------------ het bord

static func bord(p := {}) -> Art.Plaat:
	const RAND := 6
	var r := M.BORD
	var t := Penseel.new(r.size.x + RAND * 2, r.size.y + RAND * 2)
	for x: int in [12, r.size.x - 17]: t.bk(RAND + x, RAND + r.size.y - 2, RAND + x + 5, RAND + r.size.y + 3, R.HOUT, {"toon": 5})
	t.bk(RAND, RAND, RAND + r.size.x, RAND + r.size.y, R.HOUT, {"toon": 3, "rond": 2})
	Spullen._nerf(t, Rect2i(RAND, RAND, r.size.x, r.size.y), R.HOUT, 9, 31)
	var h := Rect2i(M.HOUT.position - r.position + Vector2i(RAND, RAND), M.HOUT.size)
	t.bk(h.position.x - 1, h.position.y - 1, h.end.x, h.end.y, [R.HOUT[7]], {"lijn": false, "glad": true})
	t.bk(h.position.x, h.position.y, h.end.x, h.end.y, [Spullen.BORD], {"lijn": false, "glad": true})
	for q: Vector2i in [Vector2i(2, 2), Vector2i(r.size.x - 3, 2), Vector2i(2, r.size.y - 3), Vector2i(r.size.x - 3, r.size.y - 3)]: t.stip([[RAND + q.x, RAND + q.y]], R.KOPERGLANS[4])
	return TuinLicht.bord(t, Vector2i(RAND, RAND) + VOET - r.position, h, p.get("licht", false))
