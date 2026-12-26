# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De twee kramen, recht van voren: houten huisjes met een toonbank, een luik, een zonnescherm en een bord op het dak. Links de viskraam, blauwgroen; rechts de dadelkraam, koraalrood.
## Alles staat op het doek waar het op de plek ook staat (maten.gd), dus het licht valt overal vanzelf goed.
##   kraam({"wie": "vis"})                 het huisje: palen, dak, wat je binnen ziet, en de toonbank      ("vis" of "dadel")
##   luik({"wie": "vis", "stand": "dicht"})      dicht, kier, knipper (op een kier, en de ogen knipperen) of open
##   scherm({"wie": "vis", "stand": 0})    het zonnescherm: 0 opgerold, 1 half, 2 uit
##   bord({"wie": "vis", "licht": false})      met "zwak": 0 tot 2 gloeit alleen de rand, een beetje
## Voetpunt van alles: dat van de kraam.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const TuinLicht := preload("res://plekken/tuin/licht.gd")
const Maat := preload("res://plekken/markt/maten.gd")
const R := preload("res://plekken/markt/rijen.gd")
const T := preload("res://beeld1/rijen.gd")

static func _voet(p: Dictionary) -> Vector2i: return Maat.VIS if p.get("wie", "vis") == "vis" else Maat.DADEL
static func _hout(p: Dictionary) -> Array: return R.TEAL if p.get("wie", "vis") == "vis" else R.KLAP
## Overal hetzelfde, en een heel getal: anders lopen er banen stippels door het hout.
static func licht(_x: int, _y: int) -> float: return 1.0

## Een plank: elke `breed` kolommen een naad, met wat nerf.
static func _plank(x: int, y: int, breed: int, toon: int, zaad: int) -> int:
	var k := floori(x / float(breed))
	var f := posmod(x, breed)
	if f == 0: return toon + 3
	if f == 1: return toon - 1
	var n := Ruis.punt(floori((y + k * 7) / 8.0), x, zaad)
	return toon + (Ruis.heel(k, 3, zaad) % 2) + (1 if n < 0.10 else -1 if n > 0.95 else 0)

static func kraam(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 270)
	var m := _voet(p)
	var hout := _hout(p)
	var x0 := m.x - Maat.HALF
	var x1 := m.x + Maat.HALF
	var gat := Rect2i(Maat.GAT.position + m, Maat.GAT.size)
	var blad := m.y + Maat.TOONBANK
	# de achterwand en de zijkanten van het huisje
	v.blok(x0 + 3, m.y - 126, x1 - 3, m.y, hout, func(x: int, y: int) -> int: return _plank(x - x0, y, 9, 2, 11))
	# binnen is het donker, met een plank achterin
	v.blok(gat.position.x, gat.position.y, gat.end.x, blad, R.DIEP, func(x: int, y: int) -> int:
		var j := y - gat.position.y
		return 7 if j < 6 else 5 if x > gat.end.x - 6 else 6 if x < gat.position.x + 5 else 4, {"kant": false})
	_binnen(v, p, gat)
	# de lijst om de opening
	for q: Array in [[gat.position.x - 3, gat.position.y - 2, gat.position.x, blad], [gat.end.x, gat.position.y - 2, gat.end.x + 3, blad]]: v.blok(q[0], q[1], q[2], q[3], R.HOUT, 2)
	# de toonbank: een dik blad, en eronder een paneel met een streep verf
	v.blok(x0, blad + 6, x1, m.y - 2, hout, func(x: int, y: int) -> int: return _plank(x - x0, y, 9, 2, 5) + (2 if y < blad + 10 else 0))
	v.blok(x0 + 5, blad + 14, x1 - 5, m.y - 8, hout, func(x: int, y: int) -> int: return _plank(x - x0, y, 9, 1, 8))
	v.blok(x0 - 2, blad, x1 + 2, blad + 6, R.HOUT, func(x: int, y: int) -> int: return 1 if y == blad else 3 if Ruis.punt(x / 9, y, 4) < 0.24 else 2)
	v.blok(x0 - 1, m.y - 4, x1 + 1, m.y, R.HOUT, 4)
	# de palen, en een balk onder het dak
	for x: int in [x0, x1 - 5]: v.blok(x, m.y - 128, x + 5, blad, R.HOUT, 2)
	v.blok(x0 - 3, m.y - 130, x1 + 3, m.y - 122, R.HOUT, func(x: int, y: int) -> int: return 3 if Ruis.punt(x / 8, y, 14) < 0.2 else 2)
	_versiering(v, p, Rect2i(x0 + 5, blad + 14, 2 * Maat.HALF - 10, m.y - 8 - blad - 14))
	v.omlijn(6)
	return v.plaat(m, licht)

