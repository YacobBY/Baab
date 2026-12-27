# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er achter de losse dingen ligt: mist, de zee die erin oplost, de toren van onderen, de rots met de trap, en het natte zand.
##   Achter.teken(nacht) -> Image      270 bij 480: de bovenste 120 rijen zijn wat er boven het beeld nog is (boven.png)
## Overdag loopt de toren naar boven weg in de mist. In de nacht van hoofdstukje 35 is het helder, en zie je hem helemaal tot boven in beeld. De nachtkleur van de steen legt plek.gd erover.
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Doek := preload("res://beeld1/doek.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/rots/maten.gd")
const R := preload("res://plekken/rots/rijen.gd")
const Zee := preload("res://plekken/zee/achter.gd")
const ZeeRots := preload("res://plekken/zee/rots.gd")

const UP := 120                        ## zoveel rijen zit er boven rij 0
const MIST: Array = [Color("#F1F4F6"), Color("#E6ECEF"), Color("#D9E1E6"), Color("#CBD6DD"), Color("#C3CDD5")]      ## van licht naar grijs: de twee kleuren van mist.gdshader, en wat ertussen zit
const TREDEN := 6.0

## De mist zelf: lange platte banken, bovenaan lichter, met rechtsboven een beetje van de zon die eraan komt.
static func mist(x: int, y: int) -> Color:
	var w := 0.6 * Ruis.vlek(x * 1.0, y * 2.6, 46.0, 3) + 0.4 * Ruis.vlek(x * 1.0, y * 2.2, 17.0, 9)
	var t := 0.4 + 4.6 * (1.0 - w) - 0.8 * clampf(1.0 - (Vector2(x, y) - Vector2(226, 40)).length() / 130.0, 0.0, 1.0)
	return MIST[clampi(Doek.trap(t, x, y), 0, 4)]

## Zo dicht is het hier: 0 = je ziet alles, 1 = niets. Boven in de toren wordt het dicht.
static func dicht(y: int) -> float: return clampf((62.0 - y) / 92.0, 0.0, 1.0)

static func half(y: float) -> float: return lerpf(M.HALF, 55.0, clampf((M.VOET - y) / 360.0, 0.0, 1.0))
static func _rond(u: float) -> int: return 0 if u > 0.52 else 1 if u > 0.10 else 2 if u > -0.28 else 3 if u > -0.60 else 4 if u > -0.84 else 5

static func teken(nacht := false) -> Image:
	var v := Vel.new(270, 360 + UP)
	_toren(v)
	var toren := v.klaar(func(_x: int, _y: int) -> float: return 0.0)
	var d := Vel.new(270, 360 + UP)
	_grond(d)
	var grond := d.klaar(func(_x: int, _y: int) -> float: return 0.0)
	var img := Image.create_empty(270, 360 + UP, false, Image.FORMAT_RGBA8)
	for y in range(-UP, 360): for x in 270:
		var k := _ver(x, y, nacht)
		if v.vol(x, y + UP):
			var weg := 0.0 if nacht else dicht(y)
			var s := Doek.trap(weg * TREDEN, x, y) / TREDEN
			var c := toren.get_pixel(x, y + UP)
			k = c if weg <= 0.0 else c.lerp(mist(x, y), clampf(s, 0.0, 1.0))
		if d.vol(x, y + UP): k = grond.get_pixel(x, y + UP)
		img.set_pixel(x, y + UP, k)
	return img

## Is dit lucht of zee? Dat heeft in de nacht zijn eigen kleuren.
static func is_ver(x: int, y: int) -> bool: return not (absf(x + 0.5 - M.HART) < half(y) and y < M.VOET) and y < _rand(x)

## De lucht en de zee. Overdag zie je niet waar het een ophoudt en het ander begint.
static func _ver(x: int, y: int, nacht: bool) -> Color:
	if nacht: return Zee.zee(x, y, true) if y >= 128 else Color("#E8ECFF") if Zee.ster(x, y) and y > -110 else Zee.HEMEL_N[clampi(Doek.trap(8.3 * pow(maxf(0.0, y) / 128.0, 1.5) + minf(0.0, y) / 60.0, x, y), 0, 8)]
	var k := mist(x, y)
	var diep := clampf((y - 142.0) / 100.0, 0.0, 1.0)
	if diep <= 0.0: return k
	var s := floori((x + Ruis.heel(y, 1, 3) % 23) / (6.0 + diep * 12.0))
	var golf := Ruis.punt(s, y, 8)
	var t := 5.0 - 3.0 * diep + (0.0 if golf < 0.86 else -2.0) + (0.0 if golf > 0.10 else 0.0)
	var water: Color = R.MISTWATER[clampi(Doek.trap(2.0 + 4.0 * diep - (2.2 if golf > 0.88 else 0.0) + (1.0 if golf < 0.12 else 0.0), x, y), 0, 7)]
	return k if t > 4.4 and (x + y) % 2 else k.lerp(water, minf(1.0, ceilf(diep * 1.7 * 5.0) / 5.0))

