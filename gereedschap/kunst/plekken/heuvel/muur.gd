# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De muur van de moerbeituin, recht van voren: honingkleurige steen met een rand van witte dekstenen, links het poortje met zijn pannendak, en in het midden een glazen kas die tegen de
## muur leunt. Wat beweegt of open kan (de deur, het bord, het grote raam) staat er los op: dat hoort bij plek.gd.
##   Muur.teken() -> Image      270 bij 360, doorzichtig waar geen muur is
const Doek := preload("res://beeld1/doek.gd")
const Groen := preload("res://beeld1/groen.gd")
const Ruis := preload("res://kern/ruis.gd")
const T := preload("res://beeld1/rijen.gd")
const R := preload("res://plekken/heuvel/rijen.gd")
const Hout := preload("res://plekken/dak/rijen.gd")

const TOP := 158                       ## bovenkant van de dekstenen
const VOET := 262                      ## hier raakt de muur de grond
const EIND := 194                      ## hier houdt hij op
const POORT := [3, 81]                 ## het poortje, van en tot
const NOK := 126                       ## bovenkant van het dakje
const DEUR_X := 42.0                   ## het midden van de deur
const BOOG := 222                      ## hier begint de boog; daaronder zijn de kanten recht
const HALF := 30.0                     ## half zo breed als de opening
const KAS := [90, 186]                 ## de kas, van en tot
const RAAM := Rect2i(106, 176, 64, 57) ## daar hangt het grote raam (een los ding), met zijn lijst

## Zit (x, y) in de opening van de deur? `groei`: zoveel ruimer.
static func in_deur(x: float, y: float, groei := 0.0) -> bool:
	if y >= VOET: return false
	return absf(x - DEUR_X) <= HALF + groei if y >= BOOG else Vector2(x - DEUR_X, y - BOOG).length() <= HALF + groei

static func teken() -> Image:
	var d := Doek.new(270, 360)
	# twee cipressen in de tuin, achter het poortje
	for q: Array in [[25, 118, 5.4, 21, 7], [12, 112, 6.6, 30, 3]]:
		Groen.bos(d, [[q[0], q[1], q[2], q[3]], [q[0], q[1] - q[3] * 0.55, q[2] * 0.62, q[3] * 0.72], [q[0], q[1] - q[3] * 0.95, q[2] * 0.36, q[3] * 0.42]], [[".a.", "abb", ".bc"], ["ab", "bc", ".c"]], R.GRAS, {"zaad": q[4], "toon": 4, "vol": true, "stap": 2.6, "steil": 2.8})
	_muur(d)
	_poortje(d)
	_kas(d)
	_groen(d)
	return d.klaar(_licht)

## Rechts is het lichter dan links, en vlak onder de dekstenen en bij de grond wat donkerder.
static func _licht(x: int, y: int) -> float:
	return 1.1 - 0.8 * clampf(x / 200.0, 0.0, 1.0) + (0.5 if y > VOET - 9 else 0.0)

## Welke steen, en hoe ver deze pixel van zijn randen ligt: [nummer, rij, links, rechts, boven, onder].
static func _blok(x: int, y: int, hoog: int, breed: float, zaad: int) -> Array:
	var rij := floori((y - TOP) / float(hoog))
	var begin := func(k: int) -> int: return roundi((k + (0.5 if rij & 1 else 0.0)) * breed + (Ruis.punt(k, rij, zaad) - 0.5) * breed * 0.46)
	var k := floori(x / breed - (0.5 if rij & 1 else 0.0))
	if x < begin.call(k): k -= 1
	elif x >= begin.call(k + 1): k += 1
	return [k, rij, x - begin.call(k), begin.call(k + 1) - 1 - x, posmod(y - TOP, hoog), hoog - 1 - posmod(y - TOP, hoog)]

static func _steen(d: Doek, x: int, y: int, zaad: int, bij := 0) -> void:
	var q := _blok(x, y, 11, 21.0, zaad)
	var toon: int = [1, 2, 1, 1, 2, 3, 1][Ruis.heel(q[0], q[1], zaad + 2) % 7]
	if q[5] == 0 or q[2] == 0: toon = 4                       # de voeg
	elif (q[2] == 1 or q[3] == 0) and (q[4] == 0 or q[5] == 1): toon += 1      # ronde hoeken
	elif q[4] == 0 or q[3] == 0: toon -= 1                    # boven en rechts vangt hij licht
	elif q[5] == 1 or q[2] == 1: toon += 1
	elif Ruis.vlek(x * 1.2, y * 1.6, 5.0, zaad + 9) < 0.20: toon += 1
	d.zet(x, y, R.STEEN, toon + bij)