## Achter de toonbank: bij de vis een net met drijvers en een weegschaal, bij de dadels twee trossen aan hun tak. Het bovenste stuk zit achter het zonnescherm.
static func _binnen(v: Vel, p: Dictionary, gat: Rect2i) -> void:
	if p.get("wie", "vis") == "vis":
		for x in range(gat.position.x + 6, gat.end.x - 6): for j in range(4, 24): if posmod(x + j, 7) == 0 or posmod(x - j, 7) == 0: v.zet(x, gat.position.y + j, R.DIEP, 2)
		for q: Array in [[9, 21, R.KLAP], [18, 23, R.OKER], [54, 22, R.KLAP]]: v.ov(gat.position.x + q[0], gat.position.y + q[1], 3.4, 3.4, q[2], 2, {"bol": true})
		var w := Vector2(gat.position.x + 37, gat.position.y + 33)
		v.blok(w.x - 0.5, gat.position.y, w.x + 0.5, w.y - 13, R.IJZER, 1, {"lijn": false, "kant": false})
		for k: int in [-1, 1]: v.st([[w.x, w.y - 13], [w.x + k * 9, w.y]], 0.9, R.IJZER, 1, {"lijn": false, "kant": false})
		v._vorm(Rect2(w.x - 10, w.y, 20, 6), func(q: Vector2) -> bool: return q.y > w.y and ((q - w) / Vector2(10, 5.4)).length() <= 1.0, R.OKER, 2, {})
	else:
		for k: int in [-1, 1]:                                      # aan elke kant een tros dadels aan zijn tak
			var t := Vector2(gat.get_center().x + k * 23.0, gat.position.y + 15.0)
			v.slinger([[t.x, gat.position.y], [t.x + k * 1.0, t.y], [t.x, t.y + 10.0]], 1.8, R.OKER, 3, {"lijn": false})
			for i in 11:
				var u := i / 10.0
				v.ov(t.x + (Ruis.punt(i, 1, 5 + k) - 0.5) * 9.0 * (1.1 - u * 0.6), t.y + 2.0 + u * 18.0, 2.4, 2.9, R.DADEL, 1 + i % 2, {"kant": false})
				v.zet(int(t.x + (Ruis.punt(i, 1, 5 + k) - 0.5) * 9.0 * (1.1 - u * 0.6)), int(t.y + 0.6 + u * 18.0), R.DADEL, 0)

## Voor op de toonbank: golven bij de vis, palmblad bij de dadels. Geen letters: die staan op het bord.
static func _versiering(v: Vel, p: Dictionary, r: Rect2i) -> void:
	if p.get("wie", "vis") == "vis":
		for rij in 2:
			for x in range(r.position.x + 1, r.end.x - 1):
				var y := r.end.y - 6 - rij * 8 + roundi(2.0 * sin((x + rij * 5) * 0.52))
				for j in 2: v.zet(x, y + j, R.WIT, 1 + j)
	else:
		for k: int in [-1, 1]:
			var m := Vector2(r.get_center().x + k * 17, r.end.y - 3)
			for i in 7:
				var h := deg_to_rad(-90.0 + (i - 3) * 27.0)
				var tip := m + Vector2(cos(h), sin(h)) * (16.0 - absf(i - 3) * 1.4)
				v.st([[m.x, m.y], [tip.x, tip.y]], 2.2, R.GRAS, 3 if i % 2 else 2, {"lijn": false})

# ------------------------------------------------------------------ het luik

