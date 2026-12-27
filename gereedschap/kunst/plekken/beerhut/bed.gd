# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het bed van de beer: met een hoge houten achterkant, en een dikke deken vol bobbels. Voetpunt van alles: M.BEDVOET.
##   bed({})                       de palen, de achterkant, het laken en de rand
##   bord({"licht": false})        van binnen 74 bij 36, leeg en donker: het spel tekent er de letters op. Boven de beer, ook als hij ligt
##   deken({"stand": ...})         bobbels (zo begint het), bobbel0 tot 2 (die beweegt), plat, slaapt0 en slaapt1 (hij ligt eronder, en ademt), overeind (alleen zijn benen)
##   kussen({})                    het grote hoofdkussen, als hij gaat liggen
## De beer ligt tussen het bed en de deken in: daarom zijn het losse dingen.
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const TuinLicht := preload("res://plekken/tuin/licht.gd")
const Kamer := preload("res://plekken/beerhut/kamer.gd")
const M := preload("res://plekken/beerhut/maten.gd")
const R := preload("res://plekken/beerhut/rijen.gd")

static func licht(x: int, y: int) -> float: return Kamer.licht(x, y) - 0.7

static func _nerf(x: int, y: int, toon: int, zaad: int) -> int:
	var n := Ruis.punt(floori((x + y * 7) / 13.0), y, zaad)
	return toon + (1 if n < 0.16 else -1 if n > 0.94 else 0)

static func bed(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 270)
	var b := M.BED
	# de achterkant: in het midden hoger, om het bord heen
	var top := func(x: float) -> float: return 150.0 - 26.0 * exp(-pow((x - 100.0) / 56.0, 4.0))
	v._vorm(Rect2(b.position.x + 4, 120, b.size.x - 8, 100), func(q: Vector2) -> bool: return q.x > 4 and q.x < b.end.x - 4 and q.y < 220.0 and q.y > top.call(q.x), R.HOUT, func(x: int, y: int) -> int:
		var diep: float = y - top.call(x)
		if diep < 3.0: return 1
		if diep < 7.0: return 2 if diep < 6.0 else 5
		return 5 if posmod(x, 26) == 0 else 2 if posmod(x, 26) == 1 else _nerf(y, x, 3, 9), {})
	# het matras, met een laken eroverheen
	v.blok(6, 200, b.end.x - 6, 234, R.LAKEN, func(x: int, y: int) -> int: return 1 if y < 205 else 3 + (1 if posmod(x, 9) == 0 else 0), {"rond": 3.0})
	# de rand aan onze kant, en de poten
	v.blok(4, 230, b.end.x - 4, 243, R.HOUT, func(x: int, y: int) -> int: return 1 if y < 232 else _nerf(x, y, 3, 4), {})
	for x: int in [44, 104, 164]: v.ov(x, 237, 2.4, 2.2, R.OKER, 3)
	for x: int in [b.position.x + 1, b.end.x - 12]:
		v.blok(x, 134, x + 11, 250, R.HOUT, func(xx: int, y: int) -> int: return _nerf(y, xx, 2, 7), {})
		v.blok(x - 1, 224, x + 12, 246, R.HOUT, 3, {})
		v.blok(x + 1, 248, x + 10, 252, R.HOUT, 5, {})
		v._vorm(Rect2(x - 1.5, 121, 14, 14), func(q: Vector2) -> bool: return (q - Vector2(x + 5.5, 128)).length() <= 7.0, R.HOUT, 2, {"bol": true})
	v.omlijn(6)
	return v.plaat(M.BEDVOET, licht)

