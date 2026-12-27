# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er op de steiger staat: de boot op zijn plaats, de paal, het tafeltje met de lijst, de honingpot met zijn kaartje, de mand, de schelpen, de ton, de sleutel aan de haak en de kaartjes.
## Alles staat op het doek waar het op de plek ook staat (maten.gd). Voetpunt: dat uit maten.gd.
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Letters := preload("res://plekken/markt/letters.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const Dolfijn := preload("res://beeld1/dolfijn.gd")
const Boot := preload("res://plekken/zee/boot.gd")
const M := preload("res://plekken/steiger/maten.gd")
const R := preload("res://plekken/steiger/rijen.gd")

static func licht(_x: int, _y: int) -> float: return 1.0
static func _nerf(x: int, y: int, toon: int, zaad: int) -> int:
	var n := Ruis.punt(floori((x + y * 5) / 9.0), y, zaad)
	return toon + (1 if n < 0.16 else -1 if n > 0.93 else 0)

## Leeg donker hout in een lijst van `dik` breed. aan: de rand gloeit.
static func hout(v: Vel, h: Rect2i, aan := false, dik := 3, lijst: Array = R.HOUT) -> void:
	v.blok(h.position.x - dik, h.position.y - dik, h.end.x + dik, h.end.y + dik, lijst, func(x: int, y: int) -> int: return _nerf(x, y, 2, 17), {"rond": 1.5})
	for y in range(h.position.y - 1, h.end.y + 1): for x in range(h.position.x - 1, h.end.x + 1):
		v.kleur(x, y, Spullen.BORD if h.has_point(Vector2i(x, y)) else (Color("#FFF3B0") if y < h.position.y or x >= h.end.x else Color("#FFD56A")) if aan else R.HOUT[6])

# ------------------------------------------------------------------ de boot

## De boot is die van op zee (plekken/zee/boot.gd), 120 lang en met de boeg naar links. Hoe ver hij is: van het blok, via twee stukjes glijden, naar het water. Dit is de onderkant van zijn kiel.
const STAND := {"blok": M.KIEL, "glijdt0": M.KIEL + Vector2i(-2, -2), "glijdt1": M.KIEL + Vector2i(-4, 7), "water": M.DRIJFT}
const ZO := {"lang": 120, "kant": -1}

## deel: romp (met het bordje op de boeg; licht: dat geeft licht), achter (de binnenkant en de mast: wie erin zit komt ertussen) of zeil. stand: blok, glijdt0, glijdt1 of water. Voetpunt: M.BOOTVOET.
static func boot(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "blok")
	var pl: Art.Plaat
	match p.get("deel", "romp"):
		"romp": pl = Boot.romp(ZO.merged({"bord": true, "licht": p.get("licht", false), "water": stand in ["water", "glijdt1"]}))
		"achter": pl = _op_elkaar([Boot.binnen(ZO), Boot.mast()])
		"zeil":
			pl = Boot.zeil({"bol": 0})
			var w := Boot.ZEILVAK                                 # een donkerblauwe baan: op wit zie je de gouden letters niet
			for y in range(w.position.y - 1, w.end.y + 1): for x in range(w.position.x - 1, w.end.x + 1):
				var q := Vector2i(x - pl.dx, y - pl.dy)
				if Rect2i(Vector2i.ZERO, pl.img.get_size()).has_point(q) and pl.img.get_pixelv(q).a > 0.5: pl.img.set_pixelv(q, R.BAAN if w.has_point(Vector2i(x, y)) else Color("#6E83AE"))
	var op: Vector2i = STAND[stand] - M.BOOTVOET
	return Art.Plaat.new(pl.img, pl.dx + op.x, pl.dy + op.y)

static func _op_elkaar(platen: Array) -> Art.Plaat:
	var vak := Rect2i(platen[0].dx, platen[0].dy, platen[0].img.get_width(), platen[0].img.get_height())
	for q: Art.Plaat in platen: vak = vak.merge(Rect2i(q.dx, q.dy, q.img.get_width(), q.img.get_height()))
	var img := Image.create_empty(vak.size.x, vak.size.y, false, Image.FORMAT_RGBA8)
	for q: Art.Plaat in platen: img.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), Vector2i(q.dx, q.dy) - vak.position)
	return Art.Plaat.new(img, vak.position.x, vak.position.y)