# ------------------------------------------------------------------ de toren

static func _toren(v: Vel) -> void:
	for y in range(-UP, M.VOET + 2):
		var h := half(y)
		for x in range(int(M.HART - h) - 1, int(M.HART + h) + 2):
			var u := (x + 0.5 - M.HART) / h
			if absf(u) > 1.0: continue
			var bol := (1.0 - sqrt(1.0 - u * u)) * 9.0          # je kijkt er een beetje tegenaan: de voegen lopen rond
			var ligt := M.VOET - y + bol
			var band := int(ligt / M.BAND)
			var rij := floori(ligt / 10.75)
			var a := asin(clampf(u, -1.0, 1.0)) * h + (9.0 if rij % 2 else 0.0)
			var steen := floori(a / 18.0)
			var naad := fposmod(ligt, 10.75) < 1.0 or fposmod(a, 18.0) < 1.0
			var t := _rond(u)
			if naad and Ruis.punt(steen * 3 + int(fposmod(a, 18.0) / 5.0), rij * 2 + int(fposmod(ligt, 10.75) / 5.0), 4) < 0.62: t += 1
			elif Ruis.punt(steen, rij, 7) < 0.14: t += 1
			elif Ruis.punt(steen, rij, 7) > 0.92 and t > 0: t -= 1
			var kaal := Ruis.vlek(x * 1.0, y * 1.3, 13.0, 21) > 0.76      # hier is de verf eraf
			var rijk: Array = R.BLOK if kaal else R.TROOD if band % 2 else R.TWIT
			if kaal: t = mini(9, t + 2)
			# waar het water stond is hij nat en donkerder, met een groene rand
			var nat := y - M.VLOED - roundi(2.0 * sin(x * 0.19) + 1.4 * sin(x * 0.47 + 1.0))
			if nat >= 0: t += 1 + (1 if nat > 16 else 0)
			if nat >= 0 and Ruis.punt(x / 2, y, 5) < 0.55 * exp(-nat / 9.0) or nat > 24 and Ruis.vlek(x * 1.0, y * 0.7, 6.0, 8) > 0.64:
				rijk = R.WIER
				t = 3 + (1 if u < -0.2 else 0) + (1 if Ruis.punt(x, y, 2) < 0.3 else 0)
			v.zet(x, y + UP, rijk, t)
	# een sliert wier hier en daar, van de rand naar beneden
	for i in 9:
		var x := M.HART - 60 + i * 15 + Ruis.heel(i, 2, 3) % 7
		if absi(x - M.HART) < M.DEUR + 12 or absi(x - M.WIER.x) < 9: continue
		var lang := 9 + Ruis.heel(i, 5, 3) % 15
		v.slinger([[x, M.VLOED + UP], [x + 1.5, M.VLOED + UP + lang * 0.5], [x - 1, M.VLOED + UP + lang]], 2.4, R.WIER, 3, {"lijn": false})
	for i in 14:                                                # pokken: kleine witte schelpjes die op de steen vastzitten
		var q := Vector2i(M.HART - 58 + Ruis.heel(i, 7, 5) % 116, M.VLOED + 12 + Ruis.heel(i, 8, 5) % 28)
		if absi(q.x - M.HART) < M.DEUR + 11: continue
		v.stempel(q.x, q.y + UP, [".a.", "aba"], {"a": [R.TWIT, 1], "b": [R.TWIT, 6]})
	v.st([[M.WIER.x - 3, M.WIER.y - 3 + UP], [M.WIER.x, M.WIER.y + 1 + UP], [M.WIER.x + 3, M.WIER.y - 1 + UP]], 2.4, R.IJZER, 5)      # de haak waar het zeewier aan hangt
	_boog(v)
	for i in 2: _raam(v, M.RAMEN[i], i)

