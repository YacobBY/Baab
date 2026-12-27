# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De ijskar met zijn deksel, en alles wat eruit komt: het grote ijsje, de kleine bakjes, en jouw eigen ijsje.
##   kar({"deksel": 0})          0 dicht, 1 op een kier, 2 open; damp: 0 tot 2, koude wolkjes
##   groot({"komt": 1})          1 tot 3: zo ver komt het uit de kar.  Zonder komt: het staat voor de toonbank.  hap: 0 tot 2, Stip heeft eraan gelikt
##   klein({"kleur": 0, "op": 1})     een bakje met een of twee laagjes bolletjes; vier kleuren
##   jouw({"smaak": "banaan"})   op een laag krukje, naast jou; "" = leeg
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const M := preload("res://plekken/winkeltje/maten.gd")
const R := preload("res://plekken/winkeltje/rijen.gd")
const SMAAK := {"aardbei": R.BLOEM, "vanille": R.OKER, "munt": R.TEAL, "banaan": R.GEEL, "amandel": R.RIET, "bes": R.LILA}
const KLEIN := ["aardbei", "munt", "vanille", "bes"]

static func licht(_x: int, _y: int) -> float: return 1.0

## Een bol ijs: niet helemaal rond, met een kraagje onderaan en wat kruimels van glans.
static func bol(v: Vel, m: Vector2, r: float, rij: Array, zaad := 1) -> void:
	v._vorm(Rect2(m.x - r - 1, m.y - r, 2 * r + 2, 2 * r + 1), func(q: Vector2) -> bool:
		var u := q - m
		if u.length() <= r - 0.6 + 0.6 * sin(u.angle() * 7.0 + zaad): return true
		return r > 6.0 and u.y > r * 0.45 and u.y < r * 0.86 and absf(u.x) < r + 0.8 - absf(u.y - r * 0.62) * 0.9, rij,
		func(x: int, y: int) -> int:
			var u := (Vector2(x + 0.5, y + 0.5) - m) / r
			var af := (u - Vector2(0.34, -0.40)).length()
			var t := 0 if af < 0.42 else 1 if af < 1.0 else 2 if af < 1.34 else 3
			return t + (1 if r > 6.0 and Ruis.punt(x, y, 30 + zaad) < 0.07 else 0), {"kant": false})
	if r > 6.0: for q: Array in [[0.22, -0.62], [0.36, -0.56], [0.46, -0.42]]: v.zet(int(m.x + q[0] * r), int(m.y + q[1] * r), rij, -1)

static func kar(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 240)
	var m := Vector2(M.KAR)
	var b := M.KARBORD
	var rand := b.position.y - 6.0
	var dek: int = p.get("deksel", 0)
	if dek == 2: _deksel(v, Vector2(m.x + 2, rand - 9), true)
	# de bak
	v.blok(m.x - 32.5, rand, m.x + 32.5, b.end.y + 3, R.KORAAL, func(_x: int, y: int) -> int: return 1 if y < rand + 3 else 2, {"rond": 2.0})
	v.blok(m.x - 33, rand - 2, m.x + 33, rand + 2, R.WIT, 1, {"rond": 1.0})
	if dek > 0:                                                # het gat waar het ijs uit komt
		v.ov(m.x, rand - 1, 27, 2.6, R.IJZER, 1, {"kant": false})
		v.ov(m.x, rand - 0.8, 25, 1.7, R.DRUP, 5, {"kant": false, "lijn": false})
	if dek < 2: _deksel(v, Vector2(m.x, rand - 1 - 4 * dek), false)
	# de wielen
	for k: int in [-1, 1]:
		var w := Vector2(m.x + k * 21, m.y - 5)
		v.ov(w.x, w.y, 5.6, 5.6, R.OKER, 3)
		v.ov(w.x, w.y, 3.8, 3.8, R.HOUT, 5, {"lijn": false, "kant": false})
		v.st([[w.x - 4, w.y], [w.x + 4, w.y]], 1.0, R.OKER, 2, {"lijn": false})
		v.st([[w.x, w.y - 4], [w.x, w.y + 4]], 1.0, R.OKER, 2, {"lijn": false})
	v.omlijn(6)
	var damp: int = p.get("damp", 0)
	if damp > 0: for q: Array in ([[-24, 3, 5], [-4, 6, 7], [18, 3, 6]] if damp == 1 else [[-19, 6, 6], [2, 3, 7], [23, 6, 5]]):      # koude wolkjes, die over de rand zakken
		for y in range(-3, 4): for x in range(-q[2], q[2] + 1): if Vector2(x / float(q[2]), y / 3.0).length() < 1.0 and (x + y) % 2 == 0: v.kleur(int(m.x) + q[0] + x, int(rand) - q[1] + y, Color("#FBFFFE"))
	return v.plaat(M.KAR, licht)