## Het blok: twee schragen waar de boot op rust, en een plank om eraf te glijden.
static func blok(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 330)
	var m := Vector2(M.BLOK)
	v.blok(m.x - 42, m.y - 4, m.x + 42, m.y, R.STAM, func(x: int, y: int) -> int: return _nerf(x, y, 4, 3))
	for k: int in [-30, 26]:
		v.vh([[m.x + k - 9, m.y - 1], [m.x + k - 6, m.y - 13], [m.x + k + 6, m.y - 13], [m.x + k + 9, m.y - 1]], R.STAM, func(x: int, y: int) -> int: return _nerf(x, y, 3, 5))
	v.omlijn(6)
	return v.plaat(M.BLOK, licht)

## Water dat opspat als de boot erin glijdt, vier beeldjes. Voetpunt: midden op het water.
static func plons(p := {}) -> Art.Plaat:
	var i: int = p.get("beeld", 0)
	var v := Vel.new(270, 330)
	var m := Vector2(126, 249)
	for k: int in [-1, 1]:                                     # aan allebei de kanten krult er een golf omhoog
		if i > 2: break
		var x: float = m.x + k * [58.0, 64.0, 70.0][i]
		var h: float = [17.0, 27.0, 13.0][i]
		v.vh(Vel.vloeiend([[x - k * 20, m.y], [x - k * 9, m.y - h * 0.55], [x + k * 1, m.y - h], [x + k * 9, m.y - h * 0.94], [x + k * 5, m.y - h * 0.62], [x + k * 9, m.y - h * 0.3], [x + k * 19, m.y]]), R.NEVELZEE, func(_x: int, y: int) -> int: return 0 if y < m.y - h * 0.8 else 1 if y < m.y - h * 0.45 else 3)
	for k in 14:
		var h := lerpf(-1.2, 1.2, k / 13.0)
		var ver: float = [20.0, 36.0, 50.0, 44.0][i] * (0.7 + 0.6 * Ruis.punt(k, 1, 3))
		var q := m + Vector2(sin(h) * 66.0 * [0.8, 1.0, 1.15, 1.25][i], -cos(h) * ver - 4.0 + [0.0, 0.0, 10.0, 26.0][i])
		if q.y < m.y - 2.0: v.ov(q.x, q.y, 2.4 - i * 0.2, 2.9 - i * 0.2, R.NEVELZEE, 1, {"bol": true})
	for x in range(-74, 75): if posmod(x * 5 + i * 3, 7) < 5: for j in 2 + (1 if posmod(x, 11) < 6 else 0): v.zet(int(m.x) + x, int(m.y) - j, R.NEVELZEE, j)
	v.omlijn(4)
	return v.plaat(Vector2i(126, 246), licht)

# ------------------------------------------------------------------ de paal