## Twee houten deurtjes voor de opening. Open klappen ze plat tegen de palen, en zie je er alleen de smalle kant van.
static func luik(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 270)
	var m := _voet(p)
	var stand: String = p.get("stand", "dicht")
	var gat := Rect2i(Maat.GAT.position + m, Maat.GAT.size)
	var verf: Array = R.WIT if p.get("wie", "vis") == "vis" else R.OKER
	var y0 := gat.position.y
	var y1 := gat.end.y
	if stand == "open":
		for k: int in [-1, 1]:
			var x: float = gat.position.x - 7 if k < 0 else gat.end.x + 1
			v.vh([[x, y0 - 1 - (3 if k < 0 else 0)], [x + 6, y0 - 1 - (3 if k > 0 else 0)], [x + 6, y1 + (2 if k > 0 else -1)], [x, y1 + (2 if k < 0 else -1)]], verf, 2 if k > 0 else 3)
			for j: int in [9, y1 - y0 - 12]: v.blok(x + 1, y0 + j, x + 5, y0 + j + 3, verf, 4, {"lijn": false})
		v.omlijn(5)
		return v.plaat(m, licht)
	var midden := gat.position.x + gat.size.x / 2
	var kier := 0 if stand == "dicht" else 9
	if kier > 0:                                               # donker, met twee ogen erin
		v.blok(midden - kier, y0, midden + kier, y1, R.DIEP, 5, {"kant": false})
		for k: int in [-1, 1]:
			if stand == "knipper": v.blok(midden + k * 4 - 2, y0 + 26, midden + k * 4 + 2, y0 + 27, R.WIT, 3, {"lijn": false, "kant": false})
			else:
				v.ov(midden + k * 4, y0 + 25, 2.9, 3.6, R.WIT, 0, {"lijn": false, "kant": false})
				v.blok(midden + k * 4 - 1, y0 + 24, midden + k * 4 + 1, y0 + 28, R.IJZER, 7, {"lijn": false, "kant": false})
	for k: int in [-1, 1]:
		var a := gat.position.x if k < 0 else midden + kier
		var z := midden - kier if k < 0 else gat.end.x
		v.blok(a, y0, z, y1, verf, func(x: int, y: int) -> int: return _plank(x - a, y, 8, 1, 31 + k))
		for j: int in [7, y1 - y0 - 12]: v.blok(a + 1, y0 + j, z - 1, y0 + j + 5, verf, 3)
		v.st([[a + 3, y1 - 13], [z - 3, y0 + 13]] if k < 0 else [[a + 3, y0 + 13], [z - 3, y1 - 13]], 3.0, verf, 3)
		v.ov(z - 4 if k < 0 else a + 4, y0 + 31, 1.8, 1.8, R.IJZER, 2)
	v.omlijn(5)
	return v.plaat(m, licht)

# ------------------------------------------------------------------ het zonnescherm

## Opgerold is het een dikke rol onder de balk; uit hangt het schuin naar voren, met een geschulpte rand.
static func scherm(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 270)
	var m := _voet(p)
	var stand: int = p.get("stand", 0)
	var y0 := m.y + Maat.SCHERM
	var kleur: Array = R.BLAUW if p.get("wie", "vis") == "vis" else R.KORAAL
	var baan := func(x: float, breed: float) -> bool: return posmod(floori((x - m.x) / breed + 0.5), 2) == 0
	if stand == 0:
		for y in range(y0, y0 + 9):
			for x in range(m.x - 40, m.x + 40):
				var j := y - y0
				var rond: int = [2, 1, 0, 0, 1, 2, 3, 4, 6][j]
				if (j in [0, 8]) and (x in [m.x - 40, m.x + 39]): continue
				v.zet(x, y, kleur if baan.call(x + 0.5 + (j - 4) * 0.5, 10.0) else R.WIT, rond + (1 if x < m.x - 38 else 0))
		for k: int in [-26, 26]: v.blok(m.x + k - 1, y0 - 1, m.x + k + 1, y0 + 10, R.HOUT, 4, {"lijn": false})      # de twee riempjes
	else:
		var hoog := 11 if stand == 1 else 19
		for y in range(y0, y0 + hoog + 6):
			var j := y - y0
			var half := 40.0 + 6.0 * minf(1.0, j / float(hoog)) * (0.6 if stand == 1 else 1.0)
			var breed := half / 4.5
			for x in range(int(m.x - half), int(m.x + half)):
				var u := (x + 0.5 - m.x) / breed
				var f := fposmod(u + 0.5, 1.0) - 0.5
				if j >= hoog and j - hoog > 5.4 * sqrt(maxf(0.0, 1.0 - 4.0 * f * f)): continue
				var toon := (0 if j < 3 else 1) + (1 if j >= hoog - 1 else 0) + (1 if j == hoog - 1 else 0)
				if absf(f) > 0.42: toon += 1
				v.zet(x, y, kleur if baan.call(x + 0.5, breed) else R.WIT, toon)
	v.omlijn(5)
	return v.plaat(m, licht)

