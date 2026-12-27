# SPDX-License-Identifier: GPL-3.0-or-later
class_name BakBeeld
extends RefCounted
## Hoe het bakspel eruitziet (ui/bakvlak.gd): een broodje met een letter erop, een bolletje en een lap deeg, de oven, de toonbank met de straat erachter, en het bordje van een klant.
## Kunstpixels; elk plaatje wordt een keer gemaakt.
##   BakBeeld.brood(BakBeeld.letter("baa", lijnen), "rauw")      rauw, bruin of donker      ... , true) = een lang brood, voor een woord
##   BakBeeld.letter("baa", lijnen)      BakBeeld.woord(streken)      wat erop staat: {"id", "romp": [lijnen], "lichtjes", "dik"}

const DEEG := {"rand": Color("b58a5a"), "diep": Color("e2c598"), "vol": Color("f5e4c3"), "licht": Color("fffbf0"), "kerf": Color("8a5a2e"), "kerf_licht": Color("c9955a")}
const BRUIN := {"rand": Color("5f3115"), "diep": Color("b3642c"), "vol": Color("dc954a"), "licht": Color("ffdc9a"), "kerf": Color("7d4119"), "kerf_licht": Color("fff0c4")}
const DONKER := {"rand": Color("170f16"), "diep": Color("2b1f2a"), "vol": Color("43323b"), "licht": Color("6d5660"), "kerf": Color("1d131b"), "kerf_licht": Color("8f7a80")}
const KLEUR := {"rauw": DEEG, "bruin": BRUIN, "donker": DONKER}
const ROND := Vector2i(50, 38)         ## zo groot is een broodje ...
const LANG := Vector2i(106, 46)         ## ... en een lang brood
const STEEN := {"rand": Color("5a2b2b"), "diep": Color("8f4a40"), "vol": Color("b0604f"), "licht": Color("cc8068"), "top": Color("e2a17f")}
const HOUT := {"rand": Color("4a2f1c"), "diep": Color("8f5a33"), "vol": Color("b67c48"), "licht": Color("dba568"), "top": Color("f3cf96")}
const LUIFEL := [Color("2f8f8f"), Color("fff3dc")]

static var _kas := {}
static func _een_keer(sleutel: String, maak: Callable) -> ImageTexture:
	if not _kas.has(sleutel): _kas[sleutel] = ImageTexture.create_from_image(maak.call())
	return _kas[sleutel]
