# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Modellen van de kade. De muur en alles wat eraan hangt staat eerst recht voor je (x langs de muur, y omhoog, z naar voren)
## en wordt met Vorm.draai() tegen de linkerkant van het beeld gezet: x wordt z, en de voorkant kijkt naar rechtsonder.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Toren := preload("toren.gd")
const Plat := preload("plat.gd")
const Meeuw := preload("meeuw.gd")
const Beestjes := preload("res://kern/klein/beestjes.gd")
const Nacht5 := preload("nacht5.gd")
const Stadgoud := preload("stadgoud.gd")
const Nacht6 := preload("nacht6.gd")
const Nacht7 := preload("nacht7.gd")

const HOUT: Array = Palet.HOUT
const WIT: Array = Palet.WITHOUT
const DEUR := [Color("#5C8ACB"), Color("#4672B4"), Color("#3A62A2"), Color("#31548F")]      ## stevig hout, blauw geverfd, zoals de sloep
const STEEN := [Color("#FFF7E8"), Color("#FBEEDA"), Color("#F3E1C6"), Color("#E6D0B1"), Color("#D2B897")]      ## lichte kalksteen, warm

## Maten van het poorthuis, in voxels langs de muur (van rechts naar links) en omhoog.
const HUIS := 33                  ## zo breed
const HOOG := 47                  ## zo hoog is de muur
const GAT := Vector2i(7, 26)      ## de poort: van en tot
const GATHOOG := 28

static func tabel() -> Dictionary:
	return {"poorthuis": poorthuis, "stadsmuur": stadsmuur, "poort": poort, "bord": bord, "toren": Toren.toren, "torenrots": Toren.rots,
		"sloep": Plat.sloep, "paal": Plat.paal, "torenlamp": Toren.lamp, "zwerm": Toren.zwerm, "schildpad": Toren.schildpad,
		"meeuw": meeuw, "krab": krab, "kist": kist, "dichte_kist": dichte_kist, "kruk": kruk, "pet": Plat.pet, "bloempol_roze": bloempol_roze, "tak": Plat.tak,
		"niets": niets, "krukbord": krukbord, "heuveldeur": Plat.heuveldeur, "bankje": bankje, "schildpad_lager": Toren.schildpad_lager,
		"tafel5": Nacht5.tafel5, "vlag5": Nacht5.vlag5, "lijn5": Nacht5.lijn5, "lampion5": Nacht5.lampion5, "schijnsel5": Nacht5.schijnsel5, "blad5": Nacht5.blad5, "karretje5": Nacht5.karretje5, "pakje5": Nacht5.pakje5,
		"pakjebord5": Nacht5.pakjebord5, "verfpot5": Nacht5.verfpot5, "wielamp5": Nacht5.wielamp5, "toren5": Nacht5.toren5, "zeemuur5": Nacht5.zeemuur5, "stadgoud": Stadgoud.plaat, "letterlicht": Nacht5.letterlicht,
		"masten6": Nacht6.masten6, "plank6": Nacht6.plank6, "plankglans6": Nacht6.plankglans6, "lijst6": Nacht6.lijst6, "schelpenmand": Nacht6.mand6, "letterlicht6": Nacht6.letterlicht6,
		"slingers7": Nacht7.slingers7, "lampion7": Nacht7.lampion7, "vlootje7": Nacht7.vlootje7, "vloot7": Nacht7.vlootglans7, "muurlicht7": Nacht7.muurlicht7, "toren7": Nacht7.toren7, "trommel7": Nacht7.trommel7, "slingerkist7": Nacht7.slingerkist7,
		"dansmuur7": Nacht7.dansmuur7, "danslicht7": Nacht7.danslicht7, "dansvloer7": Nacht7.dansvloer7, "dansslinger7": Nacht7.dansslinger7,
		"dana5": Nacht5.dana5, "zakken5": Nacht5.zakken5}

# ------------------------------------------------------------------ de muur en de poort