## De stenen om de deur, zoals op zee: lichte blokken, en een boog van wiggen.
static func _boog(v: Vel) -> void:
	const DIK := 9.0
	for y in range(M.BOOG - M.DEUR - 10, M.VOET + 1):
		for x in range(M.HART - M.DEUR - 10, M.HART + M.DEUR + 10):
			var q := Vector2(x + 0.5 - M.HART, y + 0.5 - M.BOOG)
			var r := q.length() if q.y < 0.0 else absf(q.x)
			if r < M.DEUR or r > M.DEUR + DIK: continue
			var nr := 0
			var naad := false
			if q.y < 0.0:
				var h := fposmod(rad_to_deg(q.angle()) + 180.0, 180.0) / (180.0 / 11.0)
				nr = floori(h)
				naad = absf(h - roundf(h)) * r * 0.286 < 0.7
			else:
				nr = floori(q.y / 11.0) + (4 if q.x > 0 else 0)
				naad = fposmod(q.y, 11.0) < 1.0
			var t := 1 + nr % 2 + (1 if q.x < 0.0 else 0)
			if naad: t += 3
			elif r > M.DEUR + DIK - 1.2: t += 2 if q.x < 0.0 else -1
			elif r < M.DEUR + 1.2: t += 2
			if y > M.VLOED: t += 1
			v.zet(x, y + UP, R.BLOK, t)

## Een raam met een witte lijst en een vensterbank, zoals dat ene op zee. Binnen is het donker; van boven valt er net een streepje daglicht op het glas.
static func _raam(v: Vel, m: Vector2i, nr: int) -> void:
	var o := Vector2i(m.x, m.y + UP)
	v.blok(o.x - 15, o.y - 38, o.x + 15, o.y, R.TWIT, 1, {"rond": 6.0})
	v.blok(o.x - 11, o.y - 34, o.x + 11, o.y - 1, R.DIEP, func(x: int, y: int) -> int: return 5 + (1 if y > o.y - 16 else 0) - (2 if posmod(x - y, 23) < 4 and nr == 0 else 0), {"rond": 4.0})
	v.blok(o.x - 1, o.y - 34, o.x + 1, o.y - 1, R.TWIT, 3, {"lijn": false})
	v.blok(o.x - 11, o.y - 19, o.x + 11, o.y - 17, R.TWIT, 3, {"lijn": false})
	v.blok(o.x - 18, o.y - 1, o.x + 18, o.y + 5, R.TWIT, 1)

# ------------------------------------------------------------------ de grond

const LINKS := [[-6, 246], [4, 238], [16, 240], [27, 233], [42, 236], [54, 230], [70, 234], [84, 238]]
const RECHTS := [[156, 238], [168, 232], [180, 236], [192, 231], [204, 238], [214, 246], [222, 258]]

## De bovenkant van het land. Wat erboven ligt is lucht, zee of toren.
static func _rand(x: int) -> float:
	for top: Array in [LINKS, RECHTS]:
		var lijn := Vel.vloeiend(top)
		for i in lijn.size() - 1: if x >= lijn[i][0] and x < lijn[i + 1][0]: return lerpf(lijn[i][1], lijn[i + 1][1], (x - lijn[i][0]) / (lijn[i + 1][0] - lijn[i][0]))
	return 240.0 if x < 200 else 258.0 + (x - 222) * 0.12

