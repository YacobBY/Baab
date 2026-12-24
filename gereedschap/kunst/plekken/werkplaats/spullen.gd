# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de werkplaats staat: de ezel, de verfkast, de verfpotten op hun bankje, de mand, en de werktafel vooraan. Van voren getekend, op hun plek in de kamer.
##   Spullen.verfkast({"stand": "kier"})      Spullen.mand({"doet": "staart0"})      zie de uitleg boven elke functie
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const Kamer := preload("kamer.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

# ------------------------------------------------------------------ de ezel

const EZEL := Vector2i(109, 193)
const DOEK := [90, 119, 128, 147]          ## het lege hout van het grote schildersbord

## stand: "" van voren, "draai" op zijn kant, "achter" de achterkant: daar liep iemand met verf aan zijn poten.
static func ezel(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "")
	var v := Vel.new()
	var m := float(EZEL.x)
	# de achterste poot, twee schuine poten en een dwarslat
	v.st([[m, 112], [m + 1, 186]], 3.4, R.HOUT, 4)
	v.st([[m - 2, 110], [m - 17, 194]], 3.6, R.HOUT, 3)
	v.st([[m + 2, 110], [m + 17, 194]], 3.6, R.HOUT, 2)
	v.blok(m - 14, 170, m + 15, 173, R.HOUT, 3)
	for q: Array in [[m - 15, 180, R.BLAUW], [m - 13.4, 168, R.ROOD], [m + 15, 184, R.GOUD], [m + 12, 163, R.TEAL]]: v.ov(q[0], q[1], 1.3, 1.6, q[2], 2, {"lijn": false, "kant": false, "op": true})      # verf
	var half := 22.0 if stand != "draai" else 5.0
	v.blok(m - half, 115, m + half, 151, R.HOUT, 2, {"rond": 1.0})
	v.blok(m - 5, 108, m + 5, 115, R.HOUT, 3, {"rond": 1.0})
	v.blok(m - 24, 151, m + 24, 155, R.HOUT, 2)                                # het plankje eronder, met een kwast en een lapje
	if stand != "draai":
		v.st([[m + 6, 150], [m + 19, 149]], 1.6, R.HOUT, 1)
		v.st([[m + 18, 149], [m + 23, 148.6]], 2.6, R.TEAL, 2)
		v.vh([[m - 20, 152], [m - 11, 152], [m - 12, 161], [m - 15, 159], [m - 18, 162]], R.ROOD, 2)
	v.omlijn(6)
	if stand == "draai": return v.plaat(EZEL, Kamer.licht)
	for y in range(DOEK[1] - 1, DOEK[3] + 1):
		for x in range(DOEK[0] - 1, DOEK[2] + 1):
			if x < DOEK[0] or x >= DOEK[2] or y < DOEK[1] or y >= DOEK[3]: v.zet(x, y, R.BORD, 6 if y < DOEK[1] or x >= DOEK[2] else 3)
			elif stand == "": v.kleur(x, y, Palet.HOUT[6])
			else: v.zet(x, y, R.HOUT, 3 if (y - DOEK[1]) % 7 == 6 else 2)
	if stand == "achter":
		v.st([[DOEK[0], DOEK[1] + 1], [DOEK[2] - 1, DOEK[3] - 1]], 3.0, R.HOUT, 3)
		for q: Array in [[5, 23, R.ROOD], [11, 16, R.BLAUW], [19, 20, R.GOUD], [25, 12, R.TEAL], [33, 15, R.ROOD], [30, 5, R.BLAUW]]: Kamer.pootje(v, DOEK[0] + q[0], DOEK[1] + q[1], 2, q[2])
	return v.plaat(EZEL, Kamer.licht)

# ------------------------------------------------------------------ de verfkast

const KAST := Vector2i(158, 176)
const KASTVAK := [138, 119, 180, 172]      ## de voorkant: links, boven, rechts, onder (daaronder de poten)

## stand: "dicht", "kier" (er kijkt iemand), "open", "leeg" (met pootafdrukken).
static func verfkast(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new()
	var l: int = KASTVAK[0]
	var t: int = KASTVAK[1]
	var r: int = KASTVAK[2]
	var o: int = KASTVAK[3]
	var m := (l + r) / 2
	for x: int in [l + 1, r - 5]: v.blok(x, o, x + 4, o + 4, R.TEAL, 5)
	v.vh([[l + 1, t - 11], [r - 1, t - 11], [r + 1, t], [l - 1, t]], R.TEAL, 1)
	v.blok(l, t, r, o, R.TEAL, 3)
	v.blok(l - 1, t - 1, r + 1, t + 2, R.TEAL, 2)
	if stand in ["dicht", "kier"]:
		for x: int in [l + 2, m + 1]: _deurtje(v, x, t + 4, x + m - l - 3, o - 2, x == l + 2)
		if stand == "kier":                                                    # het linker deurtje staat op een kier: twee oogjes in het donker
			v.blok(m - 12, t + 4, m, o - 2, R.IJZER, 6, {"kant": false, "lijn": false})
			v.vh([[l - 3, t + 6], [m - 11, t + 4], [m - 11, o - 2], [l - 3, o + 1]], R.TEAL, 1)
			v.vh([[l - 1, t + 10], [m - 14, t + 8], [m - 14, o - 6], [l - 1, o - 4]], R.TEAL, 3, {"lijn": false, "kant": false})
			v.ov(m - 12.6, (t + o) * 0.5 + 1, 1.6, 2.0, R.GOUD, 1)
			for x: int in [m - 11, m - 6]:
				for q: Vector2i in [Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(3, 1), Vector2i(0, 2), Vector2i(3, 2), Vector2i(1, 3), Vector2i(2, 3)]: v.kleur(x + q.x, t + 20 + q.y, Color("#EDF29A") if q.y < 2 else Color("#C3DC6C"))
				v.kleur(x + 2, t + 21, Color("#FFFDF6"))
	else: _open(v, stand == "leeg", l, t, m, r, o)
	_erop(v, t)
	v.omlijn(6)
	return v.plaat(KAST, Kamer.licht)

static func _deurtje(v: Vel, x0: int, y0: int, x1: int, y1: int, links: bool) -> void:
	v.blok(x0, y0, x1, y1, R.TEAL, 2)
	for q: Array in [[y0 + 3, (y0 + y1) / 2 - 2], [(y0 + y1) / 2 + 2, y1 - 3]]:
		v.blok(x0 + 3, q[0], x1 - 3, q[1], R.TEAL, 4, {"lijn": false, "kant": false})
		v.blok(x0 + 4, q[0] + 1, x1 - 3, q[1], R.TEAL, 3, {"lijn": false, "kant": false})
	v.ov(x1 - 1.4 if links else x0 + 1.6, (y0 + y1) * 0.5 + 1, 2.0, 2.0, R.GOUD, 1, {"bol": true})

## De deurtjes staan open: planken met verfblikken, en onderin een lege plek.
static func _open(v: Vel, leeg: bool, l: int, t: int, m: int, r: int, o: int) -> void:
	v.blok(l + 3, t + 4, r - 3, o - 2, R.IJZER, 5, {"kant": false, "lijn": false})
	v.blok(l + 3, t + 4, r - 3, t + 6, R.IJZER, 6, {"kant": false, "lijn": false})
	v.blok(l + 3, t + 21, r - 3, t + 24, R.TEAL, 3, {"kant": false})
	for q: Array in [[l + 5, R.ROOD, 0], [l + 14, R.GOUD, 0], [l + 24, R.STEEN, 0], [l + 32, R.BLAUW, 1]]: _blik(v, q[0], t + 21, q[1], leeg and q[2] == 1)
	if leeg:
		for q: Array in [[l + 9, o - 12, R.ROOD], [l + 17, o - 19, R.GOUD], [l + 25, o - 11, R.BLAUW], [l + 33, o - 20, R.ROOD]]: Kamer.pootje(v, q[0], q[1], 1, q[2])
	else: v.vh([[l + 6, o - 3], [l + 9, o - 9], [l + 22, o - 10], [r - 8, o - 8], [r - 6, o - 3]], R.ROOD, 3)      # een zacht lapje
	# de deurtjes, schuin naar ons toe
	v.vh([[l, t + 3], [l - 9, t + 9], [l - 9, o + 4], [l, o - 2]], R.TEAL, 1)
	v.vh([[l - 2, t + 8], [l - 7, t + 12], [l - 7, o - 2], [l - 2, o - 6]], R.TEAL, 2, {"lijn": false, "kant": false})
	v.vh([[r, t + 3], [r + 9, t + 9], [r + 9, o + 4], [r, o - 2]], R.TEAL, 3)
	if leeg: for q: Array in [[l - 5, t + 21, R.BLAUW], [l - 4, t + 33, R.GOUD]]: Kamer.pootje(v, q[0], q[1], 2, q[2])

static func _blik(v: Vel, x: int, onder: int, rij: Array, om: bool) -> void:
	if om:
		v.blok(x - 1, onder - 6, x + 9, onder, R.STEEN, 3, {"rond": 1.0})
		v.ov(x + 9, onder - 3, 1.6, 3.2, rij, 2)
		return
	v.blok(x, onder - 9, x + 7, onder, R.STEEN, 3)
	v.blok(x, onder - 7, x + 7, onder - 3, rij, 2, {"lijn": false, "kant": false})

## Boven op de kast: twee blikken verf, en twee oude bordjes met alleen streepjes. Niet hoger, want daar hangt een bord.
static func _erop(v: Vel, t: int) -> void:
	for i in 2:
		v.blok(142 - i, t - 6 - i * 4, 162 - i * 2, t - 2 - i * 4, R.BORD, 3 + i)
		for k in 3: v.blok(145 + k * 6 - i, t - 5 - i * 4, 148 + k * 6 - i, t - 4 - i * 4, R.IJZER, 1, {"kant": false, "lijn": false})
	for q: Array in [[170, t - 2, R.GOUD, 1], [163, t, R.ROOD, 4]]:           # met een druip over de rand
		v.blok(q[0], q[1] - 9, q[0] + 7, q[1], R.STEEN, 3)
		v.blok(q[0], q[1] - 5, q[0] + 7, q[1] - 2, q[2], 2, {"lijn": false, "kant": false})
		v.blok(q[0], q[1] - 9, q[0] + 7, q[1] - 8, R.STEEN, 0, {"lijn": false, "kant": false})
		v.blok(q[0] + q[3], q[1] - 9, q[0] + q[3] + 2, q[1] - 5, q[2], 1, {"lijn": false, "kant": false})

# ------------------------------------------------------------------ de verfpotten

const POTTEN := Vector2i(67, 168)
const BANK := [51, 141, 85, 168]

## Het bankje hoort bij de kamer: het beweegt nooit.
static func bankje(v: Vel) -> void:
	for x: int in [BANK[0] + 1, BANK[2] - 5]: v.blok(x, 148, x + 4, BANK[3], R.HOUT, 4)
	for q: Array in [[58, R.TEAL], [68, R.STEEN]]:                            # twee dichte blikken eronder
		v.blok(q[0], 152, q[0] + 9, 163, R.STEEN, 4)
		v.blok(q[0], 155, q[0] + 9, 160, q[1], 4, {"kant": false, "lijn": false})
	v.blok(BANK[0] + 5, 161, BANK[2] - 5, 164, R.HOUT, 4)
	v.vh([[BANK[0] + 1, 137], [BANK[2] - 1, 137], [BANK[2] + 1, 145], [BANK[0] - 1, 145]], R.HOUT, 1)
	v.blok(BANK[0] - 1, 145, BANK[2] + 1, 149, R.HOUT, 3)
	for q: Array in [[56, 145, 4, R.ROOD], [70, 145, 6, R.GOUD], [78, 145, 3, R.BLAUW]]: v.blok(q[0], q[1], q[0] + 2, q[1] + q[2], q[3], 2, {"kant": false, "lijn": false})

## doet: "" staat stil, "blub0" "blub1" een bel, "spat0" tot "spat3" de vlek op de vloer, die langzaam verdwijnt. kleur: 0 rood, 1 geel, 2 blauw.
static func verfpotten(p := {}) -> Art.Plaat:
	var doet: String = p.get("doet", "")
	var kleur: int = p.get("kleur", 1)
	var v := Vel.new()
	const RIJ := [R.ROOD, R.GOUD, R.BLAUW]
	# een pot met kwasten erachter
	for q: Array in [[72, 128, 70, 113, R.HOUT, 2], [75, 128, 77, 110, R.HOUT, 1], [78, 128, 83, 115, R.HOUT, 3]]: v.st([[q[0], q[1]], [q[2], q[3]]], 1.8, q[4], q[5])
	v.vh([[67, 113], [68, 107], [71, 105], [72, 113]], R.LAK, 2)
	v.vh([[75, 111], [76, 103], [79, 102], [79.6, 110]], R.BLAUW, 2)
	v.vh([[81, 116], [83, 109], [86, 109], [85.6, 116]], R.TEAL, 2)
	v.blok(70, 124, 81, 139, R.STEEN, 2, {"rond": 1.0})
	for i in 3:
		var x: float = [53.0, 63.6, 75.0][i]
		var y: float = [131.0, 134.0, 131.5][i]
		_pot(v, x, y, RIJ[i])
		if i == kleur and doet.begins_with("blub"):
			var r := 2.4 if doet == "blub0" else 4.2
			v.ov(x + 5.5, y - r * 0.6, r, r, RIJ[i], 1, {"bol": true})
	v.omlijn(6)
	if doet.begins_with("spat"):
		var n := doet.right(1).to_int()
		if n == 0: for q: Array in [[-6, -9], [-2, -13], [4, -11], [8, -6]]: v.ov([58.5, 69.0, 80.5][kleur] + q[0], 134 + q[1], 1.6, 1.8, RIJ[kleur], 1)
		var pl := v.plaat(POTTEN, Kamer.licht)
		return _spat(pl, RIJ[kleur], n)
	return v.plaat(POTTEN, Kamer.licht)

static func _pot(v: Vel, x: float, y: float, rij: Array) -> void:
	v.vh([[x, y], [x + 11, y], [x + 11, y + 9], [x + 8.6, y + 11], [x + 2.4, y + 11], [x, y + 9]], rij, 3)
	v.blok(x + 7, y + 1, x + 10, y + 9, rij, 1, {"lijn": false, "kant": false})
	v.ov(x + 5.5, y, 5.8, 2.6, R.STEEN, 2)
	v.ov(x + 5.5, y + 0.3, 4.4, 1.6, rij, 1, {"lijn": false, "kant": false})
	v.vh([[x + 1, y + 1], [x + 4, y + 2], [x + 3.6, y + 6], [x + 2.4, y + 7], [x + 1.4, y + 5]], rij, 1, {"lijn": false, "kant": false})

## De vlek op de vloer: eerst vol, dan steeds dunner. Een ronde plas met tongetjes, en losse druppels eromheen.
static func _spat(pl: Art.Plaat, rij: Array, n: int) -> Art.Plaat:
	var vlak := Rect2i(pl.dx, pl.dy, pl.img.get_width(), pl.img.get_height()).merge(Rect2i(-14, 4, 36, 22))
	var img := Image.create_empty(vlak.size.x, vlak.size.y, false, Image.FORMAT_RGBA8)
	var dekt: float = [0.95, 0.85, 0.5, 0.24][n]
	for y in range(4, 26):
		for x in range(-14, 22):
			var q := Vector2((x + 0.5 - 4.0) / 11.0, (y + 0.5 - 14.0) / 5.4)
			var a := q.angle()
			var tong := 0.78 + 0.22 * sin(a * 7.0 + 0.6) * (1.0 if sin(a * 3.0) > -0.3 else 0.3)
			var binnen := q.length() < tong
			for d: Array in [[-11, 9, 2.0], [18, 8, 2.2], [16, 20, 1.8], [-7, 21, 1.4], [4, 6, 1.3]]: binnen = binnen or Vector2((x + 0.5 - d[0]) / d[2], (y + 0.5 - d[1]) / (d[2] * 0.62)).length() < 1.0
			if binnen: img.set_pixel(x - vlak.position.x, y - vlak.position.y, Color(rij[1] if (q - Vector2(0.28, -0.3)).length() < 0.2 else rij[3] if q.length() > tong - 0.2 and q.y > 0.0 else rij[2], dekt))
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx, pl.dy) - vlak.position)
	return Art.Plaat.new(img, vlak.position.x, vlak.position.y)

