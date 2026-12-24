# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De drie gevels van het plein, met wat eraan open en dicht kan: het huis van Baba (deur en raam), de bakker (zijn luik) en de poort terug naar de kade.
## Alles staat eerst recht voor je: x langs de muur, y omhoog, z naar voren. Het huis van Baba gaat daarna met Vorm.draai() tegen de linkerkant van het beeld
## (x loopt dan van zijn hoek naar links); de bakker en de poort kijken naar linksonder, en daar loopt x naar rechts.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Kade := preload("res://plekken/kade/modellen.gd")

const WIT: Array = Palet.WITHOUT
const HOUT: Array = Palet.HOUT
const BLAUW := [Palet.ZEE[2], Palet.ZEE[3], Palet.ZEE[4], Palet.ZEE[5]]      ## van de deur, de luiken en het bankje
const GROEN := [Palet.LOOF[1], Palet.LOOF[2], Palet.LOOF[4], Palet.LOOF[5]]      ## overal dezelfde vier: een plaat kan maar 256 kleuren hebben
const STEEN := Kade.STEEN
const STENCIL := Kade.STENCIL

## Het huis van Baba, langs de muur gemeten vanaf zijn hoek (rechts in beeld).
const LANG := 72
const HOOG := 40
const DEUR := Vector2i(29, 44)     ## van en tot en met
const DEURHOOG := 25
const RAAM := Rect2i(4, 14, 14, 14)
const PIJP := Vector2i(13, -9)     ## het midden van de schoorsteen
const PIJPHOOG := 10

## De bakker en het poorthuis, gemeten vanaf de hoek van de bakker (links in beeld).
const BAKKER := 42
const BAKKERHOOG := 38
const LUIK := Rect2i(18, 9, 20, 14)
const POORT := Vector2i(48, 65)
const POORTHOOG := 28
const POORTHUIS := Vector2i(42, 74)
const MUURHOOG := 44

# ------------------------------------------------------------------ muren

## Een gat met een ronde bovenkant: van a tot en met b breed, `hoog` tot de top. `groei`: zoveel voxels ruimer.
static func _in_boog(x: int, y: int, a: int, b: int, hoog: int, groei := 0) -> bool:
	a -= groei
	b += groei
	if x < a or x > b or y < 0: return false
	var r := (b - a + 1) / 2.0
	var recht := hoog + groei - r
	return y < recht or Vector2(x + 0.5 - (a + r), y + 0.5 - recht).length() <= r + 0.1

static func in_deur(x: int, y: int, groei := 0) -> bool: return _in_boog(x, y, DEUR.x, DEUR.y, DEURHOOG, groei)
static func in_poort(x: int, y: int, groei := 0) -> bool: return _in_boog(x, y, POORT.x, POORT.y, POORTHOOG, groei)

## Stucwerk: rustig, met hier en daar een vlek waar de kwast een andere kant op ging.
static func _stuc(rij: Array, x: int, y: int, zaad: int) -> Color:
	if Ruis.vlek(x, y * 1.6, 13.0, zaad) < 0.25: return rij[0].lerp(rij[1], 0.75)
	return rij[1] if Ruis.punt(x / 4, y, zaad) < 0.045 else rij[0]

## Een voetje van natuursteen onder aan de muur.
static func _voet(x: int, y: int, hoog: int) -> Color:
	if y == hoog - 1: return Palet.ROTS[0].lerp(Palet.ROTS[1], 0.4)
	return Palet.ROTS[2] if (x + y / 2 * 5) % 9 == 0 or y % 2 == 0 and Ruis.punt(x / 9, y, 4) < 0.1 else Palet.ROTS[1]

## Een plat dak van gebakken tegels, met een wit randje eromheen.
static func _platdak(v: Array, van: int, tot: int, hoog: int, diep: int) -> void:
	for x in range(van, tot):
		for z in range(-diep, 0):
			var voeg := posmod(z + int(posmod(floori(x / 5.0), 2)) * 3, 6) == 0 or posmod(x, 5) == 0
			v.append({"x": x, "y": hoog - 1, "z": z, "k": Palet.BAKSTEEN[1].lerp(Palet.BAKSTEEN[0], 0.35) if voeg else Palet.BAKSTEEN[0].lerp(Palet.DAKPAN[0], 0.14 * (Ruis.heel(floori(x / 5.0), floori(z / 6.0), 5) % 3))})
	Vorm.bx(v, van, hoog, -1, tot - van, 3, 2, WIT[1])
	Vorm.bx(v, van, hoog, -diep, tot - van, 3, 2, WIT[1])
	Vorm.bx(v, van, hoog, -diep, 2, 3, diep, WIT[1])