static func _deksel(v: Vel, m: Vector2, open: bool) -> void:
	if open:                                                   # hij staat rechtop achter de bak
		v.ov(m.x, m.y, 26, 11, R.IJZER, 2)
		v.ov(m.x, m.y + 0.6, 23, 8.8, R.IJZER, func(x: int, y: int) -> int: return 0 if posmod(x + y, 13) < 3 else 1, {"kant": false, "lijn": false})
		return
	v._vorm(Rect2(m.x - 29, m.y - 8, 58, 9), func(q: Vector2) -> bool: return q.y < m.y + 1.0 and ((q - Vector2(m.x, m.y + 1.0)) / Vector2(28, 8.0)).length() <= 1.0, R.IJZER, func(x: int, y: int) -> int: return 0 if x > m.x + 8 and x < m.x + 15 and y > m.y - 6 else 1 if y < m.y - 3 else 2, {})
	v.blok(m.x - 29, m.y - 1, m.x + 29, m.y + 2, R.IJZER, 1, {"rond": 1.0})
	v.ov(m.x, m.y - 7.4, 3.0, 2.4, R.OKER, 2)

## Het bord op de ijskar: leeg hout, en 't spel tekent er de letters op.
static func karbord(p := {}) -> Art.Plaat: return bordje(M.KARBORD, M.KAR, p.get("licht", false), R.KORAAL)

## Het bordje naast Zayn, met een spijkertje op de plank. Voetpunt: dat van de knikkerbaan.
static func zaynbord(_p := {}) -> Art.Plaat: return bordje(M.ZAYNBORD, Vector2i(239, 219), false, R.OKER, 2)

## Leeg donker hout in een lichte lijst. licht: de rand gloeit.
static func bordje(h: Rect2i, voet: Vector2i, aan := false, lijst: Array = R.HOUT, dik := 3) -> Art.Plaat:
	var v := Vel.new(270, 330)
	v.blok(h.position.x - dik, h.position.y - dik, h.end.x + dik, h.end.y + dik, lijst, func(x: int, y: int) -> int: return 2 + (1 if Ruis.punt(floori((x + y * 5) / 9.0), y, 17) < 0.16 else 0), {"rond": 1.5})
	for y in range(h.position.y - 1, h.end.y + 1): for x in range(h.position.x - 1, h.end.x + 1): v.kleur(x, y, Spullen.BORD if h.has_point(Vector2i(x, y)) else (Color("#FFF3B0") if y < h.position.y or x >= h.end.x else Color("#FFD56A")) if aan else R.HOUT[6])
	v.omlijn(6)
	return v.plaat(voet, licht)

## Drie bollen, elk zo groot als Stip: twee naast elkaar en een erop, net als de lichtjes van Thaa.
static func groot(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 330)
	var komt: int = p.get("komt", 0)
	var hap: int = p.get("hap", 0)
	const STRAAL := 17.0
	var voet := Vector2(M.GROOT)
	var m := voet + Vector2(0, -36)
	if komt > 0: m = Vector2(M.KAR.x, M.KARBORD.position.y - 7 + STRAAL + 28.0 - [0, 22, 44, 62][komt])
	else: _schaal(v, voet)
	if hap < 3:
		if komt == 0: v.vh([[m.x + 12, m.y - 26], [m.x + 27, m.y - 45], [m.x + 33, m.y - 40], [m.x + 20, m.y - 18]], R.RIET, func(x: int, y: int) -> int: return 4 if posmod(x + y, 5) == 0 or posmod(x - y, 5) == 0 else 2)      # een koekje
		bol(v, m + Vector2(0, -26), STRAAL - (2.0 if hap > 1 else 0.0), SMAAK["vanille"], 2)
		bol(v, m + Vector2(-16.5, 0), STRAAL, SMAAK["aardbei"], 1)
		bol(v, m + Vector2(16.5, 0), STRAAL, SMAAK["munt"], 3)
	if hap in [1, 2]:                                              # daar likte Stip
		for q: Array in ([[-34, -4, 8.0], [-33, 5, 5.0]] if hap == 1 else [[-33, -5, 10.0], [-31, 5, 6.0], [-15, -33, 8.0], [-18, -23, 5.0]]):
			for y in range(int(m.y + q[1] - q[2]) - 1, int(m.y + q[1] + q[2]) + 2): for x in range(int(m.x + q[0] - q[2]) - 1, int(m.x + q[0] + q[2]) + 2): if (Vector2(x + 0.5, y + 0.5) - m - Vector2(q[0], q[1])).length() < q[2]: v.wis(x, y)
	if komt == 0: _schaal_voor(v, voet)
	v.omlijn(5)
	if komt > 0: for y in range(int(M.KARBORD.position.y) - 7, 330): for x in 270: v.wis(x, y)      # wat nog in de kar zit zie je niet
	return v.plaat(M.GROOT, licht)