# ------------------------------------------------------------------ de mand

const MAND := Vector2i(246, 230)

## doet: "" een lege mand met een kussen; "staart0" "staart1" "staart2": er komt een staart uit, die zwaait; "puntje": alleen het puntje nog.
static func mand(p := {}) -> Art.Plaat:
	var doet: String = p.get("doet", "")
	var v := Vel.new()
	var m := float(MAND.x)
	# de achterrand en het kussen
	v.ov(m, 207, 19, 8, R.HOUT, 3)
	v.ov(m, 208, 16, 6, R.BORD, 6, {"kant": false})
	v.ov(m, 206, 14.5, 6.4, R.ROOD, func(x: int, y: int) -> int: return 1 if (x + 40) / 4 % 2 == (y + 40) / 3 % 2 else 3, {"kant": false})
	if doet != "": _staart(v, doet, m)
	# de voorkant: gevlochten, met een dikke rand en twee oren
	for y in range(208, 231):
		for x in range(int(m) - 19, int(m) + 19):
			var u := (x + 0.5 - m) / 19.0
			var rand := 208.0 + 7.0 * sqrt(maxf(0.0, 1.0 - u * u))
			var half := 19.0 - maxf(0.0, y - 216.0) * 0.28
			var onder := 222.0 + 8.0 * sqrt(maxf(0.0, 1.0 - pow((x + 0.5 - m) / half, 2.0)))
			if absf(x + 0.5 - m) > half or y < rand or y > onder: continue
			var baan := floori((y - rand) / 3.0)
			var in_baan := clampi(int(fposmod(y - rand, 3.0)), 0, 2)
			var om := asin(clampf(u, -1.0, 1.0)) * 14.0 + 84.0
			var voor := (floori(om / 3.0) + baan) % 2 == 0                          # elke wilgentak loopt om en om voor en achter langs
			var toon: int = [1, 2, 3][in_baan] if voor else 3 if int(om) % 3 == 1 else 4
			v.zet(x, y, R.HOUT, toon + (1 if u < -0.45 else 0))
	for i in 60:
		var u := -1.0 + i / 29.5
		var q := Vector2(m + u * 19.0, 208.0 + 7.0 * sqrt(maxf(0.0, 1.0 - u * u)))
		for d in 4: v.zet(int(q.x), int(q.y) - 1 + d, R.HOUT, [0, 1, 2, 4][d] + (1 if (i + d) % 5 == 0 else 0))
	for kant: float in [-1.0, 1.0]:
		v.slinger([[m + kant * 17, 211], [m + kant * 21, 206], [m + kant * 20, 202], [m + kant * 15, 203]], 2.4, R.HOUT, 3)
	v.omlijn(6)
	return v.plaat(MAND, Kamer.licht)