## Een lijst van een voxel dik om een gat.
static func _rand_om(v: Array, r: Rect2i, k: Color) -> void:
	for x in range(r.position.x - 1, r.end.x + 1):
		for y in range(r.position.y - 1, r.end.y + 1): if not r.has_point(Vector2i(x, y)): v.append({"x": x, "y": y, "z": 1, "k": k})

## Bakt iets dat in een gat zit, en haalt weg wat achter de muur valt: die doet mee als stencil.
static func _in_het_gat(v: Array, stencil: Array, gedraaid: bool) -> Art.Plaat:
	for q in stencil: q["k"] = STENCIL
	var pl := Art.bak(Vorm.draai(v + stencil) if gedraaid else v + stencil, false)
	for y in pl.img.get_height(): for x in pl.img.get_width(): if _is_stencil(pl.img.get_pixel(x, y)): pl.img.set_pixel(x, y, Color(0, 0, 0, 0))
	return Kade._bijgesneden(pl)

static func _is_stencil(c: Color) -> bool: return c.a > 0.0 and c.g < 0.36 and c.r > 0.5 and c.b > 0.5

# ------------------------------------------------------------------ het huis van Baba, de bordenschilder

static func huis_baba(_p := {}) -> Array:
	var v: Array = []
	for x in LANG:
		for y in HOOG:
			if in_deur(x, y) or RAAM.has_point(Vector2i(x, y)): continue
			v.append({"x": x, "y": y, "z": 0, "k": _voet(x, y, 5) if y < 5 else _stuc([Palet.PLEISTER[0], Palet.PLEISTER[1]], x, y, 3)})
			if in_deur(x, y, 2) and not in_deur(x, y): v.append({"x": x, "y": y, "z": 1, "k": Palet.ROTS[0] if y / 4 % 2 or y > 18 else Palet.ROTS[1]})
	_binnen(v)
	# de dikte van de muur, aan de kant die je ziet
	for z in range(-3, 0):
		for y in DEURHOOG + 2: for x in range(DEUR.x - 1, DEUR.y + 2): if in_deur(x, y, 1) and not in_deur(x, y): v.append({"x": x, "y": y, "z": z, "k": Palet.PLEISTER[2]})
		Vorm.bx(v, RAAM.position.x - 1, RAAM.position.y, z, 1, RAAM.size.y, 1, Palet.PLEISTER[2])
		Vorm.bx(v, RAAM.position.x, RAAM.position.y - 1, z, RAAM.size.x, 1, 1, WIT[0])
	# de stoep, met spatten verf: hier woont een schilder
	Vorm.bx(v, DEUR.x - 3, 0, 1, DEUR.y - DEUR.x + 7, 2, 4, Palet.ROTS[0])
	for q: Array in [[28, 3, Palet.ROOD[2]], [31, 4, Palet.BLAUW[3]], [43, 3, Palet.GEEL[2]], [46, 4, Palet.MINT[3]]]:
		for i in 2: v.append({"x": q[0] + i, "y": 1, "z": q[1], "k": q[2]})
		v.append({"x": q[0], "y": 1, "z": q[1] - 1, "k": q[2]})
	# het raam: een witte lijst, luiken en een bak bloemen
	_rand_om(v, RAAM, WIT[0])
	for x0: int in [RAAM.position.x - 5, RAAM.end.x + 1]:
		for y in RAAM.size.y: for x in 4: v.append({"x": x0 + x, "y": RAAM.position.y + y, "z": 1, "k": BLAUW[2] if y % 3 == 0 or x in [0, 3] else BLAUW[1]})
	Vorm.bx(v, RAAM.position.x - 1, 9, 1, RAAM.size.x + 2, 4, 3, Palet.DAKPAN[2])
	Vorm.bx(v, RAAM.position.x - 1, 12, 3, RAAM.size.x + 2, 1, 1, Palet.DAKPAN[1])
	for i in 5:
		var n := v.size()
		Vorm.loof(v, RAAM.position.x + 0.5 + i * 3.4, 14.0 + (i % 2) * 0.7, 2.4, 2.3, 2.0, 1.7, GROEN, {"zaad": 20 + i, "ruw": 0.7})
		for q in v.slice(n): if Ruis.punt(int(q["x"]) * 3 + int(q["z"]), int(q["y"]), 7) < 0.5: q["k"] = Palet.ROZE[1 + Ruis.heel(int(q["x"]), int(q["y"]), 3) % 2]
	_platdak(v, 0, LANG, HOOG, 26)
	# de schoorsteen: daar ligt het nest op
	for x in 9: for z in 9: for y in PIJPHOOG - 2:
		if x in [0, 8] or z in [0, 8]: v.append({"x": PIJP.x - 4 + x, "y": HOOG + y, "z": PIJP.y - 4 + z, "k": Palet.PLEISTER[2] if y == 0 else Palet.BAKSTEEN[1] if y in [2, 5] and (x + z + y) % 6 < 2 and x + z > 5 and x + z < 13 else Palet.PLEISTER[1]})
	Vorm.bx(v, PIJP.x - 5, HOOG + PIJPHOOG - 2, PIJP.y - 5, 11, 2, 11, Palet.DAKPAN[1])
	return Vorm.draai(v)

