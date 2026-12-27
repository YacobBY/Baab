# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de bakkerij staat: de tafel met alles erop, de kist, de zak meel, en de borden. Alles staat op het doek waar het op de plek ook staat (maten.gd); het voetpunt is dat uit maten.gd.
##   deeglap({"rol": 0})         de platte lap met de rol ervoor; rol 1 tot 3: de rol schuift eroverheen. weg: alleen een vlek meel
##   bakplaat({"leeg": false})   drie stukken deeg zonder lichtjes, van rechts naar links: glijbaan, sprong, kop; en het potje met bolletjes ernaast
##   vlagbrood({"kaal": false})  een half brood, met het vlaggetje erin. Het doek is leeg: het spel tekent er de letters op. licht: het geeft licht. doek: alleen het vlaggetje, zoals jij het pakt
##   rolbrood({"stand": 0})      0 een sliertje deeg, 1 half opgerold, 2 een rond broodje
##   kist({"stand": "dicht"})    dicht (er zit iemand in: er steekt een puntje blauw onderuit) · toe (leeg) · wip0 wip1 het deksel wipt op · open: het deksel leunt erachter · vol: open, met broden erin
##   kistbord({"licht": false})  het halve bord van Nabil: links heel, rechts is er een stuk af
##   meelzak({"pof": 0})         pof 1 tot 3: een wolk, steeds groter en dunner      pet({"beeld": 0})     de pet van Nabil, op de wind; beeld 0 tot 3
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const TuinLicht := preload("res://plekken/tuin/licht.gd")
const Letters := preload("res://plekken/markt/letters.gd")
const Kamer := preload("res://plekken/bakkerij/kamer.gd")
const M := preload("res://plekken/bakkerij/maten.gd")
const R := preload("res://plekken/bakkerij/rijen.gd")

## In halve trappen: anders lopen er stippels over elk plankje.
static func licht(x: int, y: int) -> float: return floorf((Kamer.licht(x, y) - 0.9) * 2.0) / 2.0
static func hel(x: int, y: int) -> float: return floorf((Kamer.licht(x, y) - 1.6) * 2.0) / 2.0

static func _nerf(x: int, y: int, toon: int, zaad: int) -> int:
	var n := Ruis.punt(floori((x + y * 5) / 13.0), y, zaad)
	return toon + (1 if n < 0.15 else -1 if n > 0.94 else 0)

# ------------------------------------------------------------------ de tafel