static func _leeg(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

# ------------------------------------------------------------------ brood

static func letter(wie: String, lijnen: Array = []) -> Dictionary:
	var t := wie + "_los"
	var p := {"romp": Array(Schrijver.romp(t)), "lichtjes": Schrijver.puntjes(t)} if lijnen.is_empty() else LetterPlant.pas(wie, lijnen)
	return {"id": wie if lijnen.is_empty() else "%s %d" % [wie, hash(lijnen)], "romp": p["romp"], "lichtjes": p["lichtjes"]}

## Een heel woord, zoals het in deze Streken staat: dat van het kind zelf.
static func woord(s: Streken) -> Dictionary:
	var romp := []
	var stippen := PackedVector2Array()
	for i in s.lijnen.size():
		romp.append_array(s.lijnen[i] + s.tekens[i])
		stippen.append_array(Transform2D(0.0, Vector2.ONE * Schrift.HONDERD, 0.0, Vector2.ZERO) * (s.letters[i]["lichtjes"] as PackedVector2Array))
	return {"id": "%s %d" % [s.woord_, hash(romp)], "romp": romp, "lichtjes": stippen}

static func brood(wat: Dictionary, hoe := "bruin", lang := false) -> ImageTexture:
	return _een_keer("brood %s %s %s" % [wat.get("id", ""), hoe, lang], func() -> Image: return _brood(wat, KLEUR[hoe], LANG if lang else ROND))

static func _bol(uit: Array[Rect2i], m: Vector2, rx: float, ry: float) -> void:
	for k in range(-int(ry), int(ry) + 1):
		var b := int(rx * sqrt(maxf(0.0, 1.0 - k * k / ((ry + 0.4) * (ry + 0.4)))))
		uit.append(Rect2i(roundi(m.x) - b, roundi(m.y) + k, b * 2 + 1, 1))

static func _brood(wat: Dictionary, k: Dictionary, maat: Vector2i) -> Image:
	var s: Array[Rect2i] = []
	var m := Vector2(maat) * 0.5
	var lang := maat.x > 60
	if lang: for x: float in [-30.0, -20.0, -10.0, 0.0, 10.0, 20.0, 30.0]: _bol(s, m + Vector2(x, 0), 20.0, 20.5)
	else: _bol(s, m, 22.5, 16.5)
	var om := Rect2i(Vector2i.ZERO, maat)
	var b := Schrift.relief(s, om, k)
	b[0].blit_rect_mask(b[1], b[1], om, Vector2i.ZERO)
	var p := b[0]
	var vol := b[1]
	for y in maat.y: for x in maat.x:                        # rond: van boven licht, onderaan in de schaduw
		if vol.get_pixel(x, y).a < 0.5: continue
		var d := Vector2((x + 0.5 - m.x) / (m.x - 3.0), (y + 0.5 - m.y) / (m.y - 2.0))
		var l := d.dot(Vector2(-0.35, -0.75)) + 0.12 * float((x + y) % 2)
		p.set_pixel(x, y, k["licht"] if l > 0.62 else k["diep"] if l < -0.42 else k["vol"])
	var lot := RandomNumberGenerator.new()
	lot.seed = hash(wat.get("id", "")) + 3
	for i in maat.x * maat.y / 60:                           # meel op het deeg, vlekjes op de korst
		var q := Vector2i(lot.randi() % maat.x, lot.randi() % maat.y)
		if vol.get_pixelv(q).a > 0.5: p.set_pixelv(q, Color.WHITE if k == DEEG else k["diep"] if lot.randf() < 0.5 else k["licht"])
	if (wat.get("romp", []) as Array).is_empty(): return p
	var lijnen: Array = wat["romp"]
	var kader := Schrijver.kader(lijnen + ([wat["lichtjes"]] if not (wat["lichtjes"] as PackedVector2Array).is_empty() else []))
	var ruim := Vector2(maat) - (Vector2(22, 15) if not lang else Vector2(24, 12))
	var keer := minf(minf(ruim.x / maxf(kader.size.x, 1.0), ruim.y / maxf(kader.size.y, 1.0)), 0.3)
	var naar := Transform2D(0.0, Vector2(keer, keer), 0.0, m - kader.get_center() * keer)
	for laag: Array in [[2, "kerf"], [1, "kerf_licht"]] if not lang or k != DEEG else [[1, "kerf"]]:      # een brede kerf, met iets lichts erin: zo lees je hem ook klein
		for l: PackedVector2Array in lijnen:
			var fijn := naar * l
			for i in fijn.size():
				var tot := fijn[mini(i + 1, fijn.size() - 1)]
				var n := maxi(1, ceili(fijn[i].distance_to(tot) * 1.5))
				for j in n: _stip(p, vol, fijn[i].lerp(tot, j / float(n)), laag[0], k[laag[1]])
	for q in naar * (wat["lichtjes"] as PackedVector2Array):
		if lang: for schuif: Vector2 in [Vector2.ZERO, Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]: _stip(p, vol, q + schuif, 2, k["kerf"])
		else: _stip(p, vol, q, 3, k["kerf"])
		_stip(p, vol, q, 2 if not lang else 1, Color("ffd55e") if k != DONKER else Color("b58a4a"))
		if not lang: _stip(p, vol, q - Vector2(0.6, 0.6), 1, Color("fffbe0") if k != DONKER else Color("d9b27c"))
	return p

static func _stip(p: Image, vol: Image, q: Vector2, r: int, kleur: Color) -> void:
	var m := Vector2i(q.floor())
	var van := -(r / 2)
	for y in range(van - int(r == 3), van + r + int(r == 3)): for x in range(van - int(r == 3), van + r + int(r == 3)):
		if r == 3 and absi(x) + absi(y) > 3: continue
		var hier := m + Vector2i(x, y)
		if Rect2i(Vector2i.ONE, p.get_size() - Vector2i(2, 2)).has_point(hier) and vol.get_pixelv(hier).a > 0.5: p.set_pixelv(hier, kleur)

## Een bolletje deeg, 18 bij 16.
static func bolletje() -> ImageTexture:
	return _een_keer("bolletje", func() -> Image:
		var s: Array[Rect2i] = []
		_bol(s, Vector2(9, 8), 7.0, 6.0)
		var om := Rect2i(0, 0, 19, 17)
		var b := Schrift.relief(s, om, DEEG)
		b[0].blit_rect_mask(b[1], b[1], om, Vector2i.ZERO)
		b[0].fill_rect(Rect2i(5, 4, 4, 2), DEEG["licht"])
		return b[0])

## De lap deeg op tafel, zo groot als het tekenvlak. De kant is niet recht: hij is met een roller uitgerold.
static func lap(m: Vector2i) -> ImageTexture:
	return _een_keer("lap %s" % m, func() -> Image:
		var p := _leeg(m.x, m.y)
		var half := Vector2(m) * 0.5
		var binnen := func(x: int, y: int, erin: float) -> bool:
			var q := Vector2(x + 0.5, y + 0.5) - half
			var hoek := q.angle()
			var golf := 1.6 * sin(hoek * 5.0 + 0.7) + 1.2 * sin(hoek * 9.0 + 2.0)
			var r := 26.0                                    # een vierkant met heel ronde hoeken
			var d := (q.abs() - (half - Vector2(r + 3.0, r + 3.0))).max(Vector2.ZERO).length()
			return d < r + golf - erin
		for y in m.y: for x in m.x:
			if not binnen.call(x, y, 0.0): continue
			var kleur: Color = DEEG["vol"]
			if not binnen.call(x, y, 1.5): kleur = DEEG["rand"]
			elif not binnen.call(x + 2, y + 3, 1.0): kleur = DEEG["diep"]
			elif not binnen.call(x - 2, y - 3, 1.0): kleur = DEEG["licht"]
			p.set_pixel(x, y, kleur)
		var lot := RandomNumberGenerator.new()
		lot.seed = 4
		for i in m.x * m.y / 90:
			var q := Vector2i(lot.randi() % m.x, lot.randi() % m.y)
			if binnen.call(q.x, q.y, 6.0): p.fill_rect(Rect2i(q, Vector2i(lot.randi_range(1, 3), 1)), Color("fffaf0") if lot.randf() < 0.6 else Color("ecd6ab"))
		return p)

# ------------------------------------------------------------------ de oven

## Metselwerk met een ronde kop. Waar de deuren zitten (`gaten`) tekent het vlak zelf; onderaan ligt hout.
static func oven(m: Vector2i, gaten: Array) -> ImageTexture:
	return _een_keer("oven %s %s" % [m, gaten], func() -> Image:
		var p := _leeg(m.x, m.y)
		var r := m.x * 0.5
		var kop := 26.0                                      # zo hoog is de boog
		var lot := RandomNumberGenerator.new()
		for y in m.y: for x in m.x:
			var d := absf(x + 0.5 - r) / r
			var top := kop * (1.0 - sqrt(maxf(0.0, 1.0 - d * d)))
			if y < top: continue
			var rij := y / 8
			var br := 15
			var x2 := x + (rij % 2) * 7
			lot.seed = hash(Vector2i(x2 / br, rij))
			var kleur: Color = STEEN["licht"] if lot.randf() < 0.2 else STEEN["diep"] if lot.randf() < 0.18 else STEEN["vol"]
			if y % 8 == 7 or x2 % br == 0: kleur = STEEN["rand"].lerp(STEEN["diep"], 0.55)
			elif y % 8 == 0: kleur = kleur.lerp(STEEN["top"], 0.4)
			if y < top + 2.0 or x < 2 or x >= m.x - 2: kleur = STEEN["rand"]
			elif y < top + 6.0: kleur = STEEN["top"] if int((x + 3) / 9) % 2 else STEEN["licht"]
			p.set_pixel(x, y, kleur)
		for g: Rect2i in gaten:                              # een boog van lichte steen om elke deur
			var om := g.grow(5)
			for y in range(om.position.y, om.end.y): for x in range(om.position.x, om.end.x):
				if x >= g.position.x - 1 and x <= g.end.x and y >= g.position.y - 1 and y <= g.end.y: continue
				if Vector2(maxf(0.0, maxf(om.position.x + 5.0 - x, x - om.end.x + 6.0)), maxf(0.0, maxf(om.position.y + 5.0 - y, y - om.end.y + 6.0))).length() > 6.4: continue
				var kant := y < g.position.y or y >= g.end.y
				p.set_pixel(x, y, STEEN["rand"] if (x if kant else y) % 11 == 0 else STEEN["top"] if y < g.position.y + 2 else Color("cf8f70"))
		var onder: int = (gaten[-1] as Rect2i).end.y + 11
		if m.y - onder > 15:                                 # het hout onder de oven
			var h := Rect2i(12, onder, m.x - 24, m.y - onder - 4)
			p.fill_rect(h.grow(2), STEEN["rand"])
			p.fill_rect(h, Color("2f1a20"))
			for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]:
				var c := Vector2(h.position.x + 7 + q.x * 12 + q.y * 6, h.end.y - 6 - q.y * 10)
				if c.x > h.end.x - 6 or c.y < h.position.y + 5: continue
				for yy in range(-5, 6): for xx in range(-5, 6):
					var l := Vector2(xx, yy).length()
					if l < 5.4: p.set_pixel(int(c.x) + xx, int(c.y) + yy, HOUT["rand"] if l > 4.3 else HOUT["diep"] if l > 3.0 and l < 3.8 or l < 1.2 else HOUT["licht"])
		return p)

