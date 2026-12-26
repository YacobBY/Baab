# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kasten vol boeken, met houten boekensteunen ertussen: een rechte plank omlaag, en onderaan een voet die naar links wegkromt en omhoog krult. Ze houden de boeken recht, en ze hebben de vorm van de letter Laam.
## (Eerst waren het laarzen, en zo heten de dingen nog: laars en laarzen. Een laars paste niet echt op de plank.)
##   Kast.wand(v, o)                  alles wat nooit beweegt, op doek v, o rijen lager
##   Kast.laarzen({})                 de andere boekensteunen, samen een plaat: ze wippen tegelijk
##   Kast.laars({"stand": "om"})      de boekensteun die de letter Laam is
##   Kast.boeken({"val": 2})          de boeken die hij rechtop houdt: 0 staan, tot 4 liggen allemaal
const Vel := preload("res://plekken/werkplaats/vel.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
static var Zaal = load("res://plekken/leeszaal/zaal.gd")      # niet met preload: de zaal gebruikt deze kast zelf ook

const KLEUREN := [[R.BLAUW, 5], [R.TEAL, 5], [R.KAFT, 4], [R.ROOD, 5], [R.GROEN, 5], [R.GOUD, 5], [R.BLAUW, 6], [R.KERS, 4], [R.STEEN, 4], [R.TEAL, 6], [R.LAK, 5], [R.NACHT, 5], [R.GROEN, 6], [R.KAFT, 5]]

## Staat er in de vakken naast het raam en de deur een kast? Boven rij 92 overal; daaronder niet in de nis en niet bij de deur.
static func _vrij(x: float, y: float) -> bool:
	return y >= M.NIS[1] and (x >= M.NIS[0] and x < M.NIS[2] or x >= M.DEURNIS[0])

static func wand(v: Vel, o: int) -> void:
	for y in range(-o, M.VLOER):
		for x in v.b:
			if _vrij(x + 0.5, y): continue
			var t := 7                                                          # de achterkant van de kast
			var toon: int = t + int(Ruis.punt(x / 3, y / 9, 4) < 0.2)
			v.zet(x, y + o, R.NOOT, toon)
	for i in M.PLANKEN.size():
		var onder: int = M.PLANKEN[i]
		var boven: int = M.PLANKEN[i - 1] + M.PLANK if i > 0 else -o
		for k in M.STIJLEN.size():
			var x0: int = M.STIJLEN[k] + 4
			var x1: int = M.STIJLEN[k + 1] if k + 1 < M.STIJLEN.size() else 270
			if _vrij((x0 + x1) * 0.5, onder): continue
			_rij(v, o, x0, x1, boven, onder, i * 7 + k)
	_vak(v, o, M.PLANKEN[-1] + M.PLANK, M.VLOER)
	for y0: int in M.PLANKEN:                                                  # de planken, met een lichte bovenrand en een schaduw eronder
		for x in v.b:
			if _vrij(x + 0.5, y0): continue
			for d in M.PLANK + 2:
				if d < M.PLANK: v.zet(x, y0 + d + o, R.NOOT, [1, 3, 4][d])
				else: v.tint(x, y0 + d + o, 1)
	for q: Array in M.LAARZEN_BOVEN: steun(v, q[0], q[1] + o)
	for x0: int in M.STIJLEN:
		for y in range(-o, M.VLOER):
			for d in 4:
				if _vrij(x0 + d + 0.5, y): continue
				v.zet(x0 + d, y + o, R.NOOT, [4, 2, 3, 5][d])
			if not _vrij(x0 + 4.5, y) and x0 + 4 < 270: v.tint(x0 + 4, y + o, 1)

## Onderin: dichte deurtjes, met een knopje.
static func _vak(v: Vel, o: int, y0: int, y1: int) -> void:
	for k in M.STIJLEN.size():
		var x0: int = M.STIJLEN[k] + 4
		var x1: int = M.STIJLEN[k + 1] if k + 1 < M.STIJLEN.size() else 270
		if _vrij((x0 + x1) * 0.5, y0): continue
		for y in range(y0, y1): for x in range(x0, x1):
			var rand := mini(mini(x - x0, x1 - 1 - x), mini(y - y0, y1 - 1 - y))
			v.zet(x, y + o, R.NOOT, 5 if rand == 0 else 3 if rand < 3 else 5 if rand == 3 else 4)

## Een plank vol boeken. Waar een boekensteun staat blijft het leeg.
static func _rij(v: Vel, o: int, x0: int, x1: int, boven: int, onder: int, zaad: int) -> void:
	var x := x0 + 1
	var n := 0
	var ernaast := 0                     # zoveel boeken staan er nu tegen een steun aan: daar zit geen gaatje tussen
	var ruim := onder - boven
	while x < x1 - 2:
		var bezet := false
		for q: Array in M.LAARZEN + M.LAARZEN_BOVEN + [[M.LAARS.x, M.LAARS.y], [M.BOEKEN.x, M.BOEKEN.y]]:
			if q[1] == onder and x + 6 > q[0] - 9 and x < q[0] + 9:
				x = q[0] + 9
				ernaast = 3
				bezet = true
		if bezet: continue
		var r := Ruis.punt(n, zaad, 31)
		var dik := 3 + int(Ruis.punt(n, zaad, 32) * 4.4)
		var hoog := mini(ruim - 4, 15 + int(Ruis.punt(n, zaad, 33) * 10.0))
		var kleur: Array = KLEUREN[int(Ruis.punt(n, zaad, 34) * 0.999 * KLEUREN.size())]
		n += 1
		if x + dik > x1 - 1: break
		ernaast -= 1
		if ernaast < 0 and r < 0.07:                                                             # een gaatje
			x += 4
			continue
		if ernaast < 0 and r < 0.15 and x + 17 < x1:                                             # een stapeltje dat ligt
			for k in 3:
				var kl: Array = KLEUREN[(int(r * 1000.0) + k * 5) % KLEUREN.size()]
				var lang := 15 - (k * 5 + zaad) % 4
				for yy in 4: for xx in lang: v.zet(x + xx, onder - 1 - k * 4 - yy + o, R.STEEN if xx == 0 and yy in [1, 2] else kl[0], 3 if xx == 0 and yy in [1, 2] else kl[1] + (1 if yy == 0 else -1 if yy == 3 else 0))
			x += 17
			continue
		boek(v, x, onder + o, dik, hoog, kleur, int(r * 100.0))
		x += dik

## Een boek, op zijn rug gezien: `x` links, `onder` de plank. Twee streepjes of een rondje erop, nooit letters.
static func boek(v: Vel, x: int, onder: int, dik: int, hoog: int, kleur: Array, soort: int) -> void:
	for y in range(onder - hoog, onder):
		for xx in dik:
			var t: int = kleur[1] + (1 if xx == 0 else -1 if xx == dik - 1 else 0)
			var h := y - onder + hoog
			if h == 0: t -= 1
			elif soort % 3 == 0 and h in [3, hoog - 4] and xx > 0: t -= 2
			elif soort % 3 == 1 and h in [4, 5, 6] and xx > 0 and xx < dik - 1: t -= 3
			elif y == onder - 1: t += 1
			v.zet(x + xx, y, kleur[0], t)

# ------------------------------------------------------------------ de boekensteunen

## De lijn die het kind schrijft, van boven langs de plank naar de voet (spel/kern/letters.json, laam_los: x naar rechts, y omhoog, in letterhonderdsten). De steun is om deze lijn heen gezaagd,
## dus de letter met ogen past er precies overheen: `laars.vak` in leeszaal.json, en test_leeszaal.gd en test_moenier.gd meten het na.
const LAAM := [[95.0, 161.0], [97.0, 110.0], [106.0, 57.0], [107.0, 4.0], [60.0, -21.0], [20.0, -3.0], [29.0, 47.0]]
const LETTERDIK := 10.5             ## de halve lijn van de letter met ogen (LetterFiguur.DIK)
const HOOG := 26.0                  ## zo hoog is de steun die een letter wordt, in kunstpixels: hoger past niet op een plank
const KLEINER := 24.0               ## en de andere

## De omtrek: [x, zo hoog boven de plank], bij een steun van HOOG. Rechts is hij recht: daar staan de boeken tegenaan. Onder staat hij plat.
const OMTREK := [[1.8, 26.0], [6.4, 26.0], [7.6, 25.0], [8.0, 23.0], [8.0, 0.0], [-3.6, 0.0], [-6.2, 1.2], [-7.6, 3.6], [-7.8, 7.0], [-7.0, 10.4], [-5.4, 12.0], [-3.4, 11.2], [-3.0, 9.4], [-4.0, 7.2], [-3.4, 5.0], [-1.4, 4.0],
	[1.0, 4.6], [2.6, 7.0], [2.8, 12.0], [2.0, 19.0]]

## Een houten boekensteun. (x, onder) = midden onder.
static func steun(v: Vel, x: float, onder: float, hoog := KLEINER) -> void:
	var s := hoog / HOOG
	var op := func(q: Array) -> Array: return [x + q[0] * s, onder - q[1] * s]
	v.vh(OMTREK.map(op), R.HOUT, 1)
	# nerf: lange lijnen die met de plank mee omlaag lopen, en met de voet mee de bocht om
	for lijn: Array in [[[5.6, 23.6], [6.2, 14.0], [6.0, 5.4], [3.4, 2.2], [-2.6, 1.8], [-5.8, 4.4], [-5.6, 9.6]], [[3.6, 22.0], [4.2, 13.0], [4.0, 7.4]]]:
		v.st(Vel.vloeiend(lijn.map(op)), 0.9, R.HOUT, 3, {"kant": false, "lijn": false})
	v.ov(x + 4.4 * s, onder - 17.6 * s, 1.3 * s, 1.8 * s, R.HOUT, 4, {"kant": false, "lijn": false})      # een knoest

static func laarzen(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	for q: Array in M.LAARZEN: steun(v, q[0], q[1])
	v.omlijn(6)
	return v.plaat(Vector2i(135, 214), Zaal.licht)

## stand: "" hij staat; "schuin" hij kantelt; "om" hij ligt op zijn kant.
static func laars(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "")
	var v := Vel.new(270, 360)
	steun(v, M.LAARS.x, M.LAARS.y, HOOG)
	v.omlijn(6)
	var pl := v.plaat(M.LAARS, func(x: int, y: int) -> float: return Zaal.licht(x, y) - 0.6)
	if stand == "": return pl
	return _gekanteld(pl, -35.0 if stand == "schuin" else -90.0)

## Dezelfde plaat, om zijn voetpunt gedraaid en weer op de plank gezet.
static func _gekanteld(pl: Art.Plaat, graden: float) -> Art.Plaat:
	var a := deg_to_rad(graden)
	var bw := pl.img.get_width()
	var bh := pl.img.get_height()
	var uit := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var q := Vector2(x + 0.5 - 32.0, y + 0.5 - 48.0).rotated(-a) - Vector2(pl.dx, pl.dy)
			if q.x >= 0.0 and q.y >= 0.0 and q.x < bw and q.y < bh: uit.set_pixel(x, y, pl.img.get_pixel(int(q.x), int(q.y)))
	var r := uit.get_used_rect()
	return Art.Plaat.new(uit.get_region(r), r.position.x - 32, -r.size.y)

## De vier boeken naast de laars. val: 0 ze staan; 1 tot 3 er vallen er steeds meer om, naar links; 4 ze liggen allemaal schuin.
static func boeken(p := {}) -> Art.Plaat:
	var val: int = p.get("val", 0)
	var v := Vel.new(270, 360)
	var x: int = M.LAARS.x + 10
	var soort := [[R.BLAUW, 3, 4, 22], [R.GOUD, 3, 5, 19], [R.TEAL, 3, 4, 23], [R.KAFT, 2, 3, 20]]
	for i in 4:
		var s: Array = soort[i]
		if i >= val: boek(v, x, M.LAARS.y, s[2], s[3], [s[0], s[1]], i)
		else:
			var schuin: float = [58.0, 50.0, 43.0, 36.0][i]                    # hoe ver hij omligt; elk boek leunt op het vorige
			var a := deg_to_rad(schuin)
			var voet := Vector2(x + (0.0 if i > 0 else -1.0), M.LAARS.y)
			var langs := Vector2(-sin(a), -cos(a))
			var dwars := Vector2(cos(a), -sin(a))
			var hoek := [voet, voet + langs * s[3], voet + langs * s[3] + dwars * s[2], voet + dwars * s[2]]
			v.vh(hoek.map(func(q: Vector2) -> Array: return [q.x, minf(q.y, M.LAARS.y)]), s[0], s[1])
			v.st([[voet.x + langs.x * 4 + dwars.x, voet.y + langs.y * 4 + dwars.y], [voet.x + langs.x * 4 + dwars.x * (s[2] - 1), voet.y + langs.y * 4 + dwars.y * (s[2] - 1)]], 1.0, s[0], s[1] - 2, {"kant": false, "lijn": false})
		x += s[2]
	v.omlijn(6)
	return v.plaat(M.BOEKEN, Zaal.licht)