static func _muur(d: Doek) -> void:
	for y in range(TOP, VOET):
		for x in EIND: _steen(d, x, y, 3, 1 if y == TOP + 9 else 0)
	# de dekstenen: wit, en een klein stukje breder dan de muur
	for x in range(0, EIND + 3):
		for j in 9:
			var i := posmod(x + 7, 26)
			if x >= EIND + 2 and j in [0, 8]: continue
			d.zet(x, TOP + j, T.STEEN, 4 if i == 0 else -1 if j == 0 or i == 25 and j < 7 else 3 if j == 7 else 4 if j == 8 else 0 if j < 4 else 1)
	# het eind van de muur vangt de zon
	for y in range(TOP + 9, VOET): for x in range(EIND - 3, EIND): d.tint(x, y, -1)

static func _poortje(d: Doek) -> void:
	for y in range(NOK + 16, VOET):
		for x in range(POORT[0], POORT[1]):
			_steen(d, x, y, 8)
			if x == POORT[0]: d.tint(x, y, 2)
			elif x >= POORT[1] - 2: d.tint(x, y, -1)
	for y in range(TOP, VOET): for x in range(POORT[1], POORT[1] + 5): d.tint(x, y, 2 if x < POORT[1] + 3 else 1)      # de muur ligt hier iets verder naar achteren
	# een rand van witte steen om de deur, met een sluitsteen
	for y in range(int(BOOG - HALF) - 8, VOET):
		for x in range(int(DEUR_X - HALF) - 8, int(DEUR_X + HALF) + 9):
			if in_deur(x + 0.5, y + 0.5) or not in_deur(x + 0.5, y + 0.5, 7.0): continue
			var q := Vector2(x + 0.5 - DEUR_X, y + 0.5 - BOOG)
			var naad := posmod(y - BOOG, 13) == 0 if q.y > 0.0 else fposmod(rad_to_deg(q.angle()) + 9.0, 18.0) * (HALF + 3.0) / 57.3 < 1.0
			var buiten := not in_deur(x + 0.5, y + 0.5, 6.0)
			var binnen := in_deur(x + 0.5, y + 0.5, 1.0)
			var zon := q.normalized().dot(Vector2(0.6, -0.8)) if q.y < 0.0 else signf(q.x) * 0.6
			d.zet(x, y, T.STEEN, 4 if naad else (2 if zon < 0.2 else 0) if buiten else (4 if zon > 0.0 else 1) if binnen else 0 if zon > 0.0 else 1)
	for y in range(int(BOOG - HALF) - 10, int(BOOG - HALF) + 1): for x in range(36, 49):
		var smal := (y - int(BOOG - HALF) + 10) / 5
		if x >= 36 + smal and x <= 48 - smal: d.zet(x, y, T.STEEN, 4 if x == 36 + smal else 3 if y == int(BOOG - HALF) else -1 if y == int(BOOG - HALF) - 10 or x == 48 - smal else 0)
	# de drempel
	for y in range(VOET - 3, VOET + 3): for x in range(6, 79): d.zet(x, y, T.STEEN, -1 if y < VOET else 1 if y < VOET + 2 else 4)
	_dakje(d)

## Een dak van ronde pannen: twee rijen, en een nok erop.
static func _dakje(d: Doek) -> void:
	var m := (POORT[0] + POORT[1]) / 2.0
	for y in range(NOK, NOK + 20):
		var j := y - NOK
		var half := 36.0 + j * 0.42
		for x in range(int(m - half - 1), int(m + half + 2)):
			var u := (x + 0.5 - m) / half
			if absf(u) > 1.0: continue
			var f := fposmod(u * 7.5, 1.0)
			var bol := 4 if f < 0.12 else 2 if f < 0.30 else 1 if f < 0.55 else 0 if f < 0.80 else 2
			if j < 4: d.zet(x, y, T.DAK, 1 if j == 0 else 3 if j == 3 or posmod(x - 2, 11) == 0 else 2)
			elif j < 18: d.zet(x, y, T.DAK, bol + (1 if j in [4, 11] else 0) + (2 if j in [10, 17] else 0))
			elif f > 0.14 and f < 0.86: d.zet(x, y, T.DAK, 4 if j == 18 else 6)
	for x in range(POORT[0], POORT[1]): for j in 4: if d._rij[(NOK + 18 + j) * 270 + x] == Doek.LEEG or j > 1: d.zet(x, NOK + 18 + j, R.STEEN, 5 if j < 3 else 3)      # de schaduw eronder

# ------------------------------------------------------------------ de kas

## Zo ver steekt de kas opzij op rij y: het dak loopt naar boven toe iets smaller.
static func _kas_half(y: int) -> float: return 48.0 if y >= 176 else 48.0 - (176 - y) * 0.45