# ------------------------------------------------------------------ de toonbank, en wat erachter ligt

## Wat je boven de toonbank ziet: de lucht, de zee met de toren (op `tx`, ver weg), en de luifel van de winkel. `blad` = de rij waar het blad begint.
static func straat(m: Vector2i, blad: int, tx: int, avond := false) -> ImageTexture:
	return _een_keer("straat %s %d %d %s" % [m, blad, tx, avond], func() -> Image:
		var p := _leeg(m.x, m.y)
		var lucht := [Color("8fd0f2"), Color("a8dcf4"), Color("c3e8f5"), Color("dcf1f3"), Color("f3f3e2")] if not avond else [Color("343a72"), Color("49498a"), Color("6d5a9c"), Color("a5739f"), Color("e09a86")]      # aan het eind van hoofdstukje 24 is het buiten avond
		var nat := [Color("5fb9c9"), Color("4aa3bd"), Color("9adbe0")] if not avond else [Color("8a6fa4"), Color("4d4f8c"), Color("c98c9a")]
		var zee := blad - 22
		for y in m.y: for x in m.x:
			var t := clampf(y / float(zee), 0.0, 0.999) * lucht.size()
			var i := int(t)
			if t - i > 0.75 and (x + y) % 2 == 0: i = mini(i + 1, lucht.size() - 1)
			p.set_pixel(x, y, lucht[i] if y < zee else nat[0] if y < zee + 2 else nat[1] if (x * 3 + y * 7) % 23 > 3 else nat[2])
		p.fill_rect(Rect2i(0, blad - 9, m.x, 9), Color("ecd9b4"))      # de stoep
		for x in range(0, m.x, 19): p.fill_rect(Rect2i(x, blad - 9, 1, 9), Color("d6bd92"))
		p.fill_rect(Rect2i(0, blad - 9, m.x, 1), Color("fff1d2"))
		for w: Array in [[int(m.x * 0.3), int(zee * 0.45), 12], [int(m.x * 0.74), int(zee * 0.36), 9]]:      # twee wolkjes
			for k: Vector2i in [Vector2i(-7, 2), Vector2i(0, 0), Vector2i(7, 2)]:
				var s: Array[Rect2i] = []
				_bol(s, Vector2(w[0] + k.x, w[1] + k.y), w[2] * 0.6, 4.0)
				for q in s: p.fill_rect(q, Color("ffffff") if not avond else Color("b98bb0"))
		for y in range(zee - 34, zee + 2):
			var half := 3 + (y - zee + 34) / 14
			for x in range(tx - half, tx + half + 1): p.set_pixel(x, y, Color("d9604f") if ((y - zee + 34) / 7) % 2 == 0 else Color("fff6e6"))
		p.fill_rect(Rect2i(tx - 4, zee - 40, 9, 6), Color("ffe07a") if not avond else Color("5a5688"))      # 's avonds zie je dat zijn lamp uit is: die gaat pas in verhaal 7 aan
		p.fill_rect(Rect2i(tx - 5, zee - 42, 11, 2), Color("6b3a4a"))
		p.fill_rect(Rect2i(tx - 5, zee - 34, 11, 1), Color("6b3a4a"))
		for x in m.x:                                        # de luifel, met schulpen
			var baan := x / 13
			var in_baan := (x % 13) - 6
			var laag := 15 + roundi(sqrt(maxf(0.0, 42.0 - in_baan * in_baan)))
			for y in mini(laag, m.y): p.set_pixel(x, y, Color("1f5f66") if y < 1 or y == laag - 1 else (LUIFEL[baan % 2] as Color).darkened(0.12 if y > 11 and y < 15 else 0.0))
		return p)