static func bord(p := {}) -> Art.Plaat:
	const RAND := 6
	var r := M.BORD
	var t := Penseel.new(r.size.x + RAND * 2, r.size.y + RAND * 2)
	t.bk(RAND, RAND, RAND + r.size.x, RAND + r.size.y, R.RIET, {"toon": 3, "rond": 3})
	Spullen._nerf(t, Rect2i(RAND, RAND, r.size.x, r.size.y), R.RIET, 9, 23)
	var h := Rect2i(M.HOUT.position - r.position + Vector2i(RAND, RAND), M.HOUT.size)
	t.bk(h.position.x - 1, h.position.y - 1, h.end.x, h.end.y, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(h.position.x, h.position.y, h.end.x, h.end.y, [Spullen.BORD], {"lijn": false, "glad": true})
	for q: Vector2i in [Vector2i(2, 2), Vector2i(r.size.x - 3, 2), Vector2i(2, r.size.y - 3), Vector2i(r.size.x - 3, r.size.y - 3)]: t.stip([[RAND + q.x, RAND + q.y]], R.IJZER[4])
	return TuinLicht.bord(t, Vector2i(RAND, RAND) + M.BEDVOET - r.position, h, p.get("licht", false))

# ------------------------------------------------------------------ de deken

## Hoe hoog de deken ligt op kolom x: 0 = plat, meer = een bobbel.
static func _hoog(x: float, stand: String) -> float:
	var bult := func(m: float, hoog: float, breed: float) -> float: return hoog * pow(maxf(0.0, 1.0 - pow(absf(x - m) / breed, 2.4)), 0.8)
	var uit := 1.6 * sin(x * 0.11) + 0.9 * sin(x * 0.27 + 1.0)
	if stand.begins_with("bobbel"):
		for i in 3:
			var beweegt := stand == "bobbel%d" % i
			uit = maxf(uit, bult.call(M.UILEN[i].x + (2.0 if beweegt else 0.0), 26.0 if beweegt else 18.0, 17.0 if beweegt else 16.0))
		uit = maxf(uit, bult.call(118.0, 9.0, 26.0))
	elif stand.begins_with("slaapt"):                             # een berg: zijn buik, zijn knieen, en aan het eind zijn tenen
		var adem := 2.0 if stand == "slaapt1" else 0.0
		uit = maxf(uit, maxf(bult.call(106.0, 27.0 + adem, 52.0), maxf(bult.call(56.0, 19.0 + adem * 0.5, 34.0), bult.call(22.0, 21.0, 12.0))))
	elif stand == "overeind": uit = maxf(uit, maxf(bult.call(120.0, 17.0, 42.0), bult.call(76.0, 15.0, 16.0)))
	return uit

static func deken(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "bobbels")
	var v := Vel.new(270, 270)
	var eind := 139.0 if stand.begins_with("slaapt") else 160.0 if stand == "overeind" else 200.0      # ligt hij erin, dan is de deken bij zijn kop teruggeslagen
	for x in range(8, int(eind)):
		var top := M.DEKEN - _hoog(x, stand)
		var zoom := 239.0 + 1.6 * sin(x * 0.21)
		var helling := _hoog(x + 1.5, stand) - _hoog(x - 1.5, stand)      # boven nul: de kant links van een bobbel, en die is donker
		for y in range(floori(top), ceili(zoom)):
			var diep := y - top
			var bol := maxf(0.0, 1.0 - diep / 30.0)                 # naar beneden toe zie je de bobbels minder
			var xx := x + 0.5
			var yy := y + 0.0 + (M.DEKEN - top) * (0.55 * bol)      # de lapjes lopen mee over de bobbels
			var lap := Vector2i(floori((xx - 8.0) / 16.0), floori((yy - 194.0) / 15.0))
			var fx := fposmod(xx - 8.0, 16.0)
			var fy := fposmod(yy - 194.0, 15.0)
			var rij: Array = R.DEKEN if (lap.x + lap.y) % 2 == 0 else R.LILA
			var t := 2.0 + helling * 1.1 * bol + (0.9 if diep > 24.0 else 0.0)
			if diep < 2.0: t -= 1.0
			if fx < 1.0 or fy < 1.0: t += 1.0                        # het stiksel
			elif (lap.x + lap.y) % 2 == 0 and absf(fx - 8.0) + absf(fy - 7.5) < 2.6:
				rij = R.VANILLE                                       # een geel sterretje op elk tweede lapje
				t -= 0.6
			if y > zoom - 5.0:
				rij = R.OKER
				t = 2.0 + (1.0 if posmod(x, 6) == 0 else 0.0) + (1.0 if y > zoom - 2.0 else 0.0)
			v.zet(x, y, rij, clampi(roundi(t), 0, 6))
	if eind < 199.0:                                               # de teruggeslagen rand
		for y in range(floori(M.DEKEN - _hoog(eind - 8.0, stand)) - 1, 241):
			for x in range(int(eind) - 9, int(eind) + 3 + int(1.6 * sin(y * 0.3))): v.zet(x, y, R.LAKEN, 1 + (1 if x < eind - 6 else 0) + (1 if y > 224 else 0))
	v.omlijn(6)
	return v.plaat(M.BEDVOET, licht)

static func kussen(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 270)
	v.vh(Vel.vloeiend([[142, 212], [139, 190], [146, 174], [170, 171], [196, 173], [203, 188], [201, 212]]), R.LAKEN, func(x: int, y: int) -> int: return 1 + (1 if x < 152 else 0) + (1 if y > 200 else 0), {})
	for q: Array in [[[150, 180], [156, 186]], [[194, 179], [189, 186]], [[172, 176], [172, 180]]]: v.st(q, 1.2, R.LAKEN, 3, {"lijn": false, "kant": false})
	v.omlijn(6)
	return v.plaat(M.BEDVOET, licht)