static func _schaal(v: Vel, m: Vector2) -> void: v.ov(m.x, m.y - 24, 33, 5, R.POTGLAS, 4)
static func _schaal_voor(v: Vel, m: Vector2) -> void:
	v.ov(m.x, m.y - 1.5, 15, 2.6, R.POTGLAS, 3)
	v.blok(m.x - 4, m.y - 8, m.x + 4, m.y - 2, R.POTGLAS, 3)
	v._vorm(Rect2(m.x - 34, m.y - 24, 68, 18), func(q: Vector2) -> bool: return q.y > m.y - 24.0 + 3.0 * sqrt(maxf(0.0, 1.0 - pow((q.x - m.x) / 34.0, 2))) and ((q - Vector2(m.x, m.y - 24.0)) / Vector2(34, 18)).length() <= 1.0, R.POTGLAS,
		func(x: int, y: int) -> int: return 0 if x > m.x + 14 and x < m.x + 19 and y < m.y - 12 else 2 if posmod(x - int(m.x), 9) < 2 else 1, {})

## Een klein papieren bakje met bolletjes. Voetpunt: midden onder.
static func klein(p := {}) -> Art.Plaat:
	var v := Vel.new(24, 34)
	var m := Vector2(12, 31)
	var rij: Array = SMAAK[KLEIN[p.get("kleur", 0)]]
	var op: int = p.get("op", 1)
	if op > 1: for q: Array in [[-2.6, -16.5], [2.6, -16.5], [0, -20.5]]: bol(v, m + Vector2(q[0], q[1]), 3.4, SMAAK[KLEIN[(p.get("kleur", 0) + 1) % 4]])
	for q: Array in [[0, -13], [-3.4, -8.6], [3.4, -8.6]]: bol(v, m + Vector2(q[0], q[1]), 3.9, rij)
	v.vh([[m.x - 7.5, m.y - 7], [m.x + 7.5, m.y - 7], [m.x + 5, m.y], [m.x - 5, m.y]], R.WIT, func(x: int, _y: int) -> int: return 1 if posmod(x, 4) < 2 else 3)
	v.omlijn(6)
	return v.plaat(Vector2i(m), licht)

## Jouw ijsje, op een laag krukje naast je. Voetpunt: M.JOUW.
static func jouw(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 330)
	var m := Vector2(M.JOUW)
	for q: Array in [[-7, -9], [7, 9]]: v.st([[m.x + q[0], m.y - 13], [m.x + q[1], m.y - 1]], 2.6, R.HOUT, 4)
	v.blok(m.x - 11, m.y - 16, m.x + 11, m.y - 12, R.HOUT, 2, {"rond": 1.5})
	var s: String = p.get("smaak", "")
	var t := m + Vector2(0, -16)
	if s != "":
		v.vh([[t.x + 4, t.y - 21], [t.x + 9, t.y - 30], [t.x + 12, t.y - 27], [t.x + 7, t.y - 18]], R.RIET, 2)
		bol(v, t + Vector2(0, -18), 6.9, SMAAK[s], 2)
		if s == "banaan": v.slinger([[t.x - 6, t.y - 23], [t.x - 3, t.y - 26], [t.x + 3, t.y - 25]], 3.0, R.GEEL, 0)
		else: v.ov(t.x - 2, t.y - 25, 3.4, 2.2, R.DADEL, 2)
		for k: int in [-1, 1]: bol(v, t + Vector2(k * 5.0, -11), 6.4, SMAAK[s], 1)
	v.vh([[t.x - 11, t.y - 9], [t.x + 11, t.y - 9], [t.x + 7.5, t.y], [t.x - 7.5, t.y]], R.WIT, func(x: int, _y: int) -> int: return 1 if posmod(x, 6) < 3 else 3)
	if s == "": v.ov(t.x, t.y - 9, 10.4, 1.8, R.WIT, 4, {"kant": false})
	v.omlijn(6)
	return v.plaat(M.JOUW, licht)