static func tafel(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	var t := M.TAFEL
	for x: int in [t.position.x + 5, t.end.x - 14]: v.blok(x, t.end.y - 4, x + 9, M.TAFELVOET, R.HOUT, 4)
	v.blok(t.position.x + 12, t.end.y + 4, t.end.x - 12, t.end.y + 8, R.HOUT, 6, {})
	v.vh([[t.position.x + 3, t.position.y], [t.end.x - 3, t.position.y], [t.end.x, t.end.y - 8], [t.position.x, t.end.y - 8]], R.RIET, func(x: int, y: int) -> int:
		return 4 if posmod(y - t.position.y, 12) == 11 else _nerf(x, y, 2, 6), {})
	v.blok(t.position.x, t.end.y - 8, t.end.x, t.end.y, R.HOUT, func(x: int, y: int) -> int: return 1 if y == t.end.y - 8 else _nerf(x, y, 3, 9), {})
	# overal meel
	for q: Array in [[110, 240, 30, 13], [160, 244, 26, 15], [140, 224, 34, 6]]:
		for y in range(q[1] - q[3], q[1] + q[3]): for x in range(q[0] - q[2], q[0] + q[2]):
			if y < t.position.y + 1 or y > t.end.y - 10 or x < t.position.x + 4 or x > t.end.x - 5: continue
			var r := (Vector2(x + 0.5 - q[0], y + 0.5 - q[1]) / Vector2(q[2], q[3])).length() + (Ruis.vlek(x * 1.0, y * 2.0, 6.0, 13) - 0.5) * 0.8
			if r < 0.6 or r < 0.95 and (x + y) % 2 == 0: v.zet(x, y, R.DEEG, 1)
	v.omlijn(6)
	return v.plaat(Vector2i(t.get_center().x, M.TAFELVOET), licht)

static func deeglap(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	var m := Vector2(M.LAP)
	if p.get("weg", false):
		for i in 14: v.zet(int(m.x) - 14 + Ruis.heel(i, 1, 3) % 28, int(m.y) - 8 + Ruis.heel(i, 2, 3) % 8, R.DEEG, 1)
		return v.plaat(M.LAP, hel)
	v.vh(Vel.vloeiend([[m.x - 21, m.y - 3], [m.x - 22, m.y - 10], [m.x - 12, m.y - 15], [m.x + 4, m.y - 14], [m.x + 19, m.y - 13], [m.x + 22, m.y - 6], [m.x + 14, m.y], [m.x - 6, m.y + 1], [m.x - 21, m.y - 3]]), R.DEEG, func(x: int, y: int) -> int: return 0 if y < m.y - 11 else 3 if y > m.y - 3 else 2 if Ruis.vlek(x, y * 2.0, 6.0, 3) > 0.62 else 1)
	var y: float = m.y + 3.0 - [0.0, 4.0, 8.0, 4.0][p.get("rol", 0)]
	v.st([[m.x - 23, y], [m.x + 23, y]], 3.0, R.HOUT, 4)
	v.blok(m.x - 15, y - 3.6, m.x + 15, y + 3.4, R.HOUT, func(_x: int, yy: int) -> int: return 0 if yy < y - 2 else 2 if yy < y + 1 else 4, {"rond": 2.0, "kant": false})
	v.omlijn(6)
	return v.plaat(M.LAP, hel)

const DEEG_S := 0.092                  ## kunstpixels per letterhonderdste, voor de stukken op de bakplaat
static func bakplaat(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	var b := M.PLAAT
	v.blok(b.position.x, b.position.y, b.end.x, b.end.y, R.BLIK, 1, {"rond": 3.0})
	v.blok(b.position.x + 3, b.position.y + 3, b.end.x - 3, b.end.y - 3, R.BLIK, func(x: int, y: int) -> int: return 3 if y < b.position.y + 5 else 2 + (1 if (x + y * 2) % 13 == 0 else 0), {"rond": 1.0, "kant": false})
	if not p.get("leeg", false):
		var i := 0
		for naam: String in ["zaaj_los", "dhaal_los", "chaa_los"]:       # alleen de romp: hun lichtjes strooit het kind
			var k := Letters.vak(naam, DEEG_S, Vector2.ZERO)
			var nul := Vector2(b.end.x - 10.0 - i * 17.5, b.get_center().y + 0.5) - k.get_center()
			var l := Array(Letters.lijn(naam, DEEG_S, nul)).map(func(q: Vector2) -> Array: return [q.x, q.y])
			v.st(l, 4.4, R.DEEG, 1)
			i += 1
	# het potje met bolletjes die licht geven
	var o := M.POTJE
	v.blok(o.x - 7, o.y - 11, o.x + 7, o.y, R.PETROL, 2, {"rond": 2.0})
	v.blok(o.x - 8, o.y - 13, o.x + 8, o.y - 10, R.PETROL, 1, {"rond": 1.0})
	for q: Array in [[-4, -14], [1, -15], [5, -14], [-1, -17]]: v.ov(o.x + q[0], o.y + q[1], 2.4, 2.4, R.GOUD, 0, {"kant": false})
	v.omlijn(6)
	return v.plaat(Vector2i(b.get_center().x, b.end.y), hel)

static func vlagbrood(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	var m := Vector2(M.BROOD)
	var g := M.VLAG
	if not p.get("doek", false):
		# de helft van een groot rond brood: links de korst, rechts zie je het kruim
		v._vorm(Rect2(m.x - 17, m.y - 20, 34, 21), func(q: Vector2) -> bool: return q.y < m.y and q.x < m.x + 9 and ((q - Vector2(m.x + 2, m.y - 3)) / Vector2(18.5, 16.5)).length() < 1.0, R.KORST, func(x: int, y: int) -> int:
			var d := (Vector2(x, y) - Vector2(m.x + 2, m.y - 3)) / Vector2(18.5, 16.5)
			return 1 if d.y < -0.5 and d.x < 0.1 else 3 if d.y > -0.1 else 2, {})
		v.vh(Vel.vloeiend([[m.x + 7, m.y - 18], [m.x + 11, m.y - 15], [m.x + 9, m.y - 10], [m.x + 12, m.y - 6], [m.x + 10, m.y], [m.x + 4, m.y], [m.x + 5, m.y - 9], [m.x + 7, m.y - 18]]), R.DEEG, func(x: int, y: int) -> int: return 3 if Ruis.punt(x, y, 5) > 0.84 else 1)
		for i in 2: v.st([[m.x - 9 + i * 7, m.y - 14 - i], [m.x - 6 + i * 7, m.y - 8 - i]], 1.4, R.KORST, 5, {"lijn": false, "kant": false})
	if not p.get("kaal", false):
		# de stok staat links in het brood, en de wimpel waait naar rechts: daar loopt hij uit in twee punten
		v.st([[g.position.x - 3, m.y - 11], [g.position.x - 3, g.position.y - 5]], 2.4, R.HOUT, 2)
		v.vh([[g.position.x - 3, g.position.y - 2], [g.end.x + 8, g.position.y - 1], [g.end.x + 3, g.get_center().y - 0.5], [g.end.x + 8, g.end.y], [g.position.x - 3, g.end.y + 1]], R.KORAAL, 3)
		for y in range(g.position.y, g.end.y - 1): for x in range(g.position.x + 1, g.end.x - 1): v.kleur(x, y, Spullen.BORD)
		if p.get("licht", false): for x in range(g.position.x - 1, g.end.x + 1): for y in range(g.position.y - 2, g.end.y + 1): if x in [g.position.x - 1, g.end.x] or y in [g.position.y - 2, g.end.y]: v.kleur(x, y, Color("#FFD27A"))
	v.omlijn(6)
	return v.plaat(M.BROOD, hel)

static func rolbrood(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	var m := Vector2(M.ROL)
	match p.get("stand", 0):
		0: v.slinger([[m.x - 15, m.y - 3], [m.x - 6, m.y - 4.5], [m.x + 5, m.y - 3], [m.x + 14, m.y - 4]], 5.0, R.DEEG, 1)
		1: v.slinger([[m.x - 14, m.y - 2], [m.x - 2, m.y - 2.5], [m.x + 8, m.y - 4], [m.x + 11, m.y - 10], [m.x + 5, m.y - 13], [m.x + 1, m.y - 9]], 5.0, R.DEEG, 1)
		_:
			v.ov(m.x, m.y - 6.5, 9.5, 7.5, R.DEEG, 1, {})
			v.slinger([[m.x + 6, m.y - 3], [m.x - 1, m.y - 2.4], [m.x - 6, m.y - 6], [m.x - 2, m.y - 10.5], [m.x + 3.6, m.y - 8.6], [m.x + 1.4, m.y - 5.6]], 1.4, R.DEEG, 4, {"lijn": false, "kant": false})
	v.omlijn(6)
	return v.plaat(M.ROL, hel)

# ------------------------------------------------------------------ de kist

static func kist(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new(270, 330)
	var k := M.KIST
	var voet := Vector2i(k.get_center().x, k.end.y)
	var open := stand in ["open", "vol"]
	if open:                                                   # het deksel leunt erachter, en je ziet de donkere binnenkant
		v.blok(k.position.x + 2, k.position.y - 32, k.end.x - 2, k.position.y - 6, R.HOUT, func(x: int, y: int) -> int: return 6 if posmod(x - k.position.x, 19) == 0 else _nerf(y, x, 4, 3), {"rond": 3.0})
		v.blok(k.position.x + 2, k.position.y - 9, k.end.x - 2, k.position.y + 3, [R.HOUT[8]], 0, {"kant": false})
	if stand == "vol":
		for q: Array in [[-24, -6, 11], [0, -9, 13], [24, -6, 11], [-12, -2, 11], [13, -2, 11]]:
			v.ov(voet.x + q[0], k.position.y + q[1], q[2], 8.0, R.KORST, 2, {"bol": true})
			for i in 2: v.st([[voet.x + q[0] - 4 + i * 5, k.position.y + q[1] - 4], [voet.x + q[0] - 2 + i * 5, k.position.y + q[1]]], 1.4, R.KORST, 5, {"lijn": false, "kant": false})
	# de voorkant: brede planken, met ijzer op de hoeken
	v.blok(k.position.x, k.position.y, k.end.x, k.end.y - 3, R.HOUT, func(x: int, y: int) -> int: return 6 if posmod(y - k.position.y, 14) == 13 else _nerf(x, y, 2, 5), {})
	v.blok(k.position.x, k.position.y, k.end.x, k.position.y + 4, R.HOUT, 1, {})
	for x: int in [k.position.x, k.end.x - 7]:
		v.blok(x, k.position.y + 4, x + 7, k.end.y - 3, R.HOUT, func(xx: int, y: int) -> int: return _nerf(y, xx, 3, 5), {})
		v.blok(x, k.end.y - 6, x + 7, k.end.y, R.IJZER, 3, {})
	if not open:                                               # het bolle deksel; wip0 en wip1: het wipt op, en er zit iemand in
		var op: float = {"dicht": 0.0, "toe": 0.0, "wip0": 5.0, "wip1": 9.0}[stand]
		var y := k.position.y - op
		if op > 0.0:
			v.blok(k.position.x + 3, y - 1, k.end.x - 3, k.position.y, [R.HOUT[9]], 0, {"kant": false, "lijn": false})
			for x: int in [voet.x + 6, voet.x + 15]:             # twee ogen in het donker
				if op > 6.0: v.ov(x, k.position.y - 4, 2.4, 2.4, R.LAKEN, 0, {"lijn": false, "kant": false}); v.ov(x - 0.5, k.position.y - 3.6, 1.0, 1.4, [R.HOUT[9]], 0, {"lijn": false, "kant": false})
		v._vorm(Rect2(k.position.x - 2, y - 17, k.size.x + 4, 20), func(q: Vector2) -> bool: return q.y < y + 2 and q.y > y - 16 + 7.0 * pow(absf(q.x - voet.x) / 40.0, 3.0), R.HOUT, func(x: int, yy: int) -> int: return 6 if posmod(int(yy - y) + 40, 8) == 7 else _nerf(x, yy, 2, 8), {})
		for x: int in [k.position.x + 12, k.end.x - 18]: v.blok(x, y - 15, x + 6, y + 3, R.IJZER, 3, {})
		v.blok(voet.x - 5, y - 2, voet.x + 5, y + 7, R.OKER, 2, {"rond": 1.5})
		v.blok(voet.x - 1, y + 1, voet.x + 1, y + 4, [R.HOUT[8]], 0, {"kant": false, "lijn": false})
		# een puntje blauw steekt eronderuit, zolang er iemand in zit
		if stand != "toe": v.vh([[k.position.x + 20, y - 4], [k.position.x + 32, y - 4], [k.position.x + 29, y + 3], [k.position.x + 24, y + 6]], R.BLAUW, 3)
	v.omlijn(6)
	return v.plaat(voet, licht)

## Het halve bord. Rechts is het afgebroken: daar komt er straks nog een letter bij, en is het weer heel (`heel`).
static func kistbord(p := {}) -> Art.Plaat:
	const RAND := 6
	var r := M.KISTBORD
	var t := Penseel.new(r.size.x + RAND * 2, r.size.y + RAND * 2)
	t.bk(RAND, RAND, RAND + r.size.x, RAND + r.size.y, R.RIET, {"toon": 3, "rond": 2})
	Spullen._nerf(t, Rect2i(RAND, RAND, r.size.x, r.size.y), R.RIET, 9, 23)
	var h := Rect2i(M.KISTHOUT.position - r.position + Vector2i(RAND, RAND), M.KISTHOUT.size)
	t.bk(h.position.x - 1, h.position.y - 1, h.end.x, h.end.y, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(h.position.x, h.position.y, h.end.x, h.end.y, [Spullen.BORD], {"lijn": false, "glad": true})
	if not p.get("heel", false):                               # links is er een stuk af, met een scheur in tanden: daar gaat het woord verder
		t.verf(Rect2i(0, 0, RAND + 9, r.size.y + RAND * 2), func(x: int, y: int, k: Variant) -> Variant:
			var rand: int = RAND + 4 + [0, 2, 4, 3, 1, -1, 1, 3, 5, 3][posmod(y, 10)]
			return null if x < rand else R.RIET[1] if x == rand else k)
	else: t.st([[RAND + 6, RAND], [RAND + 4, RAND + 4]], 1.0, R.RIET, {"toon": 6, "lijn": false, "op": true})
	t.stip([[RAND + r.size.x - 3, RAND + 2], [RAND + r.size.x - 3, RAND + r.size.y - 3]], R.IJZER[4])
	return TuinLicht.bord(t, Vector2i(RAND, RAND) + Vector2i(M.KIST.get_center().x, M.KIST.end.y) - r.position, h, p.get("licht", false))

static func raambord(p := {}) -> Art.Plaat:
	const RAND := 6
	var r := M.BORD
	var t := Penseel.new(r.size.x + RAND * 2, r.size.y + RAND * 2)
	t.bk(RAND, RAND, RAND + r.size.x, RAND + r.size.y, R.KORAAL, {"toon": 3, "rond": 3})
	t.bk(RAND + 2, RAND + 2, RAND + r.size.x - 2, RAND + r.size.y - 2, R.OKER, {"toon": 2, "rond": 2})
	var h := Rect2i(M.HOUT.position - r.position + Vector2i(RAND, RAND), M.HOUT.size)
	t.bk(h.position.x - 1, h.position.y - 1, h.end.x, h.end.y, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(h.position.x, h.position.y, h.end.x, h.end.y, [Spullen.BORD], {"lijn": false, "glad": true})
	return TuinLicht.bord(t, Vector2i(RAND, RAND) + Vector2i(r.get_center().x, r.end.y) - r.position, h, p.get("licht", false))

# ------------------------------------------------------------------ op de vloer, en in de lucht

static func meelzak(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 330)
	var m := Vector2(M.ZAK)
	var pof: int = p.get("pof", 0)
	var plat := 2.0 if pof == 1 else 0.0
	v.vh(Vel.vloeiend([[m.x - 17, m.y - 2], [m.x - 20, m.y - 14], [m.x - 16, m.y - 27 + plat], [m.x - 12, m.y - 33 + plat], [m.x + 12, m.y - 33 + plat], [m.x + 16, m.y - 27 + plat], [m.x + 20, m.y - 14], [m.x + 17, m.y - 2], [m.x, m.y + 1], [m.x - 17, m.y - 2]]), R.JUTE, func(x: int, y: int) -> int: return 4 if x < m.x - 12 else 1 if x > m.x + 9 else 2 + (1 if (x * 3 + y * 5) % 17 == 0 else 0))
	v.ov(m.x, m.y - 33 + plat, 13.0, 4.6, R.JUTE, 1)
	v.ov(m.x, m.y - 33.4 + plat, 10.6, 3.2, R.DEEG, 0, {"kant": false})
	v.ov(m.x + 1, m.y - 35.5 + plat, 7.0, 3.4, R.DEEG, 0, {"lijn": false, "kant": false})
	# een korenaar op de zak
	v.st([[m.x, m.y - 6], [m.x, m.y - 20]], 1.6, R.OKER, 4, {"lijn": false})
	for i in 4: for s: int in [-1, 1]: v.ov(m.x + s * 3.0, m.y - 11 - i * 3.4, 2.2, 1.5, R.OKER, 3, {"lijn": false, "kant": false})
	v.omlijn(6)
	var uit := v.plaat(M.ZAK, licht)
	if pof == 0: return uit
	var img := Image.create_empty(70, 78, false, Image.FORMAT_RGBA8)      # de wolk is doorzichtig, en van stippen aan de rand
	img.blit_rect(uit.img, Rect2i(Vector2i.ZERO, uit.img.get_size()), Vector2i(35 + uit.dx, 74 + uit.dy))
	var bollen: Array = [[[0, -40, 9], [-8, -38, 6], [8, -39, 7]], [[-2, -48, 12], [-13, -44, 8], [11, -46, 10], [2, -58, 8]], [[-6, -56, 9], [10, -58, 10], [-16, -52, 6], [2, -66, 6]]][pof - 1]
	for y in 78: for x in 70:
		var q := Vector2(x + 0.5 - 35, y + 0.5 - 74)
		var d := -9.0
		for b: Array in bollen: d = maxf(d, b[2] - (q - Vector2(b[0], b[1])).length())
		if d > 2.5 or d > 0.0 and (x + y) % 2 == 0: img.set_pixel(x, y, Color(Color("#FFFBEF") if d > 4.0 else Color("#EFE0CF"), [0.95, 0.85, 0.55][pof - 1]))
	return Art.Plaat.new(img, -35, -74)

static func pet(p := {}) -> Art.Plaat:
	var v := Vel.new(60, 60)
	var k: int = p.get("beeld", 0)
	var op := func(x: float, y: float) -> Array:
		var w := (Vector2(x, y) * 0.8).rotated([-0.10, 0.02, 0.12, 0.02][k])
		return [30 + w.x, 34 + w.y + [0, -1, -2, -1][k]]
	v.vh(Vel.vloeiend([op.call(-17, -4), op.call(-15, -13), op.call(-3, -17), op.call(12, -14), op.call(17, -5), op.call(8, -1), op.call(-8, -1), op.call(-17, -4)]), R.BLAUW, func(x: int, y: int) -> int: return 2 if x + 30 - y > 34 else 3)
	v.vh([op.call(-12, -3), op.call(11, -3), op.call(10, 2), op.call(-11, 2)], R.BLAUW, 5)
	v.vh(Vel.vloeiend([op.call(-11, 1), op.call(0, 0), op.call(10, 1), op.call(6, 6), op.call(-7, 6), op.call(-11, 1)]), R.BLAUW, 7)
	v.ov(op.call(0, -4)[0], op.call(0, -4)[1], 2.4, 2.6, R.OKER, 2)
	v.omlijn(8)
	return v.plaat(Vector2i(30, 34), func(_x: int, _y: int) -> float: return 0.6)