## De toonbank van onze kant: het blad, en eronder een plank waar de bolletjes deeg op liggen.
static func toonbank(b: int, h: int) -> ImageTexture:
	return _een_keer("toonbank %d %d" % [b, h], func() -> Image:
		var p := _leeg(b, h)
		p.fill(HOUT["diep"])
		for x in range(0, b, 34): p.fill_rect(Rect2i(x, 10, 1, h), HOUT["rand"])
		p.fill_rect(Rect2i(0, 0, b, 10), HOUT["licht"])
		p.fill_rect(Rect2i(0, 0, b, 2), HOUT["top"])
		p.fill_rect(Rect2i(0, 8, b, 2), HOUT["rand"])
		for i in 9: p.fill_rect(Rect2i((i * 37) % maxi(1, b - 18), 4 + i % 3, 14, 1), HOUT["vol"])
		p.fill_rect(Rect2i(0, 10, b, h - 14), Color("6d4227"))
		p.fill_rect(Rect2i(0, 10, b, 3), Color("50301d"))
		p.fill_rect(Rect2i(0, h - 4, b, 3), HOUT["licht"])
		p.fill_rect(Rect2i(0, h - 1, b, 1), HOUT["rand"])
		return p)

## De tafel, met nerven en meel.
static func tafel(m: Vector2i) -> ImageTexture:
	return _een_keer("tafel %s" % m, func() -> Image:
		var p := _leeg(m.x, m.y)
		p.fill(Color("d9a066"))
		var lot := RandomNumberGenerator.new()
		lot.seed = 12
		for y in range(0, m.y, 31): p.fill_rect(Rect2i(0, y, m.x, 1), Color("b67c48"))
		for i in m.x * m.y / 260: p.fill_rect(Rect2i(lot.randi() % m.x, lot.randi() % m.y, lot.randi_range(8, 30), 1), Color("cb9058"))
		p.fill_rect(Rect2i(0, 0, m.x, 3), Color("eebf87"))
		for i in m.x * m.y / 130:                            # meel, het meest aan de kanten van de lap
			var q := Vector2i(lot.randi() % m.x, lot.randi() % m.y)
			p.fill_rect(Rect2i(q, Vector2i(lot.randi_range(1, 4), 1)), Color("f6e3c0"))
		return p)