static func _kas(d: Doek) -> void:
	var m := (KAS[0] + KAS[1]) / 2.0
	# de schaduw op de muur, links ervan
	for y in range(TOP + 9, VOET): for x in range(KAS[0] - 5, KAS[0]): d.tint(x, y, 2 if x > KAS[0] - 4 else 1)
	# onder: een laag muurtje van baksteen, met een witte rand
	for y in range(238, VOET):
		for x in range(KAS[0], KAS[1]):
			var rij := (y - 238) / 6
			var u := posmod(x + (5 if rij % 2 else 0), 11)
			var voeg := (y - 238) % 6 == 5 or u == 10
			d.zet(x, y, R.STEEN if voeg else T.DAK, 3 if voeg else 1 + Ruis.heel((x + (5 if rij % 2 else 0)) / 11, rij, 6) % 2 + (-1 if (y - 238) % 6 == 0 or u == 9 else 0))
	for y in range(234, 239): for x in range(KAS[0] - 2, KAS[1] + 2): d.zet(x, y, T.STEEN, -1 if y == 234 else 0 if y < 237 else 3 if y == 237 else 5)
	# het glas: achter de zijramen staan planten, wazig van de damp
	for y in range(TOP + 5, 234):
		for x in range(KAS[0] - 1, KAS[1] + 1):
			var half := _kas_half(y)
			if absf(x + 0.5 - m) > half: continue
			if y < 176:                                             # het schuine dak: lucht en muur schijnen erin
				d.zet(x, y, R.RUIT, 1 + (1 if (x - y) % 23 > 14 else 0) + (1 if y < 164 else 0) - (1 if posmod(x + y * 2, 41) < 5 else 0))
				continue
			var plant := Ruis.vlek(x * 1.6, y * 1.0, 6.0, 21) * 0.7 + clampf((y - 192.0) / 60.0, 0.0, 0.6)
			d.zet(x, y, R.RUIT if plant < 0.62 else T.GROEN, 2 if plant < 0.50 else 3 if plant < 0.62 else 1 if plant < 0.80 else 2)
			if (x + y) % 19 < 3: d.tint(x, y, -1)
	# de lijsten: wit geverfd hout
	var stijl := func(x: float, y0: int, y1: int, dik: int) -> void:
		for y in range(y0, y1):
			var px := roundi(m + (x - m) * _kas_half(y) / 48.0 - dik / 2.0)
			for i in dik: d.zet(px + i, y, R.LIJST, 3 if i == 0 else 0 if i == dik - 1 else 1)
	for x: float in [90.5, 104.5, 171.5, 185.5]: stijl.call(x, TOP + 5, 234, 3)
	for x: float in [121.0, 138.0, 155.0]: stijl.call(x, TOP + 5, 176, 2)
	for q: Array in [[TOP + 3, 3], [174, 4]]:
		for j in q[1]: for x in range(int(m - _kas_half(q[0])) - 1, int(m + _kas_half(q[0])) + 1): d.zet(x, q[0] + j, R.LIJST, -1 if j == 0 else 3 if j == q[1] - 1 else 1)
	for y in [205, 206]: for x in range(KAS[0], KAS[1]): if x < 103 or x > 172: d.zet(x, y, R.LIJST, 0 if y == 205 else 2)
	d.stempel(136, TOP - 3, [".aab.", "aabbc", ".abc.", "..b.."], {"a": [R.LIJST, -1], "b": [R.LIJST, 1], "c": [R.LIJST, 3]})      # een knop op de nok

# ------------------------------------------------------------------ wat erlangs groeit

static func _groen(d: Doek) -> void:
	# een jasmijn over het eind van de muur, en wat groen om het poortje
	var bos := [[186, 156, 17, 10], [194, 166, 10, 13], [174, 153, 9, 6], [195, 182, 6, 9]]
	Groen.bos(d, bos, Groen.BLAD, R.GRAS, {"zaad": 5, "toon": 3, "vol": true})
	Groen.bos(d, bos, [["aa", "ab"], [".a.", "aha", ".b."]], T.STEEN, {"zaad": 15, "stap": 5.6, "kaal": 0.42, "toon": -1, "steil": 1.2, "krimp": 0.12, "hart": [T.STEEN, 2]})      # geen geel hartje: dat lijkt van ver op een lichtje
	var links := [[2, 172, 9, 15], [1, 196, 7, 14], [3, 216, 5, 10]]
	Groen.bos(d, links, Groen.BLAD, R.GRAS, {"zaad": 8, "toon": 4, "vol": true})
	# lavendel en gras aan de voet van de muur
	for i in 46:
		var x := 82 + Ruis.heel(i, 1, 31) % 112
		var h := 3 + Ruis.heel(i, 2, 31) % 5
		for j in h: d.zet(x + (1 if j > 3 and i % 2 else 0), VOET - 1 - j, R.GRAS, 5 if j < 2 else 4 if i % 3 else 3)