## Zit (x, y) in de opening van de poort? Een ronde boog. `groei`: zoveel voxels ruimer.
static func in_poort(x: int, y: int, groei := 0) -> bool:
	var a := GAT.x - groei
	var b := GAT.y + groei
	if x < a or x > b or y < 0: return false
	var r := (b - a + 1) / 2.0
	var recht := GATHOOG + groei - r
	return y < recht or Vector2(x + 0.5 - (a + r), y + 0.5 - recht).length() <= r + 0.1

## Blokken van lichte steen: grote stukken, zachte voegen.
static func _steen(x: int, y: int, zaad: int) -> Color:
	var rij := floori(y / 6.0)
	var s := x + (5 if rij & 1 else 0) + zaad * 3
	if posmod(y, 6) == 0 or posmod(s, 11) == 0: return STEEN[2]
	var t := Ruis.punt(floori(s / 11.0), rij, zaad)
	if t < 0.16: return STEEN[2].lerp(STEEN[1], 0.5)
	return STEEN[0] if t > 0.8 else STEEN[1]

static func poorthuis(_p := {}) -> Array:
	var v: Array = []
	for x in HUIS:
		for y in HOOG:
			if in_poort(x, y): v.append({"x": x, "y": y, "z": -6, "k": Palet.GROT[5]})       # achter de deur is het donker
			else: v.append({"x": x, "y": y, "z": 0, "k": _steen(x, y, 2) if y > 3 else STEEN[4 if posmod(x, 9) == 0 else 3]})
	# de dikte van de muur: rechts zie je de binnenkant
	for z in range(-5, 0):
		for x in range(GAT.x - 1, GAT.y + 2):
			for y in GATHOOG + 2: if in_poort(x, y, 1) and not in_poort(x, y): v.append({"x": x, "y": y, "z": z, "k": STEEN[3]})
			v.append({"x": x, "y": -1, "z": z, "k": STEEN[2]})
	# een lijst van witte steen, een voxel naar voren
	for x in range(GAT.x - 3, GAT.y + 4):
		for y in GATHOOG + 4: if in_poort(x, y, 3) and not in_poort(x, y): v.append({"x": x, "y": y, "z": 1, "k": WIT[0]})
	_pannen(v, 0, HUIS, HOOG)
	return Vorm.draai(v)

## Een rand van terracotta pannen boven op de muur: ronde rijen die naar voren aflopen.
static func _pannen(v: Array, van: int, tot: int, y0: int) -> void:
	for x in range(van, tot):
		var bol := posmod(x, 4)
		for z in range(-5, 3):
			var y := y0 + (2 - z) / 2
			var k: Color = Palet.DAKPAN[[3, 2, 1, 2][bol]]
			if posmod(z, 4) == 0: k = k.lerp(Palet.DAKPAN[3], 0.5)
			Vorm.bx(v, x, y, z, 1, 1, 1, Palet.DAKPAN[3])
			if bol != 0: Vorm.bx(v, x, y + 1, z, 1, 1, 1, k)
	Vorm.bx(v, van, y0 - 1, 1, tot - van, 1, 1, STEEN[0])

## Het lage stuk stadsmuur links van de poort: daar kijk je overheen naar de toren.
static func stadsmuur(_p := {}) -> Array:
	var v: Array = []
	for x in 30:
		for y in 32: v.append({"x": x, "y": y, "z": 0, "k": _steen(x, y, 7) if y > 3 else STEEN[4 if posmod(x, 9) == 0 else 3]})
	Vorm.bx(v, 0, 32, -4, 30, 2, 6, STEEN[0])
	return Vorm.draai(v)