static func paal(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	var m := Vector2(M.PAAL)
	v.blok(m.x - 3, M.PLANKJE + 3, m.x + 4, m.y, R.STAM, func(x: int, y: int) -> int: return _nerf(x * 5, y / 5, 3, 7))
	v.vh([[m.x - 9, m.y], [m.x - 6, m.y - 6], [m.x + 7, m.y - 6], [m.x + 10, m.y]], R.STAM, 4)
	for k: int in [-1, 1]: v.st([[m.x + 0.5 + k * 3, M.PLANKJE + 18], [m.x + 0.5 + k * 16, M.PLANKJE + 3]], 3.0, R.STAM, 4)
	v.blok(m.x - 22, M.PLANKJE, m.x + 23, M.PLANKJE + 3, R.HOUT, func(x: int, y: int) -> int: return _nerf(x, y, 1 if y == M.PLANKJE else 2, 9), {"rond": 1.0})
	for j in 3: v.st([[m.x - 4, m.y - 14 - j * 3], [m.x + 5, m.y - 15 - j * 3]], 2.6, R.RIET, 3)      # een touw eromheen
	v.omlijn(6)
	return v.plaat(M.PAAL, licht)

static func paalbord(p := {}) -> Art.Plaat: return _bord(M.PAALBORD, M.PAAL, p)
static func _bord(h: Rect2i, voet: Vector2i, p: Dictionary) -> Art.Plaat:
	var v := Vel.new(270, 330)
	hout(v, h, p.get("licht", false))
	v.omlijn(6)
	return v.plaat(voet, licht)

## Het kaartje van Qamar: aan een lang touwtje dat van haar poot komt, langs het bordje.
static func nestkaart(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 330)
	var h := M.NESTKAART
	v.slinger([[43, M.PLANKJE - 1], [58, M.PLANKJE + 7], [59.5, 176], [58, 192], [h.end.x - 3, h.position.y - 1]], 1.2, R.KLAP, 4, {"lijn": false})
	kaart(v, h, R.KLAP)
	v.omlijn(6)
	return v.plaat(M.PAAL, licht)

## Een kaartje: een smalle gekleurde rand, een oogje, en binnenin hetzelfde donkere hout als op elk bord.
static func kaart(v: Vel, h: Rect2i, rand: Array) -> void:
	v.blok(h.position.x - 2, h.position.y - 2, h.end.x + 2, h.end.y + 2, rand, 2, {"rond": 3.0})
	for y in range(h.position.y, h.end.y): for x in range(h.position.x, h.end.x): v.kleur(x, y, Spullen.BORD)

# ------------------------------------------------------------------ bij Nabil

static func tafeltje(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 320)
	var t := M.TAFEL
	for x: int in [t.position.x + 4, t.end.x - 8]: v.blok(x, t.position.y + 5, x + 5, t.end.y, R.HOUT, 4)
	v.blok(t.position.x + 3, t.position.y + 5, t.end.x - 3, t.end.y - 6, R.HOUT, func(x: int, y: int) -> int: return 6 if posmod(y - t.position.y, 9) == 5 else _nerf(x, y, 4, 13))      # van voren dicht: Nabil zit op een kistje
	v.blok(t.position.x, t.position.y, t.end.x, t.position.y + 5, R.HOUT, func(x: int, y: int) -> int: return 1 if y == t.position.y else _nerf(x, y, 2, 6), {"rond": 1.0})
	v.omlijn(6)
	return v.plaat(Vector2i(t.get_center().x, t.end.y), licht)

## De lijst van Nabil: een vel op een plankje, schuin op tafel, met een pen in een potje inkt ernaast. krast: 1 of 2, de pen staat op het papier. Er staan geen letters op: alleen streepjes.
static func lijst(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 320)
	var m := Vector2(M.LIJST)
	v.vh([[m.x - 14, m.y], [m.x - 9, m.y - 11], [m.x + 11, m.y - 11], [m.x + 14, m.y]], R.STAM, 4)
	v.vh([[m.x - 12, m.y - 1.5], [m.x - 7.8, m.y - 10], [m.x + 9.8, m.y - 10], [m.x + 12, m.y - 1.5]], R.WIT, 1)
	v.blok(m.x - 3, m.y - 13, m.x + 5, m.y - 9, R.KOPER, 3, {"rond": 1.0})
	var k: int = p.get("krast", 0)
	for j in 2 + int(k > 0): v.st([[m.x - 6.5 - j, m.y - 7.0 + j * 2.0], [m.x + [6, 3, 7][j], m.y - 7.0 + j * 2.0]], 1.0, R.IJZER, 3, {"kant": false, "lijn": false})
	v.blok(m.x - 25, m.y - 7, m.x - 17, m.y, R.BLAUW, 5, {"rond": 2.0})      # het potje inkt staat aan de rand, uit de weg van zijn gezicht
	if k == 0: v.st([[m.x - 21, m.y - 6], [m.x - 26, m.y - 17]], 2.0, R.WIT, 2)
	else: v.st([[m.x - 3 + k * 3, m.y - 3], [m.x - 9 + k * 3, m.y - 15]], 2.0, R.WIT, 2)
	v.omlijn(6)
	return v.plaat(M.LIJST, licht)

## De ton waar de toeter op staat. Voetpunt: M.TON.
static func ton(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 320)
	var m := Vector2(M.TON)
	v._vorm(Rect2(m.x - 20, m.y - M.TONHOOG, 40, M.TONHOOG), func(q: Vector2) -> bool:
		var d := (q.y - m.y + M.TONHOOG / 2.0) / (M.TONHOOG / 2.0)
		return absf(d) < 1.0 and absf(q.x - m.x) < 18.5 - 3.5 * d * d, R.HOUT, func(x: int, y: int) -> int: return 5 if posmod(x - int(m.x), 7) == 0 else _nerf(x * 5, y / 5, 3, 12) + (1 if x < m.x - 10 else 0), {})
	for y0: int in [9, 33]: v.blok(m.x - 18.5, m.y - M.TONHOOG + y0, m.x + 18.5, m.y - M.TONHOOG + y0 + 4, R.IJZER, 3, {"op": true})
	v.ov(m.x, m.y - M.TONHOOG + 1.5, 14.5, 3.0, R.HOUT, 1)
	v.omlijn(6)
	return v.plaat(M.TON, licht)

static func toeter(p := {}) -> Art.Plaat:
	var pl := Spullen.toeter(p)
	var hoog := 48
	return Art.Plaat.new(pl.img.get_region(Rect2i(0, 0, pl.img.get_width(), hoog)), pl.dx + 1, 1 - hoog - M.TONHOOG + 2)

# ------------------------------------------------------------------ de honing

## De honingpot op een laag krukje, en eronder zijn kaartje. stand: dicht, damp (er zit adem op het glas), wip (het deksel springt), open. kaart: het hangt eraan. Voetpunt: M.POT.
static func honingpot(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new(270, 330)
	var k := Vector2(M.POT)
	for q: Array in [[-14, -17], [14, 17]]: v.st([[k.x + q[0], k.y - 32], [k.x + q[1], k.y - 1]], 3.2, R.TEAL, 4)
	v.blok(k.x - 19, k.y - 36, k.x + 19, k.y - 31, R.TEAL, 2, {"rond": 1.5})
	var m := k - Vector2(0, 36)
	var op: float = {"wip": 8.0}.get(stand, 0.0)
	v.blok(m.x - 10, m.y - 18, m.x + 10, m.y, R.HONING, func(x: int, y: int) -> int: return 1 if x == int(m.x) + 6 else 3 + (1 if y > m.y - 5 else 0) - (1 if x > m.x + 3 else 0), {"rond": 4.0})
	v.blok(m.x - 8, m.y - 21, m.x + 8, m.y - 17, R.HONING, 2, {"rond": 1.0})
	for q: Array in [[-7, 5], [-3, 8], [2, 4]]: if stand == "open": v.st([[m.x + q[0], m.y - 19], [m.x + q[0], m.y - 19 + q[1]]], 2.4, R.HONING, 2, {"lijn": false})      # er loopt wat over de rand
	if stand == "damp": for y in range(int(m.y) - 16, int(m.y) - 2): for x in range(int(m.x) - 9, int(m.x) + 9): if (Vector2(x + 0.5, y + 0.5) - m - Vector2(0, -9)).length() < 7.4 + 1.6 * Ruis.punt(x / 2, y / 2, 4): v.kleur(x, y, Color("#F3F1E4") if (x + y) % 2 else Color("#E9DFC0"))
	if stand != "open": v.blok(m.x - 9.5, m.y - 25 - op, m.x + 9.5, m.y - 20 - op, R.KLAP, func(x: int, _y: int) -> int: return 2 if posmod(x, 6) < 3 else 3, {"rond": 1.5})
	else: v.vh([[m.x + 13, m.y - 1], [m.x + 14, m.y - 5], [m.x + 26, m.y - 2], [m.x + 25, m.y + 1]], R.KLAP, 3)      # het deksel ligt ernaast
	if p.get("kaart", false):
		var h := M.POTKAART
		v.slinger([[m.x + 6, m.y - 18], [m.x + 15, m.y - 9], [m.x + 15, m.y + 2]], 1.2, R.KLAP, 4, {"lijn": false})
		kaart(v, h, R.OKER)
	v.omlijn(6)
	return v.plaat(M.POT, licht)

# ------------------------------------------------------------------ de mand

const KUSSEN: Array = [Color("#FFF1E4"), Color("#FBDCC9"), Color("#F2C0AE"), Color("#E3A296"), Color("#CB8583"), Color("#AB6C76"), Color("#885768"), Color("#68455A"), Color("#4D354A"), Color("#38283A")]

## Een ronde mand met een kussen, en voorop een bordje. stand: 0 en 1 = het kussen gaat op en neer (er slaapt iemand onder), zucht (een bult), om (hij valt om, het bordje kijkt weg), leeg (een kuiltje in het kussen). voet: waar hij staat.
static func mand(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "0")
	var voet: Vector2i = p.get("voet", M.MAND)
	var v := Vel.new(330, 340)
	var m := Vector2(voet)
	if stand == "om":                                          # op zijn kant: je kijkt erin
		v.ov(m.x - 4, m.y - 19, 25, 19, R.RIET, func(x: int, y: int) -> int: return 3 + (2 if posmod(x + floori(y / 3.0) * 3, 6) < 1 or posmod(y, 3) == 0 else 0))
		v.ov(m.x + 8, m.y - 18, 15, 17, R.RIET, 2)
		v.ov(m.x + 9, m.y - 18, 12, 14, R.RIET, 7, {"kant": false})
		v.ov(m.x + 18, m.y - 5, 12, 5, KUSSEN, 2, {"bol": true})
		v.omlijn(6)
		return v.plaat(voet, licht)
	var hoogte: float = {"0": 0.0, "1": 1.6, "zucht": 5.0, "leeg": -2.0}[stand]
	v.ov(m.x, m.y - 37, 29.5, 7.5, R.RIET, 5)                  # de achterrand
	v.ov(m.x + (3 if stand == "zucht" else 0), m.y - 39 - hoogte * 0.5, 23, 7.0 + hoogte, KUSSEN, 2, {"bol": true})
	if stand == "leeg": v.ov(m.x, m.y - 39, 12, 3, KUSSEN, 4, {"lijn": false, "kant": false})
	if stand == "zucht": v.slinger([[m.x - 12, m.y - 41], [m.x - 2, m.y - 44], [m.x + 9, m.y - 42]], 1.2, KUSSEN, 5, {"lijn": false})
	v._vorm(Rect2(m.x - 31, m.y - 41, 62, 42), func(q: Vector2) -> bool:
		var d := (q.y - m.y + 38.0) / 38.0
		if d < 0.0 or absf(q.x - m.x) > lerpf(30.0, 25.5, d * d): return false
		return ((q - Vector2(m.x, m.y - 38)) / Vector2(27.5, 5.6)).length() > 1.0 or q.y > m.y - 33.0, R.RIET, func(x: int, y: int) -> int:
		return 2 + (2 if posmod(y, 4) == 0 else 0) + (1 if posmod(x + floori(y / 4.0) * 4, 8) < 1 else 0) + (1 if x < m.x - 22 else 0), {})
	for x: int in [-16, 16]: v.st([[m.x + x, m.y - 34], [m.x + x, m.y - 27]], 1.6, R.KLAP, 3)      # twee lintjes waar het bordje aan hangt
	hout(v, Rect2i(M.MANDHOUT.position + voet, M.MANDHOUT.size), p.get("licht", false), 2)
	v.omlijn(6)
	return v.plaat(voet, licht)

## Een platte mand vol schelpen, met een glazen pot ernaast waar de parels in gaan. wip: een schelp gaat op een kier.
static func schelpenmand(p := {}) -> Art.Plaat:
	var v := Vel.new(300, 330)
	var m := Vector2(M.SCHELPEN)
	var g := m + Vector2(15, 0)
	# de pot, met een paar blauwe parels onderin
	v.blok(g.x - 7, g.y - 20, g.x + 7, g.y, R.VIS, func(x: int, _y: int) -> int: return 0 if x == int(g.x) + 4 else 1, {"rond": 3.0})
	for q: Array in [[-3, -4], [3, -3.6], [0, -8]]: v.ov(g.x + q[0], g.y + q[1], 2.9, 2.9, R.BLAUW, 3, {"bol": true})
	v.blok(g.x - 7.5, g.y - 22, g.x + 7.5, g.y - 19, R.VIS, 2, {"rond": 1.0})
	# de mand
	var c := m - Vector2(7, 0)
	v.ov(c.x, c.y - 14, 15, 4.5, R.RIET, 6)
	for i in 6:
		var q: Vector2 = c + [Vector2(-9, -17), Vector2(0, -20), Vector2(9, -17), Vector2(-5, -14), Vector2(5, -14), Vector2(12, -14)][i]
		var wip: int = p.get("wip", 0) if i == 1 else 0
		schelp(v, q - Vector2(0, wip), 5.4, [R.KLAP, R.WIT, R.OKER, R.WIT, R.KLAP, R.LILA][i], wip)
	v._vorm(Rect2(c.x - 16, c.y - 14, 32, 15), func(q: Vector2) -> bool: return q.y < c.y and q.y > c.y - 13.0 + 2.5 * (1.0 - pow((q.x - c.x) / 15.0, 2.0)) and absf(q.x - c.x) < lerpf(15.5, 12.5, (q.y - c.y + 13.0) / 13.0), R.RIET,
		func(x: int, y: int) -> int: return 2 + (2 if posmod(y, 4) == 0 else 0) + (1 if posmod(x + floori(y / 4.0) * 3, 6) < 1 else 0), {})
	v.omlijn(6)
	return v.plaat(M.SCHELPEN, licht)

## Een schelp als een waaier, met ribbels. kier: zoveel staat hij open, met een glimp blauw.
static func schelp(v: Vel, m: Vector2, r: float, kleur: Array, kier := 0) -> void:
	if kier > 0: v.ov(m.x, m.y + kier * 0.5 + 1, r * 0.8, 1.0 + kier * 0.6, R.BLAUW, 3)
	v._vorm(Rect2(m - Vector2(r, r), Vector2(r, r) * 2.0), func(q: Vector2) -> bool:
		var u := (q - m - Vector2(0, r * 0.55)) / r
		return u.y < 0.12 and u.length() < 1.45 and absf(u.x) < 1.0 - 0.45 * maxf(0.0, u.y + 0.45), kleur, func(x: int, y: int) -> int:
		var u := Vector2(x + 0.5, y + 0.5) - m - Vector2(0, r * 0.7)
		return 1 + (2 if posmod(floori(u.angle() / PI * 10.0), 2) == 0 else 0), {})

# ------------------------------------------------------------------ de haak, de sleutel, het kaartje aan de pet

## De koperen haak, nu van opzij op de open deur: dezelfde diepe Haa als aan de voorkant, maar klein. Voetpunt: M.HAAK.
static func haak(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	_haak(v)
	v.omlijn(6)
	return v.plaat(M.HAAK, licht)
static func _haak(v: Vel) -> void:
	var s := 0.17
	var w := Letters.vak("haa_dik_los", s, Vector2.ZERO)
	var l: Array = []
	for q: Vector2 in Letters.lijn("haa_dik_los", s, Vector2(M.HAAK) - w.get_center()): l.append([q.x, q.y])
	v.blok(M.HAAK.x - 4, M.HAAK.y - 17, M.HAAK.x + 4, M.HAAK.y - 11, R.KOPER, 5, {"rond": 2.0})
	v.st(l, 5.0, R.KOPER, 3)

## De sleutel zelf, op doek v: hij hangt of steekt vanaf m naar beneden. hoek: zoveel zwaait hij.
static func sleutel_op(v: Vel, m: Vector2, hoek: float) -> void:
	var om := func(x: float, y: float) -> Array:
		var q := m + Vector2(x, y).rotated(hoek)
		return [q.x, q.y]
	var c: Array = om.call(0, 3.5)
	v.ov(c[0], c[1], 5.4, 5.4, R.IJZER, 1)
	v.ov(c[0], c[1], 2.6, 2.6, R.IJZER, 8, {"kant": false, "lijn": false})
	v.st([om.call(0, 8.5), om.call(0, 21)], 3.4, R.IJZER, 1)
	for y0: float in [15.0, 20.0]: v.st([om.call(1, y0), om.call(6.5, y0)], 3.0, R.IJZER, 1)

## De sleutel aan de haak, met zijn bordje eronder; de haak zelf zit er nog eens in, zodat een tik daarop ook telt. zwaai: -1, 0 of 1; weg: alleen het bordje hangt er nog. Voetpunt: M.HAAK.
static func sleutel(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	_haak(v)
	var top := Vector2(M.HAAK) + Vector2(3, 9)
	var h := M.SLEUTELHOUT
	for x: int in [h.position.x + 5, h.end.x - 5]: v.slinger([[top.x, top.y], [lerpf(top.x, x, 0.72), top.y + 7], [x, h.position.y - 2]], 1.2, R.KLAP, 4, {"lijn": false})
	hout(v, h, p.get("licht", false), 2)
	if not p.get("weg", false): sleutel_op(v, top, p.get("zwaai", 0) * 0.42)
	v.omlijn(6)
	return v.plaat(M.HAAK, licht)

## Het kaartje aan de pet van Nabil, met een knijper. Voetpunt: midden onder het kaartje.
static func petkaart(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	var h := M.PETHOUT
	kaart(v, h, R.BLAUW)
	v.blok(h.get_center().x + 4, h.end.y + 1, h.get_center().x + 9, h.end.y + 10, R.HOUT, 2, {"rond": 1.0})
	if p.get("licht", false): for x in range(h.position.x - 1, h.end.x + 1): for y: int in [h.position.y - 1, h.end.y]: v.kleur(x, y, Color("#FFE28A"))
	v.omlijn(6)
	return v.plaat(Vector2i(h.get_center().x, h.end.y), licht)

# ------------------------------------------------------------------ in het water

## Dana springt, met haar gouden bal op haar neus. beeld: 0 tot 5. Voetpunt: M.DANA, op het water.
static func dana(p := {}) -> Art.Plaat:
	var i: int = p.get("beeld", 0)
	var pl := Dolfijn.springt({"beeld": i, "maat": 0.85})
	var v := Vel.new(120, 100)
	var bal: Vector2 = [Vector2(11, -28), Vector2(6, -31), Vector2(-5, -29), Vector2(-13, -23), Vector2(-17, -15), Vector2(-19, -25)][i]
	v.ov(60 + bal.x, 70 + bal.y, 4.4, 4.4, R.OKER, 2, {"bol": true})
	v.kleur(int(61 + bal.x), int(67 + bal.y), Color("#FFFDF0"))
	v.omlijn(6)
	var b := v.plaat(Vector2i(60, 70), licht)
	var img := Image.create_empty(120, 100, false, Image.FORMAT_RGBA8)
	for q: Art.Plaat in [pl, b]: img.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), Vector2i(60 + q.dx, 70 + q.dy))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - 60, r.position.y - 70)

## Vooraan in de hoek: een meerpaal met een dik touw eromheen. Op een tablet en een korte telefoon ligt daar de balk. Voetpunt: midden onder.
static func meerpaal(_p := {}) -> Art.Plaat:
	var v := Vel.new(90, 80)
	v.blok(28, 14, 56, 76, R.STAM, func(x: int, y: int) -> int: return _nerf(x * 5, y / 5, 4, 7))
	v.ov(42, 14, 14, 5, R.STAM, 2)
	for j in 4: v.slinger([[26, 34 + j * 6], [42, 39 + j * 6], [58, 34 + j * 6]], 6.0, R.RIET, func(x: int, y: int) -> int: return 3 + (2 if posmod(x + y * 2, 6) == 0 else 0))
	v.slinger([[56, 54], [70, 60], [74, 72], [84, 78]], 5.0, R.RIET, 4)
	v.omlijn(6)
	return v.plaat(Vector2i(42, 76), licht)
