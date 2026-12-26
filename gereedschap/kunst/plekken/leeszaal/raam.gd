# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het raam boven het boek: het uitzicht met de toren, de luiken, het gordijn met sterren, en het bord erboven, dat twee kanten heeft.
##   Raam.raam({"stand": "lichtje"})        "" dag, "lichtje" er brandt licht in de toren, "open" het raam staat open
##   Raam.luiken({"open": 1})               0 dicht, 1 half, 2 helemaal open (dan zie je alleen hun randen)
##   Raam.gordijn({"dicht": 0.5})           0 open, 1 dicht; "wieg" schuift de plooien een beetje, "kier": er blijft een streep open
##   Raam.nachtbord({"kant": "dag"})        "nacht" of "dag"; "draai": 1 half, 2 op zijn kant; licht: het woord is wakker
const Vel := preload("res://plekken/werkplaats/vel.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Zaal := preload("zaal.gd")
const Toren := preload("res://plekken/tuinhuis/toren.gd")
const Fornuis := preload("res://plekken/werkplaats/fornuis.gd")

const VOET := Vector2i(164, 202)              ## het voetpunt van alles hier: midden onder de vensterbank
const LEEG: Color = Palet.HOUT[6]            ## het lege hout van elk bord, zoals op de kade
const TORENVOET := Vector2i(170, 206)

static func raam(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "")
	var v := Vel.new(270, 360)
	var l: int = M.GLAS[0]
	var t: int = M.GLAS[1]
	var r: int = M.GLAS[2]
	var o: int = M.GLAS[3]
	v.blok(l - 4, t - 4, r + 4, o + 2, R.STEEN, 3, {"rond": 1.0})
	var toren := Toren.toren({"raam": "leeg" if stand == "lichtje" else "schildpad"})
	for y in range(t, o):
		for x in range(l, r):
			var q := Vector2i(x, y) - TORENVOET - Vector2i(toren.dx, toren.dy)
			var c := toren.img.get_pixelv(q) if Rect2i(Vector2i.ZERO, toren.img.get_size()).has_point(q) else Color(0, 0, 0, 0)
			v.kleur(x, y, _huisjes(x - l, y - t, c if c.a > 0.5 else _lucht(x - l, y - t)))
	if stand == "lichtje":
		for y in range(-3, 4): for x in range(-4, 4): v.kleur(TORENVOET.x + x, TORENVOET.y - Toren.RAAM.y + y - 1, Palet.LICHT if absf(x + 0.5) + absf(y) < 4.6 else Palet.LICHT_D)
	for q: Array in [[l - 1, t - 1, r + 1, t], [l - 1, t, l, o]]: v.blok(q[0], q[1], q[2], q[3], R.STEEN, 6, {"kant": false, "lijn": false})
	if stand == "open":                                                       # de twee ramen draaien naar binnen: je ziet ze van opzij
		for kant: int in [-1, 1]:
			var x := float(l - 1 if kant < 0 else r + 1)
			v.vh([[x, t - 1], [x + kant * 9, t - 5], [x + kant * 9, o + 4], [x, o]], R.STEEN, 2)
			v.vh([[x + kant * 2, t + 2], [x + kant * 7, t], [x + kant * 7, t + 20], [x + kant * 2, t + 20]], R.GLAS.slice(0, 1) + R.BLAUW.slice(1), 2, {"kant": false, "lijn": false})
			v.vh([[x + kant * 2, t + 24], [x + kant * 7, t + 24], [x + kant * 7, o - 1], [x + kant * 2, o - 4]], R.BLAUW, 2, {"kant": false, "lijn": false})
	else:
		v.blok(163, t, 166, o, R.STEEN, func(x: int, _y: int) -> int: return 1 if x == 164 else 4, {"kant": false, "lijn": false})
		v.blok(l, t + 18, r, t + 20, R.STEEN, func(_x: int, y: int) -> int: return 1 if y == t + 18 else 4, {"kant": false, "lijn": false})
	v.blok(l - 8, o + 1, r + 8, o + 6, R.STEEN, func(_x: int, y: int) -> int: return 1 if y < o + 3 else 3, {})
	v.omlijn(6)
	return v.plaat(VOET, Zaal.licht)

static func _lucht(x: int, y: int) -> Color:
	for w: Array in [[8, 12, 8.0], [38, 6, 7.0], [14, 28, 5.0]]:
		var q := Vector2((x + 0.5 - w[0]) / w[2], (y + 0.5 - w[1]) / 2.6)
		if q.length() < 1.0 and q.y < 0.5: return Color("#FFFDF6")
	return [Color("#9FD1F1"), Color("#B4DDF4"), Color("#CAE8F4"), Color("#DFF0EE")][clampi(y * 4 / 40, 0, 3)]

## De daken van de stad, onder in het raam. `c` is wat erachter staat.
static func _huisjes(x: int, y: int, c: Color) -> Color:
	for h: Array in [[0, 9, 34, 0], [9, 18, 38, 1], [18, 26, 42, 2], [34, 44, 37, 1]]:
		if x < h[0] or x >= h[1] or y < h[2]: continue
		if y < h[2] + 3: return Palet.DAKPAN[1 if (x + y) % 3 else 2]
		if (x - h[0]) in [3, 4] and y in range(h[2] + 5, h[2] + 9): return Palet.BLAUW[4]
		return [Palet.WITHOUT[0], Palet.ROZE[0], Palet.PLEISTER[1]][h[3]] if x < h[1] - 1 else Palet.WITHOUT[2]
	return c

## Twee houten luiken, met een ster erin waar het licht al door piept.
static func luiken(p := {}) -> Art.Plaat:
	var open: int = p.get("open", 0)
	var v := Vel.new(270, 360)
	var t: int = M.GLAS[1]
	var o: int = M.GLAS[3]
	for kant: int in [-1, 1]:
		var buiten := float(M.GLAS[0] if kant < 0 else M.GLAS[2])
		var breed: float = [22.0, 11.0, 4.0][open]
		var scheef: float = [0.0, 3.0, 4.0][open]
		var x := buiten - kant * breed
		v.vh([[buiten, t], [x, t + scheef], [x, o - scheef], [buiten, o]], R.TEAL, func(xx: int, yy: int) -> int: return 5 if posmod(xx - int(buiten), 5) == 0 and open == 0 else 3 if yy % 23 > 2 else 2)
		if open == 0:
			for d: int in [8, 36]: v.blok(minf(buiten, x) + 2, t + d, maxf(buiten, x) - 2, t + d + 4, R.TEAL, 2, {"lijn": false})
			_ster(v, (buiten + x) * 0.5, t + 24.0, 4.2, Palet.LICHT)
	v.omlijn(6)
	return v.plaat(VOET, Zaal.licht)

static func _ster(v: Vel, x: float, y: float, r: float, k: Variant, toon := 1) -> void:
	for yy in range(floori(y - r), ceili(y + r)):
		for xx in range(floori(x - r), ceili(x + r)):
			var q := Vector2(xx + 0.5 - x, yy + 0.5 - y)
			if q.length() > r * (0.60 + 0.40 * absf(cos(q.angle() * 2.0))) : continue
			if k is Color: v.kleur(xx, yy, k)
			else: v.zet(xx, yy, k, toon)

# ------------------------------------------------------------------ het gordijn

const STERREN := [[0.10, 0.12, 2.8], [0.42, 0.07, 1.6], [0.76, 0.16, 2.2], [0.26, 0.30, 1.7], [0.60, 0.36, 3.0], [0.90, 0.44, 1.6], [0.12, 0.52, 2.2], [0.42, 0.60, 1.6], [0.74, 0.66, 2.4], [0.24, 0.80, 2.8], [0.56, 0.86, 1.7], [0.90, 0.86, 2.2]]

## Twee zware banen nachtblauwe stof aan een koperen stang. Open hangen ze gebonden opzij; dicht zie je de sterren.
static func gordijn(p := {}) -> Art.Plaat:
	var dicht: float = p.get("dicht", 0.0)
	var wieg: float = p.get("wieg", 0.0)
	var kier: bool = p.get("kier", false)
	var v := Vel.new(270, 360)
	var t: int = M.GORDIJN[1]
	var o: int = M.GORDIJN[3]
	v.st([[M.GORDIJN[0] - 5, M.ROEDE], [M.GORDIJN[2] + 5, M.ROEDE]], 2.6, R.GOUD, 3)
	for x: int in [M.GORDIJN[0] - 6, M.GORDIJN[2] + 6]: v.ov(x, M.ROEDE, 2.8, 2.8, R.GOUD, 2, {"bol": true})
	for kant: int in [-1, 1]:
		var rand := float(M.GORDIJN[0] if kant < 0 else M.GORDIJN[2])
		for y in range(t, o):
			var h := float(y - t) / (o - t)
			var smal := 12.0 - 5.5 * _bult(h, 0.66, 0.42) + 3.0 * maxf(0.0, h - 0.7)      # gebonden: het smalst waar het touw zit
			var half: float = (M.GORDIJN[2] - M.GORDIJN[0]) * 0.5
			var breed := lerpf(smal, half + (0.0 if not kier else -4.0 + 3.0 * absf(h - 0.4)), dicht)
			var golf := wieg * sin(h * 5.0 + 1.0) * 2.0 * h
			if dicht > 0.0 and dicht < 1.0: golf += sin(h * 7.0) * 1.6 * h
			breed += golf if not (dicht >= 1.0 and not kier) else 0.0
			var onder: float = o - (1.0 if int(breed) % 2 else 0.0)
			if y >= onder: continue
			for i in ceili(breed):
				var x := int(rand) + i if kant < 0 else int(rand) - 1 - i
				var u := i / maxf(1.0, breed)
				var plooien := lerpf(3.0, 4.5, dicht)
				var f := fposmod(u * plooien + golf * 0.05 + (0.15 if kant > 0 else 0.0), 1.0)
				var toon := 2 if f < 0.18 else 3 if f < 0.5 else 4 if f < 0.8 else 6
				if y < t + 3: toon += 1
				if y >= o - 4: v.zet(x, y, R.GOUD, 3 + int(f > 0.6) + int(y == o - 1))
				else: v.zet(x, y, R.NACHT, toon)
			for s: Array in STERREN:                                            # een ster zit vast aan de stof: hij schuift met de baan mee, en verdwijnt in een plooi
				if dicht < 0.35: break
				var m := Vector2((rand + s[0] * breed) if kant < 0 else (rand - (1.0 - s[0]) * breed), t + 4 + s[1] * (o - t - 12))
				if absf(y + 0.5 - m.y) > s[2]: continue
				for x in range(floori(m.x - s[2]), ceili(m.x + s[2])):
					var q := Vector2(x + 0.5 - m.x, y + 0.5 - m.y)
					if q.length() <= s[2] * (0.56 + 0.44 * absf(cos(q.angle() * 2.0))) and v.vol(x, y): v.zet(x, y, R.GOUD, 1 if q.length() < s[2] * 0.6 else 2)
		if dicht < 0.3:                                                         # het touw, met een kwastje
			var y := t + int((o - t) * 0.66)
			var x := rand + 4.0 if kant < 0 else rand - 4.0
			v.blok(minf(rand, rand - kant * 8.0), y - 1, maxf(rand, rand - kant * 8.0), y + 2, R.GOUD, 2)
			v.vh([[x - 1.6, y + 2], [x + 1.6, y + 2], [x + 2.4, y + 9], [x - 2.4, y + 9]], R.GOUD, 3)
	for i in 9:                                                                # de ringen
		var x := lerpf(M.GORDIJN[0] + 2, M.GORDIJN[2] - 3, i / 8.0) if dicht >= 0.6 else (M.GORDIJN[0] + 1 + i * 2.6 if i < 4 else M.GORDIJN[2] - 2 - (i - 4) * 2.4)
		v.zet(int(x), M.ROEDE + 1, R.GOUD, 5)
		v.zet(int(x) + 1, M.ROEDE + 1, R.GOUD, 1)
	v.omlijn(7)
	return v.plaat(VOET, Zaal.licht)

static func _bult(h: float, m: float, b: float) -> float: return maxf(0.0, 1.0 - pow((h - m) / b, 2.0))

# ------------------------------------------------------------------ het bord met twee kanten

## Hangt aan twee kettinkjes. De ene kant is nachtblauw met een maantje, de andere geel met een zonnetje. Het hout in het midden is op allebei leeg.
static func nachtbord(p := {}) -> Art.Plaat:
	var kant: String = p.get("kant", "nacht")
	var draai: int = p.get("draai", 0)
	var v := Vel.new(270, 360)
	var q: Array = M.NACHTBORD
	var m: float = (q[0] + q[2]) * 0.5
	var half: float = [21.0, 12.0, 2.5][draai]
	for x: float in [m - half * 0.72, m + half * 0.72]: for y in range(94, q[1] - 4): v.zet(int(x) + (1 if y / 2 % 2 else 0), y, R.GOUD, 4 if y % 2 else 2)
	var rij: Array = R.NACHT if kant == "nacht" else R.CITROEN
	var toon := 4 if kant == "nacht" else 4
	v.blok(m - half, q[1] - 4, m + half, q[3] + 4, rij, toon, {"rond": 2.0 if draai < 2 else 0.0})
	if draai < 2: v.blok(m - half + 2, q[1] - 2, m + half - 2, q[3] + 2, rij, toon + 2, {"kant": false, "lijn": false})
	if draai == 0:
		if kant == "nacht":
			for s: Array in [[q[0] - 2.0, q[1] + 16.0, 1.5], [q[2] + 2.0, q[1] + 15.0, 1.5], [q[2] + 1.0, q[1] - 1.0, 2.4], [q[0] - 2.0, q[3] - 8.0, 1.5], [m - 8.0, q[3] + 2.0, 1.5], [m + 9.0, q[1] - 2.0, 1.5]]: _ster(v, s[0], s[1], s[2], R.GOUD, 1)
		else:
			for i in 8: for y: float in [q[1] - 2.0, q[3] + 2.0]: v.blok(q[0] - 1 + i * 5, y - 0.6, q[0] + 1 + i * 5, y + 0.6, R.LAK, 2, {"kant": false, "lijn": false})
	v.omlijn(6)
	if draai == 0:
		if kant == "nacht":                                                     # een maansikkel over de hoek van de lijst
			for y in range(-9, 10): for x in range(-9, 10):
				var binnen := Vector2(x + 0.5, y + 0.5).length() < 7.4 and Vector2(x - 3.6, y + 1.6).length() > 5.4
				var om := Vector2(x + 0.5, y + 0.5).length() < 8.4 and Vector2(x - 3.6, y + 1.6).length() > 4.4
				if binnen: v.zet(q[0] - 1 + x, q[1] - 1 + y, R.GOUD, 1 if x > -4 else 2)
				elif om: v.zet(q[0] - 1 + x, q[1] - 1 + y, R.NACHT, 7)
		else:                                                                   # een zonnetje met stralen
			for y in range(-9, 10): for x in range(-9, 10):
				var a := Vector2(x + 0.5, y + 0.5)
				var straal := a.length() < 8.2 and absf(cos(a.angle() * 4.0)) > 0.80
				if a.length() < 4.6 or straal: v.zet(q[0] - 1 + x, q[1] - 1 + y, R.GOUD, 0 if a.length() < 2.4 else 1 if a.length() < 4.6 else 2)
				elif a.length() < 5.8 or a.length() < 9.2 and absf(cos(a.angle() * 4.0)) > 0.58: v.zet(q[0] - 1 + x, q[1] - 1 + y, R.LAK, 5)
	if draai < 2:
		var h := 17.0 if draai == 0 else 8.0
		for y in range(q[1] - 1, q[3] + 1):
			for x in range(int(m - h) - 1, int(m + h) + 1):
				if x < m - h or x >= m + h or y < q[1] or y >= q[3]: v.zet(x, y, R.BORD, 6 if y < q[1] or x >= m + h else 3)
				else: v.kleur(x, y, LEEG)
	var voet := Vector2i(int(m), q[3])
	var pl := v.plaat(voet, Zaal.licht)
	return pl if not p.get("licht", false) else Fornuis.schijn(pl, Rect2(-half, q[1] - 4 - voet.y, half * 2.0, q[3] + 8 - q[1]), -999)