## Wat er in de opening van de poort te zien is. stand: "dicht", "rammel" (er wordt aan getrokken), "kier" (een streep licht), "open" (licht,
## en een streepje plein). De muur eromheen doet mee als stencil: wat daarachter valt is doorzichtig, dus het past precies.
static func poort(p := {}) -> Art.Plaat:
	var v: Array = []
	var stand: String = p.get("stand", "dicht")
	var midden := (GAT.x + GAT.y + 1) / 2
	var open: int = {"dicht": 0, "rammel": 0, "kier": 1, "open": 2}[stand]
	if open == 2: _plein(v)
	for x in range(GAT.x, GAT.y + 1):
		var h := x - GAT.x if x < midden else GAT.y - x              # zo ver van het scharnier: 0 tot 9
		for y in GATHOOG + 1:
			if not in_poort(x, y): continue
			var k: Color = DEUR[[1, 0, 3][h % 3]] if h < 9 else DEUR[2]
			if y in [4, 5, 19, 20]: k = IJZER[0] if h % 3 == 1 and y in [5, 20] else IJZER[1]
			if open == 1 and h > 8: v.append({"x": x, "y": y, "z": -4, "k": Palet.LICHT})      # door de kier valt licht
			elif open < 2: v.append({"x": x, "y": y, "z": -3 if stand != "dicht" and h > 7 else -2, "k": k})
			elif x < midden: v.append({"x": GAT.x, "y": y, "z": -1 - h * 2 / 3, "k": k})
	for x in range(-14, HUIS + 14):
		for y in range(-14 if open == 2 else -3, HOOG): if not in_poort(x, y): v.append({"x": x, "y": y, "z": 0, "k": STENCIL})
	var pl := Art.bak(Vorm.draai(v), false)
	for y in pl.img.get_height():
		for x in pl.img.get_width():
			var c := pl.img.get_pixel(x, y)
			if c.a > 0.0 and c.g < 0.36 and c.r > 0.6 and c.b > 0.6: pl.img.set_pixel(x, y, Color(0, 0, 0, 0))
	if open == 2: _licht_op_de_grond(pl)
	if open == 0: for x: int in [midden - 4, midden + 3]: _ring(pl, Vector2i(-4 - x * 2 - 1, x - 30 - (2 if stand == "rammel" else 0)))
	return _bijgesneden(pl)

## Een gouden ring om aan te trekken; `op` = de pixel van het ophangpunt.
static func _ring(pl: Art.Plaat, op: Vector2i) -> void:
	var beeld := [".dd..", ".dGd.", ".gGg.", "g..Gg", "g...g", "gg.gg", ".ggg."]
	for y in beeld.size():
		for x in 5:
			var c: String = beeld[y][x]
			if c != ".": pl.img.set_pixel(op.x - 2 + x - pl.dx, op.y + y - pl.dy, {"d": IJZER[2], "g": Palet.GEEL[3], "G": Color("#FFE38A")}[c])

## Staat de poort open, dan valt het licht van het plein naar buiten.
static func _licht_op_de_grond(pl: Art.Plaat) -> void:
	for y in pl.img.get_height():
		for x in pl.img.get_width():
			var q := Vector2(x + pl.dx + 0.5, y + pl.dy + 0.5)
			var uit := (q.y + q.x / 2.0) / 2.0 - 1.0                      # voxels van de muur af
			var langs := (q.y - q.x / 2.0) / 2.0
			if uit < 0.0 or pl.img.get_pixel(x, y).a > 0.0 or langs < GAT.x - uit * 0.12 or langs > GAT.y + 1 + uit * 0.12: continue
			var a := snappedf(0.62 * (1.0 - uit / 15.0) + (0.03 if (x + y) & 1 else -0.03), 0.1)
			if a > 0.0: pl.img.set_pixel(x, y, Color(Palet.LICHT, a))

const STENCIL := Color(1, 0, 1)
const IJZER := [Color("#8D879C"), Color("#5D576E"), Color("#4A4459")]

static func _bijgesneden(pl: Art.Plaat) -> Art.Plaat:
	var r := pl.img.get_used_rect()
	return Art.Plaat.new(pl.img.get_region(r), pl.dx + r.position.x, pl.dy + r.position.y)

## Het plein achter de poort, in de zon: lichte stenen, een gele gevel met een blauwe deur en een raam.
static func _plein(v: Array) -> void:
	for x in range(-14, GAT.y + 2):
		for z in range(-12, 1): v.append({"x": x, "y": -1, "z": z, "k": Palet.LICHT.lerp(STEEN[0], 0.55 if posmod(x + z, 6) else 0.2)})
		for y in 30:
			var k: Color = Palet.PLEISTER[1].lerp(Palet.LICHT, 0.5)
			if y < 2: k = STEEN[2]
			elif x > 6 and x < 13 and y < 14: k = Palet.BLAUW[3] if x > 7 and x < 12 and y < 13 else WIT[0]
			elif x > -5 and x < 1 and y > 6 and y < 13: k = Palet.BLAUW[2] if x > -4 and x < 0 and y > 7 and y < 12 else WIT[0]
			v.append({"x": x, "y": y, "z": -12, "k": k})