# ------------------------------------------------------------------ het bord

## Een stevig bord op het dak van de kraam, op twee korte palen. Van binnen 48 bij 26, leeg en donker: het spel tekent er de letters op.
static func bord(p := {}) -> Art.Plaat:
	var r := Maat.BORD
	var t := Penseel.new(r.size.x + 4, r.size.y + 4)
	t.bk(2, 2, 2 + r.size.x, 2 + r.size.y, R.HOUT, {"toon": 3, "rond": 2})
	Spullen._nerf(t, Rect2i(2, 2, r.size.x, r.size.y), R.HOUT, 9, 4 if p.get("wie", "vis") == "vis" else 7)
	var h := Rect2i(Maat.HOUT.position - r.position + Vector2i(2, 2), Maat.HOUT.size)
	t.bk(h.position.x - 1, h.position.y - 1, h.end.x, h.end.y, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(h.position.x, h.position.y, h.end.x, h.end.y, [Spullen.BORD], {"lijn": false, "glad": true})
	if p.has("zwak"):                                           # een zwakke gloed in de rand, die op en neer gaat: hier is al een lichtje terug
		for x in range(h.position.x - 1, h.end.x + 1): for y in range(h.position.y - 1, h.end.y + 1):
			if not h.has_point(Vector2i(x, y)): t._stip(x, y, (R.HOUT[4] as Color).lerp(Palet.LICHT_D, [0.25, 0.5, 0.75][int(p["zwak"])]))
	return TuinLicht.bord(t, Vector2i(2, 2) - r.position, h, p.get("licht", false))

# ------------------------------------------------------------------ de luiken van het huis

## Twee kleine ramen in het roze huis. stand: 0 allebei dicht, 1 het eerste open, 2 allebei open.
static func huisluiken(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 120)
	var stand: int = p.get("stand", 0)
	for i in 2:
		var m := 238 + i * 21
		var y0 := 46
		v.blok(m - 7, y0 - 2, m + 7, y0 + 24, T.STEEN, 1)
		if i < stand:
			v.blok(m - 5, y0, m + 5, y0 + 22, R.BLAUW, func(x: int, y: int) -> int: return 5 if y < y0 + 2 else 3 if posmod(x + y - m, 17) in [3, 4, 6] else 4, {"kant": false})
			v.blok(m - 5, y0 + 9, m + 5, y0 + 10, T.STEEN, 1, {"lijn": false, "kant": false})
			for k: int in [-1, 1]: v.blok(m + (-10 if k < 0 else 7), y0 - 1, m + (-7 if k < 0 else 10), y0 + 23, R.TEAL, 2)
			v.blok(m - 6, y0 + 19, m + 6, y0 + 24, R.KLAP, 3)
			for q: Array in [[-5, 0], [-2, 1], [1, 0], [4, 1]]: v.stempel(m + q[0] - 1, y0 + 15 + q[1], [".b.", "bab", "gbg"], {"a": [R.CITROEN, 1], "b": [T.BLOEM, 2], "g": [R.GRAS, 4]})
		else:
			for k: int in [-1, 1]:
				var a := m - 5 if k < 0 else m
				v.blok(a, y0, a + 5, y0 + 22, R.TEAL, func(_x: int, y: int) -> int: return 4 if posmod(y - y0, 3) == 2 else 2)
	v.omlijn(5)
	return v.plaat(Vector2i(Maat.HUIS.position.x + 22, Maat.KADE), licht)