## Wat je door een open deur of raam ziet: de werkplaats, in het donker. Planken met potten verf, en eronder borden die nog af moeten.
static func _binnen(v: Array) -> void:
	const DIEP := 12
	var donker: Color = Palet.GROT[5].lerp(HOUT[6], 0.35)
	for z in range(-DIEP, 0): Vorm.bx(v, 0, 0, z, 1, RAAM.end.y + 1, 1, donker if posmod(z, 5) else HOUT[6])      # de zijmuur
	for x in range(1, DEUR.y + 2):
		for z in range(-DIEP, 0): v.append({"x": x, "y": -1, "z": z, "k": HOUT[5] if x % 4 else HOUT[6]})
		var nr := floori(x / 5.0)
		var a := posmod(x, 5)
		for y in RAAM.end.y + 1:
			var k := donker
			if y in [9, 10, 18, 19]: k = HOUT[5] if y in [10, 19] else HOUT[6]
			elif y in range(11, 16) or y in range(20, 25):
				var laag := int(y > 16)
				if a < 3 and y - (20 if laag else 11) < 3 + Ruis.heel(nr, laag, 2) % 2: k = [Palet.ROOD[3], Palet.GEEL[5], Palet.BLAUW[5], Palet.MINT[5], HOUT[4]][Ruis.heel(nr, laag, 6) % 5].lerp(Palet.GROT[5], 0.35)
			elif y in range(1, 8) and posmod(x, 9) < 7: k = HOUT[5] if posmod(x, 9) in [0, 6] or y in [1, 7] else HOUT[6]
			v.append({"x": x, "y": y, "z": -DIEP, "k": k})