const VACHT := [Color("#FFEBD0"), Color("#F9CC95"), Color("#F0B070"), Color("#E5A05F"), Color("#D98F4E"), Color("#B87245"), Color("#965A44"), Color("#744442"), Color("#58343D"), Color("#422836")]

## De staart van een rossig poesje, met strepen en een licht puntje.
static func _staart(v: Vel, doet: String, m: float) -> void:
	var baan: Array = {"staart0": [[m - 4, 208], [m - 5, 198], [m - 2, 190], [m + 4, 185], [m + 8, 180]], "staart1": [[m - 4, 208], [m - 4, 198], [m - 4, 189], [m - 6, 183], [m - 10, 179]],
		"staart2": [[m - 4, 208], [m - 5, 200], [m - 2, 193], [m + 3, 191], [m + 8, 193]], "puntje": [[m - 4, 208], [m - 4, 203], [m - 3, 199]]}[doet]
	var lijn := Vel.vloeiend(baan)
	v.st(lijn, 6.4, VACHT, func(x: int, y: int) -> int:
		var beste := 0
		var d := INF
		for i in lijn.size():
			var af := Vector2(x + 0.5 - lijn[i][0], y + 0.5 - lijn[i][1]).length()
			if af < d:
				d = af
				beste = i
		if beste > lijn.size() * 3 / 4: return -1
		return 5 if beste % 5 < 2 and beste > 2 else 2)