## Een donker houten bord dat plat op de muur ligt; het spel tekent de letters erop. breed, hoog; licht: zoals het er elke avond uitzag.
static func bord(p := {}):
	return _bord_licht(p) if p.get("licht", false) else _bord(p)

static func _bord(p: Dictionary) -> Array:
	var v: Array = []
	var b: int = p.get("breed", 24)
	var h: int = p.get("hoog", 10)
	for x in b:
		for y in h:
			v.append({"x": x, "y": y, "z": 0, "k": HOUT[6]})
			if x in [0, b - 1] or y in [0, h - 1]: v.append({"x": x, "y": y, "z": 1, "k": HOUT[4]})
	return Vorm.draai(v)

## Voor de film: de lijst gloeit en er ligt licht op de muur. Het hout blijft donker, dan zie je de gouden letters goed die het spel erop tekent.
static func _bord_licht(p: Dictionary) -> Art.Plaat:
	var v := _bord(p)
	for q in v: if q["x"] == 1: q["k"] = Palet.LICHT_D
	var pl := Art.bak(v)
	for y in pl.img.get_height():                                      # precies de kleuren die in de nacht helder blijven
		for x in pl.img.get_width():
			var c := pl.img.get_pixel(x, y)
			if c.r > 0.9 and c.g > 0.76: pl.img.set_pixel(x, y, Palet.LICHT if c.b > 0.55 else Palet.LICHT_D)
	const R := 12
	var img := Image.create_empty(pl.img.get_width() + R * 2, pl.img.get_height() + R * 2, false, Image.FORMAT_RGBA8)
	var b: float = p.get("breed", 24) * 2.0
	var h: float = p.get("hoog", 10) * 2.0
	for y in img.get_height():
		for x in img.get_width():
			var q := Vector2(x + pl.dx - R + 0.5, y + pl.dy - R + 0.5)            # vanaf het voetpunt; terug naar een recht bord
			var d := Vector2(maxf(0.0, maxf(q.x, -b - q.x)), 0.0)
			var hoog := -(q.y + q.x * 0.5)
			d.y = maxf(0.0, maxf(-hoog, hoog - h))
			var a := snappedf(0.55 * (1.0 - d.length() / R) + (0.03 if (x + y) & 1 else -0.03), 0.11)
			if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, a))
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(R, R))
	return Art.Plaat.new(img, pl.dx - R, pl.dy - R)

## Iets dat er nog niet is.
static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## Het bord van Nabil: op twee paaltjes op de lage muur, boven zijn kruk, met de zee erachter. Voetpunt: de bovenkant van de muur, rechts.
static func krukbord(p := {}) -> Art.Plaat:
	const OP := 2
	var pl := _bord_licht({"breed": 24, "hoog": 12}) if p.get("licht", false) else Art.bak(_bord({"breed": 24, "hoog": 12}))
	var v: Array = []
	for x: int in [3, 19]: Vorm.bx(v, x, 0, 0, 2, OP + 1, 1, HOUT[5])
	var poot := Art.bak(Vorm.draai(v))
	var r := Rect2i(pl.dx, pl.dy - OP * 2, pl.img.get_width(), pl.img.get_height()).merge(Rect2i(poot.dx, poot.dy, poot.img.get_width(), poot.img.get_height()))
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	img.blend_rect(poot.img, Rect2i(Vector2i.ZERO, poot.img.get_size()), Vector2i(poot.dx, poot.dy) - r.position)
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx, pl.dy - OP * 2) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

# ------------------------------------------------------------------ de beesten

static var _meeuw = null
static var _krab = null

static func meeuw(p := {}) -> Art.Plaat:
	if _meeuw == null: _meeuw = Meeuw.new()
	return _meeuw.plaat(p.get("doet", "rust"), p.get("kijkt", 3))