## Het bordje van een klant: donker hout met een lijst, en onderaan een strook papier voor de gewone letters.
static func bordje(m: Vector2i, aan: bool) -> ImageTexture:
	return _een_keer("bordje %s %s" % [m, aan], func() -> Image:
		var p := _leeg(m.x, m.y)
		var lijst: Color = Color("f7c64f") if aan else HOUT["licht"]
		p.fill_rect(Rect2i(1, 0, m.x - 2, m.y), HOUT["rand"])
		p.fill_rect(Rect2i(0, 1, m.x, m.y - 2), HOUT["rand"])
		p.fill_rect(Rect2i(1, 1, m.x - 2, m.y - 2), lijst)
		p.fill_rect(Rect2i(2, 2, m.x - 4, 1), Color("fff0b8") if aan else HOUT["top"])
		p.fill_rect(Rect2i(4, 4, m.x - 8, m.y - 21), Color("2c2a52"))
		p.fill_rect(Rect2i(4, 4, m.x - 8, 1), Color("1d1b3c"))
		p.fill_rect(Rect2i(4, m.y - 16, m.x - 8, 13), Color("fffaf0"))
		p.fill_rect(Rect2i(4, m.y - 4, m.x - 8, 1), Color("e3cfa6"))
		return p)

static func rookje(r: int, kleur: Color) -> ImageTexture: return Schrift.rondje(r, kleur)