## De deur van Baba. stand: "dicht", "kier", "open". Hij gaat naar buiten open. De scharnieren zitten rechts: zo staat hij open naast de opening en niet ervoor.
static func deur(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v: Array = []
	for u in DEUR.y - DEUR.x + 1:
		for y in DEURHOOG + 1:
			var x := DEUR.x + u
			if not in_deur(x, y): continue
			var k := _deurkleur(u, y)
			match stand:
				"dicht": v.append({"x": x, "y": y, "z": -1, "k": k})
				"kier": for z in range(floori(u * 0.42), floori(u * 0.42 + 0.42) + 1): v.append({"x": DEUR.x + roundi(u * 0.9), "y": y, "z": z, "k": k if u < 15 else BLAUW[3]})
				"open": for i in 2: v.append({"x": DEUR.x - 1 - i, "y": y, "z": 1 + u, "k": k if u < 15 and i == 0 else BLAUW[2]})
	if stand == "dicht": Vorm.bx(v, DEUR.y - 3, 10, 0, 1, 2, 1, Palet.GEEL[3])
	var muur: Array = []
	if stand != "open":
		for x in range(DEUR.x - 4, DEUR.y + 5): for y in DEURHOOG + 4: if not in_deur(x, y): muur.append({"x": x, "y": y, "z": 0})
		if stand == "kier": muur = muur.filter(func(q: Dictionary) -> bool: return q["x"] > DEUR.y or q["y"] > DEURHOOG)
	return _in_het_gat(v, muur, true)

## Blauw geverfde planken in panelen, en bovenin een raampje met een zon van latjes. u = van het scharnier af, 0 tot 15.
static func _deurkleur(u: int, y: int) -> Color:
	const TOP := DEURHOOG - 8                                          # hier begint de boog
	var a := u - 7.5
	if y >= TOP:                                                       # drie latjes, als stralen
		var dy := y - TOP
		if dy == 0 or Vector2(a, dy + 0.5).length() > 6.8 or u == 7 or u - 7 == dy or 7 - u in [dy, dy + 1]: return BLAUW[2]      # links staat het latje op het scherm steiler: dan is het twee dik
		return Palet.BLAUW[0 if u > 7 else 1]
	if y == 9 or u in [0, 15]: return BLAUW[2]
	if u in [7, 8]: return BLAUW[2] if u == 7 else BLAUW[1]
	if y in [1, 8, 10, TOP - 1] or u in [2, 6, 9, 13]: return BLAUW[1]
	return BLAUW[0] if y > 1 else BLAUW[2]

## Het raam van Baba. stand: "dicht", "open" (de twee ruiten hangen naar buiten, over de luiken), "staart0" en "staart1" (achter het glas zwiept een staart).
static func raam(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v: Array = []
	var r := RAAM
	if stand == "open":
		for x0: int in [r.position.x - 5, r.end.x + 1]:
			for x in 4: for y in r.size.y: v.append({"x": x0 + x, "y": r.position.y + y, "z": 2, "k": WIT[0] if x in [0, 3] or y in [0, 7, r.size.y - 1] else Palet.BLAUW[1 if (x + y) % 5 else 0]})
		return Art.bak(Vorm.draai(v), false)
	for x in r.size.x:
		for y in r.size.y:
			var k: Color = Palet.BLAUW[1]
			if x in [0, 6, 7, 13] or y in [0, 7, 13]: k = WIT[0] if x != 7 else WIT[1]
			else:
				var s := _staart(x, y, stand == "staart1") if stand != "dicht" else Color(0, 0, 0, 0)
				if (x - y + 40) % 9 in [0, 1]: k = Palet.BLAUW[0]                        # de lucht spiegelt in het glas
				elif y < 4: k = Palet.BLAUW[2]
				if s.a > 0.0: k = s
			v.append({"x": r.position.x + x, "y": r.position.y + y, "z": -1, "k": k})
	var muur: Array = []
	for x in range(r.position.x - 4, r.end.x + 4): for y in range(r.position.y - 4, r.end.y + 4): if not r.has_point(Vector2i(x, y)): muur.append({"x": x, "y": y, "z": 0})
	return _in_het_gat(v, muur, true)

## Het puntje van een rosse staart achter de ruit: er wil iemand naar buiten. Doorzichtig = hier niet.
static func _staart(x: int, y: int, om: bool) -> Color:
	var t := y / 10.0
	var m := 7.0 + (sin(t * 2.6) * 4.0 if not om else -sin(t * 2.6) * 3.4)
	if y > 11 or absf(x - m) > (1.7 if y < 9 else 1.2): return Color(0, 0, 0, 0)
	return Color("#F6E6D2") if y > 8 else Color("#E8A273") if y % 4 != 1 else Color("#D98A5C")

# ------------------------------------------------------------------ de bakker

static func bakker(_p := {}) -> Array:
	var v: Array = []
	var muur := [Palet.ROZE[0].lerp(Palet.PLEISTER[1], 0.5), Palet.ROZE[1].lerp(Palet.PLEISTER[1], 0.5)]
	for x in BAKKER:
		for y in BAKKERHOOG:
			if LUIK.has_point(Vector2i(x, y)): continue
			v.append({"x": x, "y": y, "z": 0, "k": _voet(x, y, 4) if y < 4 else _stuc(muur, x, y, 8)})
	# zijn deur: bruine planken met een boogje
	for x in range(1, 15):
		for y in 23:
			if not _in_boog(x, y, 2, 13, 21, 1): continue
			v.append({"x": x, "y": y, "z": 1, "k": HOUT[3] if not _in_boog(x, y, 2, 13, 21) or x in [5, 9] else HOUT[2]})
	Vorm.bx(v, 11, 9, 2, 1, 2, 1, Palet.GEEL[4])
	Vorm.bx(v, 1, 0, 1, 14, 1, 3, Palet.ROTS[1])
	# binnen: planken met broden, voor als het luik open is
	for x in range(LUIK.position.x - 10, LUIK.end.x + 1):
		for y in range(-2, LUIK.end.y + 1):
			var k: Color = Palet.AARDE[5]
			if y in [5, 6, 14, 15]: k = HOUT[4] if y in [6, 15] else HOUT[5]
			elif (y in range(7, 10) or y in range(16, 19)) and posmod(x + y / 10 * 3, 7) < 5 and not (y in [9, 18] and posmod(x + y / 10 * 3, 7) in [0, 4]): k = Palet.AARDE[1] if not y in [7, 16] else Palet.AARDE[2]
			v.append({"x": x, "y": y, "z": -9, "k": k})
	for z in range(-3, 0): Vorm.bx(v, LUIK.position.x - 1, LUIK.position.y, z, 1, LUIK.size.y, 1, muur[1])
	_rand_om(v, LUIK, Palet.MINT[4])
	Vorm.bx(v, LUIK.position.x - 1, LUIK.position.y - 2, 1, LUIK.size.x + 2, 1, 3, WIT[0])
	v.append_array(_luifel())
	_platdak(v, 0, BAKKER, BAKKERHOOG, 26)
	# een pijpje van de oven, en twee potten kruiden op het dak
	Vorm.bx(v, 30, BAKKERHOOG, -18, 5, 9, 5, Palet.BAKSTEEN[2])
	Vorm.spikkel(v, v.size() - 225, [Palet.BAKSTEEN[1], Palet.BAKSTEEN[3]], 0.35, 6)
	Vorm.bx(v, 29, BAKKERHOOG + 9, -19, 7, 1, 7, Palet.BAKSTEEN[1])
	for q: Array in [[6, -20, 1.0], [12, -21, 0.8]]:
		Vorm.cil(v, q[0], BAKKERHOOG, q[1], 2.0, 3, Palet.DAKPAN[2], 2.5)
		Vorm.loof(v, q[0], BAKKERHOOG + 5.5 * q[2], q[1], 3.0 * q[2], 3.0 * q[2], 3.0 * q[2], GROEN, {"zaad": 5 + int(q[0]), "ruw": 0.7})
	return v

## Geel met witte banen, en een rand met schulpjes.
static func _luifel() -> Array:
	var v: Array = []
	for x in 24:
		var k: Color = Palet.GEEL[1] if x / 3 % 2 else WIT[0]
		for z in range(1, 6): v.append({"x": LUIK.position.x - 2 + x, "y": 29 - z, "z": z, "k": k})
		if x % 3 != 2: v.append({"x": LUIK.position.x - 2 + x, "y": 23, "z": 5, "k": k})
	return v

## Het luik van de bakker. stand: "0" dicht; "adem" (de latten wippen op: er snurkt iemand); "open" (opgerold, onder de luifel).
static func bakkerluik(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "0")
	var v: Array = []
	var r := LUIK
	for x in r.size.x:
		for y in r.size.y:
			var lat := y % 3
			var waar := {"x": r.position.x + x, "y": r.position.y + y, "z": 0}
			if stand == "0": waar["k"] = Palet.MINT[3] if lat == 0 else Palet.MINT[2]
			elif stand == "adem":
				waar["k"] = [Palet.MINT[5], Palet.MINT[1], Palet.MINT[3]][lat]
				waar["z"] = int(lat == 1)
			elif y >= r.size.y - 2: waar["k"] = Palet.MINT[3] if y % 2 else Palet.MINT[2]
			else: continue
			v.append(waar)
	var muur: Array = _luifel()
	for x in range(r.position.x - 4, r.end.x + 4): for y in range(r.position.y - 4, r.end.y + 6): if not r.has_point(Vector2i(x, y)): muur.append({"x": x, "y": y, "z": 0})
	for x in range(r.position.x - 1, r.end.x + 1): for y in [r.position.y - 1, r.end.y]: muur.append({"x": x, "y": y, "z": 1})
	return _in_het_gat(v, muur, false)

# ------------------------------------------------------------------ de poort terug naar de kade

## Dezelfde muur als op de kade, van binnen gezien: lichte steen en een witte boog. Hier alleen de muur zelf: daar maakt plek.gd de schaduw mee, met het licht dat
## door de poort valt.
static func poortmuur() -> Array:
	var v: Array = []
	for x in range(POORTHUIS.x, POORTHUIS.y):
		for y in MUURHOOG: if not in_poort(x, y): v.append({"x": x, "y": y, "z": 0, "k": Kade._steen(x, y, 5) if y > 3 else STEEN[4 if posmod(x, 9) == 0 else 3]})
	return v

## De poort: pannen erop, de blauwe deur wijd open, en erdoorheen zie je de kade en de zee.
static func poorthuis(_p := {}) -> Art.Plaat:
	var v := poortmuur()
	for z in range(-5, 0):
		for x in range(POORT.x - 1, POORT.y + 2):
			for y in POORTHOOG + 2: if in_poort(x, y, 1) and not in_poort(x, y): v.append({"x": x, "y": y, "z": z, "k": STEEN[1]})
			v.append({"x": x, "y": -1, "z": z, "k": STEEN[1]})
	for x in range(POORT.x - 12, POORT.y + 2): for y in range(-6, POORTHOOG + 2): v.append({"x": x, "y": y, "z": -6, "k": STENCIL})
	for x in range(POORT.x - 3, POORT.y + 4):
		for y in POORTHOOG + 4: if in_poort(x, y, 3) and not in_poort(x, y): v.append({"x": x, "y": y, "z": 1, "k": WIT[0]})
	# de linker deurhelft staat naar ons toe open
	for u in 9:
		for y in POORTHOOG: if in_poort(POORT.x + u, y): v.append({"x": POORT.x - 1, "y": y, "z": 2 + u, "k": Kade.IJZER[1] if y in [4, 5, 18, 19] else Kade.DEUR[[1, 0, 3][u % 3]]})
	Kade._pannen(v, POORTHUIS.x, POORTHUIS.y, MUURHOOG)
	var pl := Art.bak(v)
	for y in pl.img.get_height(): for x in pl.img.get_width(): if _is_stencil(pl.img.get_pixel(x, y)): pl.img.set_pixel(x, y, _uitzicht(x + pl.dx - POORT.x * 2, y + pl.dy - POORT.x))
	# een tegel met een bootje erop: hier ga je naar het water
	for i in 16: for j in 16: pl.img.set_pixel(105 + i - pl.dx, 53 - 2 * 34 + floori(i / 2.0) - j - pl.dy, _tegel(i, j))
	return pl

## Blauw op wit, in de schaduw van de muur. i loopt naar rechts, j omhoog.
static func _tegel(i: int, j: int) -> Color:
	const BOOTJE := ["......B.....", "......BB....", "....B.BBB...", "...BB.BBB...", "...BB.BBBB..", "..BBB.BBBB..", "..BBB.BBBBB.", "......B.....", ".BBBBBBBBBB.", "..BBBBBBBB..", "............", ".gg.gg.gg.gg"]
	if i in [0, 15] or j in [0, 15]: return Palet.BLAUW[4]
	if i in [1, 14] or j in [1, 14]: return Palet.BLAUW[2]
	return {"B": Color("#4A6FA8"), "g": Color("#8FAFD6"), ".": Color("#E3DFEC")}[BOOTJE[13 - j][i - 2]]

## Wat je door de poort ziet; x en y vanaf de voet van de linkerkant van de opening. De rand van de kade loopt schuin van je weg, met links de zee.
static func _uitzicht(x: int, y: int) -> Color:
	var kant := y + 0.5 * x - 5.0                                     # 0 = de rand van de kade
	if kant > 0.0:
		if kant < 2.0: return Color("#FFF9EC")
		if kant < 7.0: return Color("#C9B39A") if posmod(x, 17) == 9 else Color("#F6E6CC")
		return Color("#E6D3B4") if absf(fposmod(kant - 7.0, 9.0)) < 0.9 or posmod(roundi(y - 0.5 * x), 9) == 0 else Color("#FBF0DC") if Ruis.punt(floori((y - 0.5 * x) / 9.0), floori(kant / 9.0), 3) < 0.6 else Color("#F6E8D0")
	if kant > -4.0: return Color("#8C93B4") if kant > -3.0 else Color("#4F8FB4")
	# een bootje, ver weg
	var b := Vector2i(x - 13, y + 33)
	if b.y in [0, 1] and b.x >= -4 + b.y and b.x <= 5 - b.y: return Color("#D2706A") if b.y == 0 else Color("#A84D54")
	if b.y < 0 and b.y > -11 and b.x >= 0 and b.x <= (b.y + 11) / 2 + 1: return Color("#FFFEF6") if b.x > 0 else Color("#7A5B45")
	if b.y in [2, 3] and b.x > -5 and b.x < 6 and (b.x + b.y) % 3: return Color("#7DB9CC")
	if posmod(x + Ruis.heel(floori(y / 5.0), 3, 5) % 13, 13) < 5 and posmod(y, 5) == 2 and Ruis.punt(floori((x + 40) / 13.0), floori(y / 5.0), 6) > 0.35: return Color("#D6F2EC")
	return Palet.ZEE[1].lerp(Palet.ZEE[3], snappedf(clampf((y + 58.0) / 60.0, 0.0, 1.0) + (Ruis.vlek(x, y * 3.0, 16.0, 4) - 0.5) * 0.5, 0.2))