## De krab, iets kleiner dan die van het strand. doet "in": hij zit in de kist, en je ziet alleen wat boven de rand uitkomt;
## "laag": nog wat dieper.
static func krab(p := {}) -> Art.Plaat:
	if _krab == null:
		_krab = Beestjes.new()
		_krab.naam = "krab"
		_krab.groot = 0.72
	var doet: String = p.get("doet", "rust")
	var pl: Art.Plaat = _krab.plaat("rust" if doet in ["in", "laag"] else doet, 3)
	if not doet in ["in", "laag"]: return pl
	var zakt := 3 if doet == "laag" else 0
	var hap := Art.bak(kist({"voor": true}), false)              # de voorkant van de kist zit ervoor
	var img: Image = pl.img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			var q := Vector2i(x + pl.dx, y + pl.dy + zakt) + KRAB_IN - Vector2i(hap.dx, hap.dy)
			if q.x < 0 or q.x >= hap.img.get_width() or q.y >= hap.img.get_height() or q.y >= 0 and hap.img.get_pixelv(q).a > 0.5: img.set_pixel(x, y, Color(0, 0, 0, 0))
	return _bijgesneden(Art.Plaat.new(img, pl.dx, pl.dy + zakt))

const KRAB_IN := Vector2i(0, -9)          ## zo staat hij in de kist, vanaf haar voetpunt

# ------------------------------------------------------------------ op de kade

## Een open kist van latten. voor: alleen de twee kanten die naar je toe staan.
static func kist(p := {}) -> Array:
	var v: Array = []
	const B := 15
	const D := 12
	const H := 9
	for x in range(-B / 2, B / 2 + 1):
		for z in range(-D / 2, D / 2):
			var rechts := x == B / 2
			var links := z == D / 2 - 1
			var ver := x == -B / 2 or z == -D / 2
			if p.get("voor", false) and not rechts and not links: continue
			if rechts or links or ver:
				for y in H:
					var hoek := (rechts or x == -B / 2) and (links or z == -D / 2)
					var k: Color = HOUT[3] if hoek else (HOUT[5] if y == 4 else HOUT[1 if y > 4 else 2])
					if not hoek and y != 4 and Ruis.punt((x - z) >> 1, y, 5) < 0.12: k = HOUT[3]
					v.append({"x": x, "y": y, "z": z, "k": k if rechts or links else HOUT[4 if y < H - 1 else 2]})
			elif not p.get("voor", false): v.append({"x": x, "y": 0, "z": z, "k": HOUT[5]})
	return v

## De kruk van de havenmeester: groot en rond, op vier stevige poten.
static func kruk(_p := {}) -> Array:
	var v: Array = []
	for q in [[-4, -4], [3, -4], [-4, 3], [3, 3]]: Vorm.bx(v, q[0], 0, q[1], 2, 9, 2, HOUT[4])
	Vorm.bx(v, -3, 3, 4, 7, 1, 1, HOUT[3])
	Vorm.bx(v, 4, 3, -3, 1, 1, 7, HOUT[3])
	Vorm.cil(v, 0, 8, 0, 6.4, 2, HOUT[3])
	Vorm.cil(v, 0, 10, 0, 6.8, 1, HOUT[2])
	for q in v: if q["y"] == 10 and Vector2(q["x"], q["z"]).length() < 5.6: q["k"] = HOUT[1] if posmod(int(q["x"]) - int(q["z"]), 6) else HOUT[2]
	return v

## Het bankje van Noera en Yara, dat zolang bij Nabil blijft: hout, met een gele en een blauwe plank. Het staat met zijn rug naar de muur, net als zijn kruk.
const PLANK := {"geel": [Color("#FFE08A"), Color("#F2C04F"), Color("#D59B43")], "blauw": [Color("#8FBDE6"), Color("#5C8FCB"), Color("#4672A8")]}
static func bankje(_p := {}) -> Art.Plaat:
	const LANG := 23
	var v: Array = []
	for x: int in [2, LANG - 4]:                              # twee zijkanten: poten, en een stijl voor de rug
		Vorm.bx(v, x, 0, 8, 2, 8, 2, HOUT[4])
		Vorm.bx(v, x, 0, 0, 2, 20, 2, HOUT[4])
		Vorm.bx(v, x, 6, 2, 2, 2, 6, HOUT[5])
	for i in 3: Vorm.bx(v, 0, 8, 1 + i * 3, LANG, 1, 2, HOUT[1 if i % 2 else 2])      # de zitting: drie latten
	Vorm.bx(v, 0, 11, 1, LANG, 3, 1, PLANK["blauw"][1])       # de rug: een gele plank boven een blauwe
	Vorm.bx(v, 0, 16, 1, LANG, 3, 1, PLANK["geel"][1])
	return _met_schaduw(Vorm.draai(v))