static func _grond(v: Vel) -> void:
	# nat zand, met in de verte de laatste rand van het water
	for y in range(252, 360): for x in 270:
		if y < _rand(x): continue
		var glans := Ruis.vlek(x * 0.6, y * 2.8, 15.0, 6)
		var t := 3 + (1 if glans > 0.60 else 0) - (1 if glans < 0.36 else 0) + (1 if y > 330 else 0)
		if posmod(y + roundi(2.0 * sin(x * 0.07) + 1.2 * sin(x * 0.19 + y * 0.1)), 9) == 0 and Ruis.vlek(x * 1.0, y * 1.0, 20.0, 14) > 0.42: t += 1      # ribbels
		if Ruis.punt(x, y, 3) > 0.985: t -= 2
		v.zet(x, y + UP, R.NAT, t)
	# rechts staat nog water: daar ligt de achterkant van de boot in
	for y in range(248, 312): for x in range(196, 270):
		var kust := 246.0 + 3.0 * sin(y * 0.16) - (y - 276.0) * (y - 276.0) * 0.016
		var af := x - kust
		if af < -2.0 or y < _rand(x): continue
		v.kleur(x, y + UP, Color("#FFFFFA") if af < 1.0 and Ruis.punt(x / 3, y / 2, 4) < 0.8 else R.MISTWATER[1] if af < 3.0 else R.MISTWATER[3 + (1 if Ruis.punt((x + y * 3) / 7, y, 8) < 0.3 else 0) - (1 if Ruis.punt((x + y * 5) / 9, y, 6) > 0.88 else 0)])
	# de rots, links en rechts van de trap
	for q: Array in [[LINKS, 5], [RECHTS, 11]]:
		var top: Array = q[0].map(func(p: Array) -> Array: return [p[0], p[1] + UP])
		var stuk := Vel.new(270, 360 + UP)
		ZeeRots._steen(stuk, top, 272 + UP, q[1], R.ROTS)
		for y in range(226 + UP, 274 + UP): for x in 270:
			if not stuk.vol(x, y): continue
			var voet := 268 + UP + roundi(3.0 * sin(x * 0.17 + q[1]) + 2.0 * sin(x * 0.41))
			if y > voet: continue
			v.zet(x, y, R.ROTS, stuk._toon[y * 270 + x] + (1 if y > voet - 4 else 0))
			if Ruis.vlek(x * 1.0, y * 1.6, 9.0, 17) > 0.72 and y > _rand(x) + UP + 2: v.zet(x, y, R.WIER, 3 + (1 if y > voet - 8 else 0))
			if y > voet - 2: v.zet(x, y, R.NAT, 6)
	_trap(v)
	# losse stenen en wat schelpen
	for q: Array in [[M.STEEN.x, M.STEEN.y + 3, 13, 8], [14, 278, 9, 5], [2, 322, 12, 8], [186, 284, 6, 4], [172, 336, 8, 5]]:
		v.ov(q[0] - 2, q[1] + q[3] * 0.6 + UP, q[2] + 2, q[3] * 0.6, R.NAT, 6, {"lijn": false, "kant": false})
		v.ov(q[0], q[1] + UP, q[2], q[3], R.ROTS, 2, {"bol": true})
	for q: Array in [[158, 298, 0], [96, 336, 1], [200, 326, 1], [60, 284, 0], [140, 346, 0]]:
		v.stempel(q[0], q[1] + UP, [[".aba.", "ababa", ".aba."], ["..a..", ".aba.", "aabaa"]][q[2]], {"a": [R.KLAP, 0], "b": [R.KLAP, 2]})
	for q: Array in [[176, 312, 14], [52, 330, 18], [232, 330, 20]]:      # slierten wier die het water vergat
		v.slinger([[q[0], q[1] + UP], [q[0] + q[2] * 0.4, q[1] - 3 + UP], [q[0] + q[2] * 0.7, q[1] + 2 + UP], [q[0] + q[2], q[1] - 1 + UP]], 2.6, R.WIER, 3, {"lijn": false})

## De trap van op zee, van dichtbij: vier brede treden, nu droog tot onderaan.
static func _trap(v: Vel) -> void:
	for i in M.TREDEN:
		var y := M.VOET + i * M.TREE
		var h := 38 + i * 6
		for yy in range(y, y + M.TREE): for x in range(M.HART - h, M.HART + h):
			var u := x + i * 13
			var top := yy < y + 4
			var t := (0 if yy == y else 2 + (1 if Ruis.punt(floori(u / 24.0), i, 6) < 0.4 else 0)) if top else 5
			if yy == y + M.TREE - 1: t = 7
			elif posmod(u, 24) == 0: t += 2
			if absi(x - M.HART) > h - 3: t += 2
			if i > 1 and Ruis.punt(x / 2, yy, 5) < 0.05 * i: v.zet(x, yy + UP, R.WIER, 3 if top else 5)
			else: v.zet(x, yy + UP, R.BLOK, t)
		for k: int in [-1, 1]: if i > 0: v.slinger([[M.HART + k * (h - 5), y + UP], [M.HART + k * (h - 6), y + 5 + UP], [M.HART + k * (h - 3), y + 9 + UP]], 2.2, R.WIER, 3, {"lijn": false})
