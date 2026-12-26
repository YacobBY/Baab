# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het grote boek van de leeuw: een dik, versleten plakboek op een lage tafel, zo groot als een bed. Een kaft van pakpapier met vlekken, plakband en plaatjes erop, een rood elastiek
## eromheen, en briefjes die eruit steken. Geen pronkboek: geen standaard, geen gouden rand, geen stralen (docs/VERHAAL-3.md). De rug zit rechts, want zo gaat een Arabisch boek.
##   Boek.boek({"stand": "dicht"})      dicht · los (het elastiek springt weg) · gaat0 gaat1 (de kaft klapt naar rechts) · open (twee bladzijden die slapen) · goud (de rechter is wakker)
##                                      leeg (alleen het hokje bovenaan) · slaat0 slaat1 slaat2 (een bladzijde slaat om, van links naar rechts)
## Hoe het er groot uitziet, met een woord erop, is van spel/kern/regie/boek.gd.
const Vel := preload("res://plekken/werkplaats/vel.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Zaal := preload("zaal.gd")
const LEEG: Color = Palet.HOUT[6]

## De tafel: laag en breed, met een lap erover. Overal kruimels.
static func tafel(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := float(M.TAFEL.x)
	var o := float(M.TAFEL.y)
	for x: float in [m - 55, m + 48]: v.blok(x, o - 12, x + 7, o, R.HOUT, 4)
	v.vh([[m - 50, o - 26], [m + 50, o - 26], [m + 59, o - 14], [m - 59, o - 14]], R.HOUT, 2)
	v.blok(m - 59, o - 14, m + 59, o - 9, R.HOUT, 3)
	v.vh([[m - 38, o - 26], [m + 38, o - 26], [m + 44, o - 14], [m - 44, o - 14]], R.LAK, 4, {"lijn": false})
	for x in range(int(m) - 44, int(m) + 44):                                 # de lap hangt over de rand, met een schulp
		var laag := 5 + int(2.4 * absf(sin((x - m) * PI / 11.0)))
		for d in laag: v.zet(x, int(o) - 14 + d, R.STEEN if d == laag - 1 or posmod(x - int(m), 22) < 2 else R.LAK, 2 if d == laag - 1 or posmod(x - int(m), 22) < 2 else 3 + int(d == 0) * -1)
	v.omlijn(6)
	return v.plaat(M.TAFEL, Zaal.licht)

# de hoeken van de kaft: achter smaller dan voor, want je kijkt er schuin op. Van voren is het boek VOOR tot M.BOEK.y dik
const ACHTER := 202.0
const VOOR := 246.0
const HALF_A := 44.0
const HALF_V := 51.0

static func boek(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new(270, 360)
	var m := float(M.BOEK.x)
	if stand in ["dicht", "los", "gaat0", "gaat1"]: _dicht(v, m, stand)
	else: _open(v, m, stand)
	return v.plaat(M.BOEK, Zaal.licht)

## Waar kolom `u` (-1 links, 1 rechts) van de kaft ligt op rij y.
static func _x(m: float, u: float, y: float) -> float: return m + u * lerpf(HALF_A, HALF_V, (y - ACHTER) / (VOOR - ACHTER))

static func _dicht(v: Vel, m: float, stand: String) -> void:
	_blok_bladen(v, m)
	if stand.begins_with("gaat"):                                             # de kaft gaat omhoog, naar rechts toe: daaronder ligt de eerste bladzijde
		v.vh([[m - HALF_A + 1, ACHTER], [m + HALF_A, ACHTER], [m + HALF_V, VOOR], [m - HALF_V + 1, VOOR]], R.STEEN, 1)
		var ver := stand == "gaat1"
		var x := m + (36.0 if ver else 8.0)
		var hoog := 40.0 if ver else 28.0
		var rug := [[m + HALF_A, ACHTER], [m + HALF_V, VOOR]]
		v.vh([[x, ACHTER - hoog], rug[0], rug[1], [x + 5, VOOR - hoog]], R.KAFT, 3)
		v.vh([[x + 4, ACHTER - hoog + 6], [rug[0][0] - 2, ACHTER + 1], [rug[1][0] - 3, VOOR - 6], [x + 8, VOOR - hoog - 5]], R.STEEN, 2, {"kant": false, "lijn": false})
		v.omlijn(6)
		return
	# een kaft van pakpapier, met kreukels en vlekken
	v.vh([[m - HALF_A, ACHTER], [m + HALF_A, ACHTER], [m + HALF_V, VOOR], [m - HALF_V, VOOR]], R.KAFT, func(x: int, y: int) -> int:
		var k := Ruis.vlek(x, y * 1.6, 9.0, 8)
		return 4 if k < 0.26 else 2 if k > 0.76 else 3)
	for y in range(203, 246): for x in range(114, 218):
		for q: Array in [[205.0, 235.0, 7.4, 4.8], [124.0, 241.0, 5.0, 2.8]]:   # kringen van een kopje
			var a := Vector2((x + 0.5 - q[0]) / q[2], (y + 0.5 - q[1]) / q[3]).length()
			if a < 1.0 and a > 0.70 and v.vol(x, y): v.tint(x, y, 2)
	# de rug zit rechts: van leer, met een pleister erop
	v.vh([[_x(m, 0.86, ACHTER), ACHTER], [m + HALF_A, ACHTER], [m + HALF_V, VOOR], [_x(m, 0.86, VOOR), VOOR]], R.LAK, 5, {"lijn": false})
	for y in range(int(ACHTER) + 2, int(VOOR) - 1, 3): v.zet(int(_x(m, 0.84, y)), y, R.STEEN, 2)      # de steken
	# plakband over de hoeken, en plaatjes: een visje, een sterretje, een pootje en een hartje
	v.vh([[m - HALF_A - 1, ACHTER + 8], [m - HALF_A + 8, ACHTER], [m - HALF_A + 13, ACHTER], [m - HALF_A - 2, ACHTER + 14]], R.TEAL, 2, {"kant": false, "lijn": false, "op": true})
	v.vh([[m - HALF_V, VOOR - 13], [m - HALF_V + 15, VOOR], [m - HALF_V + 9, VOOR], [m - HALF_V, VOOR - 8]], R.CITROEN, 3, {"kant": false, "lijn": false, "op": true})
	_plaatje(v, int(m) - 47, 222, ["..bbb..b", ".bbbbbbb", "bwbbbbb.", ".bbbbbbb", "..bbb..b"], {"b": [R.BLAUW, 3], "w": [R.STEEN, 0]})
	_plaatje(v, int(m) + 32, 214, ["..g..", "ggggg", ".ggg.", ".g.g."], {"g": [R.GOUD, 1]})
	_plaatje(v, int(m) + 33, 223, [".r.r.", "rrrrr", "rrrrr", ".rrr.", "..r.."], {"r": [R.ROOD, 2]})
	_plaatje(v, int(m) - 6, 240, [".g.g.", "g...g", ".ggg.", "ggggg"], {"g": [R.GROEN, 4]})
	# het etiket: donker, op een stuk papier met een gescheurde rand
	var q: Array = M.BOEKBORD
	for y in range(q[1] - 3, q[3] + 3):
		for x in range(q[0] - 3, q[2] + 3):
			var rand: int = mini(mini(x - q[0] + 3, q[2] + 2 - x), mini(y - q[1] + 3, q[3] + 2 - y))
			if rand == 0 and Ruis.punt(x / 3, y / 3, 3) < 0.45: continue
			v.zet(x, y, R.STEEN, 1 if rand < 2 else 4)
	# het elastiek: om het hele boek heen, aan de kant waar het opengaat
	if stand == "dicht":
		v.vh([[_x(m, -0.80, ACHTER), ACHTER - 1.4], [_x(m, -0.72, ACHTER), ACHTER - 1.4], [_x(m, -0.72, VOOR), VOOR], [_x(m, -0.80, VOOR), VOOR]], R.ROOD, 2)
		v.blok(_x(m, -0.80, VOOR), VOOR, _x(m, -0.72, VOOR), M.BOEK.y, R.ROOD, 3, {"lijn": true})
	else:                                                                      # los: het krult door de lucht
		v.slinger([[m - 42, VOOR - 4], [m - 38, VOOR - 30], [m - 20, VOOR - 50], [m + 2, VOOR - 42], [m - 6, VOOR - 28], [m - 14, VOOR - 46], [m + 12, VOOR - 66], [m + 28, VOOR - 60]], 2.6, R.ROOD, 2)
	v.omlijn(6)
	for y in range(q[1], q[3]): for x in range(q[0], q[2]): v.kleur(x, y, LEEG)

## De dikte van het boek: honderden bladzijden, met briefjes in alle kleuren ertussen. Aan de open kant puilt het uit: er zit te veel in.
static func _blok_bladen(v: Vel, m: float, half := HALF_V) -> void:
	var o := float(M.BOEK.y)
	v.vh([[m - half, VOOR], [m + half, VOOR], [m + half - 1, o], [m - half - 1, o]], R.STEEN, func(x: int, y: int) -> int:
		var golf := y + int(1.3 * sin(x * 0.11))
		return [1, 2, 4][posmod(golf, 3)] + int(Ruis.punt(x / 5, y, 12) < 0.18))
	v.blok(m - half - 2, o - 3, m + half + 1, o, R.KAFT, 5, {"lijn": false})
	v.blok(m + half - 4, VOOR, m + half + 1, o, R.LAK, 5, {"lijn": false})
	for q: Array in [[-33, 3, 9, R.CITROEN, 1], [-19, 8, 7, R.BLOEM, 2], [-4, 2, 8, R.GROEN, 2], [9, 7, 9, R.BLAUW, 2], [24, 3, 7, R.LAK, 1], [34, 8, 8, R.CITROEN, 2]]:
		v.blok(m + q[0], VOOR + q[1], m + q[0] + q[2], VOOR + q[1] + 6, q[3], q[4])

static func _plaatje(v: Vel, x: int, y: int, rijen: Array, wat: Dictionary) -> void:
	for j in rijen.size(): for i in rijen[j].length(): if wat.has(rijen[j][i]): v.zet(x + i, y + j, wat[rijen[j][i]][0], wat[rijen[j][i]][1])

# ------------------------------------------------------------------ open

## Een punt op een open bladzijde: u van 0 (de rug in het midden) tot 1 (de buitenrand), h van 0 (achter) tot 1 (voor); kant -1 links, 1 rechts. De bladzijden bollen.
static func _punt(m: float, kant: int, u: float, h: float) -> Vector2:
	var half := lerpf(46.0, 53.0, h)
	return Vector2(m + kant * u * half, lerpf(205.0, 248.0, h) - 6.0 * sin(clampf(u, 0.0, 1.0) * PI) * (1.0 - 0.2 * h) + 3.0 * (1.0 - u))

static func _bladzij(v: Vel, m: float, kant: int, toon: int, tot := 1.0) -> void:
	var om := []
	for i in 9: om.append(_punt(m, kant, tot * i / 8.0, 0.0))
	for i in 9: om.append(_punt(m, kant, tot * (8 - i) / 8.0, 1.0))
	v.vh(om.map(func(q: Vector2) -> Array: return [q.x, q.y]), R.STEEN, func(x: int, _y: int) -> int: return toon + (2 if absf(x + 0.5 - m) < 2.0 else 1 if absf(x + 0.5 - m) < 6.0 else 0))

## Een vakje op de bladzijde, tussen u0 en u1 en tussen h0 en h1.
static func _vak(v: Vel, m: float, kant: int, u0: float, u1: float, h0: float, h1: float, rij: Array, toon: int, open := false) -> void:
	var om := []
	for i in 5: om.append(_punt(m, kant, lerpf(u0, u1, i / 4.0), h0))
	for i in 5: om.append(_punt(m, kant, lerpf(u1, u0, i / 4.0), h1))
	var punten := om.map(func(q: Vector2) -> Array: return [q.x, q.y])
	if open: v.st(punten + [punten[0]], 1.0, rij, toon, {"kant": false, "lijn": false})
	else: v.vh(punten, rij, toon, {"kant": false, "lijn": false})

static func _open(v: Vel, m: float, stand: String) -> void:
	var o := float(M.BOEK.y)
	# de kaft eronder, en de dikte van de bladzijden
	v.vh([[m - 49, 204], [m + 49, 204], [m + 56, o], [m - 56, o]], R.KAFT, 4)
	v.vh([[m - 53, 247], [m + 53, 247], [m + 53.6, o - 3], [m - 53.6, o - 3]], R.STEEN, func(x: int, y: int) -> int: return [1, 2, 4][posmod(y + int(1.3 * sin(x * 0.11)), 3)] + int(Ruis.punt(x / 5, y, 12) < 0.18))
	for q: Array in [[-44, 4, 8, R.CITROEN, 1], [-28, 8, 7, R.BLOEM, 2], [-12, 5, 8, R.GROEN, 2], [14, 7, 8, R.BLAUW, 2], [32, 4, 8, R.LAK, 1]]: v.blok(m + q[0], VOOR + q[1], m + q[0] + q[2], VOOR + q[1] + 6, q[3], q[4])
	for kant: int in [-1, 1]: _bladzij(v, m, kant, 1)
	var goud := stand == "goud"
	# links: vol geplakt, zoals een plakboek hoort. Alles slaapt, dus het is dof: een plaatje met plakband, een kaartje, en wat er ooit bij geschreven werd
	_vak(v, m, -1, 0.44, 0.90, 0.08, 0.50, R.KAFT, 1)
	_vak(v, m, -1, 0.50, 0.84, 0.15, 0.43, R.TEAL, 1)
	_vak(v, m, -1, 0.62, 0.74, 0.05, 0.12, R.CITROEN, 2)
	_vak(v, m, -1, 0.12, 0.36, 0.20, 0.42, R.BLOEM, 0)
	_vak(v, m, -1, 0.12, 0.36, 0.20, 0.42, R.BLOEM, 3, true)
	for h: float in [0.60, 0.70, 0.80, 0.90]: _vak(v, m, -1, 0.16 + 0.1 * fposmod(h * 13.0, 1.0), 0.84 - 0.16 * fposmod(h * 7.0, 1.0), h, h + 0.03, R.KAFT, 3)
	# rechts: de bladzijde waar het om gaat. Bovenaan het hokje, dan de lijst voor de tekening, en eronder het bord
	_vak(v, m, 1, 0.40, 0.68, 0.05, 0.16, R.KAFT, 4, true)
	if stand == "leeg": _vak(v, m, 1, 0.48, 0.60, 0.09, 0.12, R.KAFT, 5)          # daar slaapt een klein woord
	else:
		_vak(v, m, 1, 0.22, 0.86, 0.23, 0.62, R.GOUD if goud else R.STEEN, 0 if goud else 2)
		_vak(v, m, 1, 0.22, 0.86, 0.23, 0.62, R.LAK if goud else R.KAFT, 4 if goud else 4, true)
		_vak(v, m, 1, 0.30, 0.78, 0.70, 0.90, R.HOUT, 4)
		for i in 3: _vak(v, m, 1, 0.36 + i * 0.14, 0.44 + i * 0.14, 0.77, 0.84, R.GOUD if goud else R.BLAUW, 1 if goud else 3)      # drie vormen erop
	if goud:                                                                   # een lantaarn van licht
		var q := _punt(m, 1, 0.54, 0.42)
		_plaatje(v, int(q.x) - 3, int(q.y) - 6, ["...o...", "..ooo..", ".ooooo.", ".owwwo.", ".owwwo.", ".owwwo.", ".ooooo.", "..ooo.."], {"o": [R.LAK, 3], "w": [R.STEEN, 0]})
	if stand.begins_with("slaat"):                                             # een bladzijde halverwege: hij komt omhoog, en gaat naar rechts
		var k := stand.right(1).to_int()
		var uit: float = [-36.0, 14.0, 40.0][k]
		var hoog: float = [20.0, 36.0, 18.0][k]
		var onder := _punt(m, 1, 0.0, 1.0)
		var achter := _punt(m, 1, 0.0, 0.0)
		v.vh([[achter.x, achter.y], [achter.x + uit * 0.5, achter.y - hoog * 0.8], [achter.x + uit, achter.y - hoog], [onder.x + uit * 1.1, onder.y - hoog], [onder.x + uit * 0.6, onder.y - hoog * 0.7], [onder.x, onder.y]], R.STEEN, 0)
	# kruimels tussen de bladzijden: hij eet en leest tegelijk
	for q: Array in [[m - 6, 239], [m + 4, 243], [m - 30, 244], [m + 24, 210], [m - 18, 214], [m + 40, 241]]: v.zet(int(q[0]), int(q[1]), R.KAFT, 5)
	v.omlijn(6)