## Iets dat er pas later staat neemt zijn schaduw zelf mee: de grond is dan al gebakken. Ze valt zoals bij alles op de kade (SCHADUW_X en SCHADUW_Z in kern/plekbouw.gd).
const GRONDSCHADUW := Color("#5c4d8552")
static func _met_schaduw(v: Array) -> Art.Plaat:
	var pl := Art.bak(v)
	var plek := {}
	for q: Dictionary in v:
		var x := roundi(q["x"] - 0.14 * (q["y"] + 1.0))
		var z := roundi(q["z"] + 0.36 * (q["y"] + 1.0))
		for r: Array in [[-1, 0], [0, 0], [-2, 1], [-1, 1], [0, 1], [1, 1]]: plek[Vector2i((x - z) * 2 + r[0], x + z + r[1])] = true
	var om := Rect2i(pl.dx, pl.dy, pl.img.get_width(), pl.img.get_height())
	for q: Vector2i in plek: om = om.merge(Rect2i(q, Vector2i.ONE))
	var img := Image.create_empty(om.size.x, om.size.y, false, Image.FORMAT_RGBA8)
	for q: Vector2i in plek: img.set_pixelv(q - om.position, GRONDSCHADUW)
	img.blit_rect_mask(pl.img, pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx, pl.dy) - om.position)
	return Art.Plaat.new(img, om.position.x, om.position.y)

## De dichte kist erachter.
static func dichte_kist(_p := {}) -> Array:
	var v: Array = []
	for x in 13:
		for y in 9:
			for z in 11:
				var zij := x in [0, 12]
				var k: Color = HOUT[5] if y == 4 else HOUT[1 if y > 4 else 2]
				if zij and (z in [0, 10] or y == 8) or y == 8 and z % 4 == 3: k = HOUT[3]
				v.append({"x": x - 6, "y": y, "z": z - 5, "k": k})
	return v

## Een klimplant met roze bloemen, in een terracotta pot tegen de hoek van het poorthuis (het vlak x = 0, de hoek op z = 0). Een ding dat
## "bloempol..." heet ritselt als je erop tikt (LOS in wereld.gd).
static func bloempol_roze(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 4, 0, 2, 2.4, 5, Palet.DAKPAN[2], 3.0)
	Vorm.cil(v, 4, 5, 2, 3.4, 1, Palet.DAKPAN[1])
	Vorm.tak(v, Vector3(3, 5, 2), Vector3(1, 26, 1), 0.4, HOUT[4])
	var roze: Array = [Color("#FBB6CF"), Color("#F48FB6"), Color("#E56C9E"), Color("#C24F86")]
	for q in [[3.0, 9.0, 2.0, 3.2, 3.0, 3.0], [1.6, 15.0, 2.4, 2.4, 3.4, 3.0], [1.0, 22.0, 1.2, 2.2, 3.6, 2.8], [1.0, 29.0, 2.2, 2.4, 3.4, 3.4]]:
		var n := v.size()
		Vorm.loof(v, q[0], q[1], q[2], q[3], q[4], q[5], Palet.LOOF.slice(2), {"zaad": int(q[1]), "ruw": 0.7})
		for i in range(n, v.size()):
			var r := Ruis.punt(int(v[i]["x"]) * 5 + int(v[i]["z"]), int(v[i]["y"]), 9)
			if r < 0.62: v[i]["k"] = roze[clampi(int(1.6 - (v[i]["y"] - q[1]) * 0.35 + r), 0, 3)]
	return v.filter(func(q): return q["x"] > 0)