# ------------------------------------------------------------------ vooraan

## De hoek van de werktafel, heel dichtbij: een pot met grote kwasten, en een potlood op papier. Voetpunt: de hoek linksonder van het beeld.
static func werktafel(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	v.vh([[-2, 334], [72, 334], [92, 362], [-2, 362]], R.HOUT, func(x: int, y: int) -> int: return 2 if Ruis.punt(x / 9, y, 4) < 0.16 else 1, {})
	v.vh([[36, 346], [66, 342], [76, 362], [44, 362]], R.STEEN, 0)
	v.st([[52, 357], [68, 347]], 2.6, R.GOUD, 1)
	v.st([[68, 347], [70.4, 345.6]], 1.8, R.HOUT, 1)
	# de kwasten: net niet boven rij 270, want op een vierkante tablet begint daar het paneel, en dan steekt er alleen een puntje boven uit
	for q: Array in [[14, 331, 5, 294, R.HOUT, 2, R.ROOD], [20, 331, 19, 290, R.HOUT, 1, R.BLAUW], [26, 331, 33, 293, R.HOUT, 3, R.GOUD], [30, 331, 46, 302, R.HOUT, 2, R.TEAL]]:
		var a := Vector2(q[0], q[1])
		var b := Vector2(q[2], q[3])
		var n := (b - a).normalized()
		var s := Vector2(-n.y, n.x)
		v.st([[a.x, a.y], [b.x, b.y]], 3.2, q[4], q[5])
		var p := func(langs: float, opzij: float) -> Array: return [b.x + n.x * langs + s.x * opzij, b.y + n.y * langs + s.y * opzij]
		v.vh([p.call(0, -3), p.call(0, 3), p.call(6, 3.4), p.call(6, -3.4)], R.IJZER, 1)
		v.vh([p.call(6, -3.4), p.call(6, 3.4), p.call(13, 3.6), p.call(19, 0.6), p.call(13, -3.6)], q[6], 2)
	v.blok(6, 323, 38, 357, R.STEEN, func(x: int, _y: int) -> int: return 3 if x < 11 else 1 if x < 28 else 0, {"rond": 5.0})
	v.blok(6, 335, 38, 342, R.BLAUW, func(x: int, y: int) -> int: return (4 if x < 11 else 3) if (x / 3 + y / 3) % 2 else 1, {"lijn": false, "kant": false, "op": true})
	v.ov(22, 324, 16, 4, R.STEEN, 2)
	v.ov(22, 324.5, 13, 2.6, R.IJZER, 5, {"kant": false})
	v.omlijn(6)
	return v.plaat(Vector2i(0, 360), Kamer.licht)
