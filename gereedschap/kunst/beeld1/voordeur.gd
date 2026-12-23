# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De voordeur van het beginscherm: een muur in de vroege ochtend, met een grote blauwe deur waar het licht doorheen piept. Recht van voren, 270 bij 600.
##   Voordeur.bouw()             dicht
##   Voordeur.bouw(0.45)         op een kier        Voordeur.bouw(1.0)     open: een pad, de zee, en de vuurtoren in de eerste zon
##   Voordeur.bouw(0.0, 1.0)     dicht, met meer licht erachter: wissel die twee langzaam af en de deur ademt
## Alle maten zijn kunstpixels van het plaatje; onderdelen/titel.gd zet wat het spel nodig heeft in titel.json.
const Doek := preload("res://beeld1/doek.gd")
const Groen := preload("res://beeld1/groen.gd")
const Uitzicht := preload("res://beeld1/uitzicht.gd")
const R := preload("res://beeld1/rijen.gd")
const Ruis := preload("res://kern/ruis.gd")

const BREED := 270
const HOOG := 600
const MIDDEN := 135.0
const STRAAL := 54.0                 ## van de boog; de opening is dus 108 breed
const BOOG := 298                    ## hier begint de boog
const TOP := 244
const ONDER := 437                   ## hier begint de stoep
const DAKRAND := 92
const GROND := 447                   ## hier raakt de muur de straat
const EINDER := 335.0                ## zo hoog kijken we: hier lopen de voegen van de straat naartoe, en hier ligt straks de zee
const DAG := 4.0                     ## zo dik is de muur om de deur te zien
const ZON := Vector2(135, 307)       ## het midden van het bovenlicht, een zon die opkomt
const KNOP := Vector2(176.5, 372)
const WACHT := [60, 224, 150, 230]   ## de deur met zijn lijst en de stoep: dit stuk staat op de pagina terwijl het spel laadt

const GLAS: Array = [Color("#FFFDE8"), Color("#FFF4BE"), Color("#FFE58F"), Color("#FFD069"), Color("#F9B656"), Color("#E99C50")]

## Hoe diep binnen de opening; onder nul = zoveel erbuiten.
static func diep(x: float, y: float) -> float:
	if y < BOOG: return STRAAL - Vector2(x + 0.5 - MIDDEN, y + 0.5 - BOOG).length()
	return STRAAL - absf(x + 0.5 - MIDDEN)

static func bouw(stand := 0.0, gloed := 0.0) -> Image:
	var d := Doek.new(BREED, HOOG)
	_lucht(d)
	_muur(d)
	_dak(d)
	_lijst(d)
	_dagkant(d)
	if stand > 0.0:
		Uitzicht.teken(d, Rect2i(81, TOP, 108, ONDER - TOP), func(x: int, y: int) -> bool: return diep(x, y) > DAG)
		_blad_open(d, stand)
	else: _blad(d, gloed)
	_straat(d)
	_stoep(d)
	_muizendeur(d)
	_lamp(d)
	_citroenboom(d)
	_klimmer(d)
	_meeuw(d)
	return d.klaar(func(x: int, y: int) -> float: return _licht(x, y, stand, gloed))

## Alleen de dichte deur met zijn lijst en de stoep, de rest doorzichtig: precies het stuk WACHT van het grote plaatje.
static func los() -> Image:
	var d := Doek.new(BREED, HOOG)
	_lijst(d)
	_dagkant(d)
	_blad(d)
	_stoep(d, false)
	return d.klaar(func(x: int, y: int) -> float: return _licht(x, y, 0.0, 0.0)).get_region(Rect2i(WACHT[0], WACHT[1], WACHT[2], WACHT[3]))

# ------------------------------------------------------------------ licht

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

## Hoeveel trappen onder vol licht: de ochtend komt van rechtsboven, en dan het bord, de lamp, en wat er door de deur komt.
static func _licht(x: int, y: int, stand: float, gloed: float) -> float:
	var a := diep(x, y) if y < ONDER else -99.0
	var l := 2.3 + 2.5 * maxf(0.0, (y - 96) / 380.0) + 0.9 * (1.0 - x / 270.0) * clampf((GROND - y) / 140.0, 0.0, 1.0)
	if a > DAG: l = 4.2                                     # op de deur zelf geen banden
	l -= 2.0 * _val(Vector2((x - 135.0) / 112.0, (y - 199.0) / 76.0).length())
	l -= 1.9 * _val(Vector2((x - 34.0) / 40.0, (y - 238.0) / 44.0).length())
	if stand <= 0.0:
		l -= (1.8 + gloed * 1.4) * _val(Vector2((x - MIDDEN) / (74.0 + gloed * 10.0), (y - ZON.y + 7.0) / (62.0 + gloed * 10.0)).length())        # door het bovenlicht
		if y >= ONDER: l -= (3.4 + gloed) * _val(Vector2((x - MIDDEN) / (74.0 + gloed * 14.0), (y - ONDER) / (22.0 + gloed * 18.0)).length())      # onder de deur door
		return maxf(0.0, l)
	if y < ONDER:
		return 2.6 if a > DAG else maxf(0.0, l - 3.4 * stand * _val(-a / 52.0))
	# een baan licht over de stoep en de straat; op een kier alleen rechts
	var rek := 1.0 + (y - ONDER) * 0.012
	var links := MIDDEN - (50.0 - 74.0 * (1.0 - stand)) * rek
	var rand := minf(x - links, MIDDEN + 50.0 * rek - x)
	return maxf(0.0, l - 5.2 * clampf(rand / 12.0 + 0.5, 0.0, 1.0) * clampf(1.15 - (y - ONDER) / 150.0, 0.0, 1.0))

# ------------------------------------------------------------------ lucht en dak

const LUCHT: Array = [Color("#7F9BDD"), Color("#93ABE4"), Color("#ACBBEA"), Color("#C6C8EC"), Color("#DFD2E8"), Color("#F3D9DE"), Color("#FDE1D0"), Color("#FFEAC6")]

static func _lucht(d: Doek) -> void:
	for y in DAKRAND + 6:
		for x in BREED: d.kleur(x, y, LUCHT[clampi(Doek.trap(float(y) / (DAKRAND + 4) * (LUCHT.size() - 1), x, y), 0, LUCHT.size() - 1)])
	for i in 13:                                            # de laatste sterren
		var p := Vector2i(Ruis.heel(i, 5, 2) % BREED, 3 + Ruis.heel(i, 6, 2) % 40)
		d.kleur(p.x, p.y, LUCHT[7])
		if i % 4 == 0: for q: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]: d.kleur(p.x + q.x, p.y + q.y, LUCHT[clampi(2 + p.y / 12, 0, 5)])
	for w: Array in [[186, 47, 58], [22, 62, 44], [118, 30, 34], [262, 70, 40]]: _wolk(d, w[0], w[1], w[2])

## Een wolkje met een platte onderkant, roze van de zon die nog moet komen.
static func _wolk(d: Doek, x: int, y: int, breed: int) -> void:
	for py in range(y - breed / 3, y + 1):
		for px in range(x - breed, x + breed):
			var vol := -9.0
			for i in 5:
				var t := (i + 0.5) / 5.0
				var straal := breed * (0.08 + 0.12 * sin(t * PI) + 0.05 * Ruis.punt(i, x, 1))
				vol = maxf(vol, 1.0 - Vector2(px - x - breed * (t - 0.5), (py - y + straal * 0.5) * 1.3).length() / straal)
			if vol > 0.0: d.kleur(px, py, Color("#E9C9DF") if py > y - 2 else Color("#FFF1EA") if vol > 0.34 or py < y - breed / 9 else Color("#FADADF"))

static func _dak(d: Doek) -> void:
	# de kopse kanten van een rij dakpannen, en een witte kroonlijst eronder
	for k in range(-1, 24):
		var m := k * 12 + 5
		d.vorm(Rect2i(m - 6, DAKRAND - 7, 13, 14), R.DAK, func(x: int, y: int) -> bool:
			var u := x - m
			return absi(u) <= 5 and y >= DAKRAND - 7 + absi(u) / 3 and Vector2(u, maxf(0.0, y - DAKRAND) * 1.1).length() <= 5.6,
			func(x: int, y: int) -> int: return (-1 if x - m in [1, 2, 3] else 0 if x > m - 3 else 1) + (1 if y > DAKRAND + 2 else 0))
	d.vul(Rect2i(0, DAKRAND + 5, BREED, 11), R.STEEN, func(_x: int, y: int) -> int: return [2, 0, -1, 0, 1, 0, -1, 0, 1, 2, 3][y - DAKRAND - 5])

# ------------------------------------------------------------------ muur

static func _muur(d: Doek) -> void:
	d.vul(Rect2i(0, DAKRAND + 6, BREED, GROND - DAKRAND - 6), R.MUUR, func(x: int, y: int) -> int: return 1 if y < DAKRAND + 21 else 0)
	# hier en daar een veeg van het pleisteren, en twee plekken waar het eraf viel: daar zie je de bakstenen
	for i in 46:
		var x0 := Ruis.heel(i, 1, 11) % BREED
		var y0 := DAKRAND + 26 + Ruis.heel(i, 2, 11) % (GROND - DAKRAND - 48)
		for x in range(x0, x0 + 5 + Ruis.heel(i, 3, 11) % 10): d.tint(x, y0 + (x - x0) / 7, 1 if i % 3 else -1)
	for q: Array in [[222, 352, 13, 10, 3], [18, 196, 11, 8, 8]]: _baksteen(d, q[0], q[1], q[2], q[3], q[4])
	for x: int in [106, 161]: d.stempel(x, 152, [".i.", "iki", "iji", ".j.", ".j.", ".j.", ".j.", ".j.", ".j."], {"i": [R.IJZER, 4], "j": [R.IJZER, 3], "k": [R.IJZER, 0]})      # hier hangt het bord aan
	d.vul(Rect2i(0, GROND - 13, BREED, 13), R.STEEN, func(x: int, y: int) -> int:
		var j := y - GROND + 13
		var k := posmod(x + 9, 31)
		return -1 if j == 0 else 3 if j == 12 or k == 0 else 0 if k == 1 else 1)

static func _baksteen(d: Doek, cx: int, cy: int, rx: int, ry: int, zaad: int) -> void:
	var in_ := func(x: int, y: int) -> bool: return Vector2(float(x - cx) / rx, float(y - cy) / ry).length() + (Ruis.vlek(x, y * 1.4, 6.0, zaad) - 0.5) * 0.9 < 0.9
	for y in range(cy - ry * 2, cy + ry * 2):
		for x in range(cx - rx * 2, cx + rx * 2):
			if not in_.call(x, y):
				if in_.call(x, y - 1) or in_.call(x - 1, y): d.tint(x, y, -1)          # de rand van het pleister vangt licht
				continue
			var rij := floori(y / 5.0)
			var u := posmod(x + (6 if rij % 2 else 0), 12)
			var voeg := posmod(y, 5) == 4 or u == 11
			var schaduw := 1 if not in_.call(x, y - 1) or not in_.call(x + 1, y) else 0
			d.zet(x, y, R.MUUR if voeg else R.DAK, (2 if voeg else -1 + Ruis.heel(floori((x + (6 if rij % 2 else 0)) / 12.0), rij, zaad) % 2) + schaduw)

## De natuurstenen lijst om de deur: blokken langs de kanten, wiggen in de boog.
static func _lijst(d: Doek) -> void:
	d.vul(Rect2i(60, TOP - 16, 150, ONDER - TOP + 16), R.STEEN, func(x: int, y: int):
		var a := -diep(x, y)
		if a <= 0.0: return null
		var t := 0
		var dik := 13.0
		if y >= BOOG:
			var blok := (y - BOOG) / 21
			var j := (y - BOOG) % 21
			dik = 16.0 if blok % 2 == 0 else 12.0
			t = 3 if j == 20 else -1 if j == 0 else [0, 1, 0, 0, 1, 0, 1][(blok * 3 + int(x > 135)) % 7]
		else:
			var h := rad_to_deg(Vector2(x + 0.5 - MIDDEN, BOOG - y - 0.5).angle())          # 0 = rechts, 90 = boven
			var u := fposmod(h, 20.0)
			t = 3 if u / 180.0 * PI * (STRAAL + a) < 1.0 else -1 if u > 18.6 else [0, 1, 0, 0, 1, 0, 1, 0, 1][clampi(int(h / 20.0), 0, 8)]
		if a > dik: return null
		if a > dik - 1.0: return 4 if x < 135 else 3
		if a > dik - 2.0 and x > 135: return mini(t, -1)
		return (-1 if x < 135 else 2) if a < 1.0 else t)

## De dagkant: links vangt hij licht, rechts en boven niet.
static func _dagkant(d: Doek) -> void:
	d.vul(Rect2i(81, TOP, 108, ONDER - TOP), R.STEEN, func(x: int, y: int):
		var a := diep(x, y)
		if a <= 0.0 or a > DAG: return null
		return 5 if a > 3.0 else 2 if x < 100 and y > BOOG - 28 else 4)

# ------------------------------------------------------------------ de deur

static func _blad(d: Doek, gloed := 0.0) -> void:
	d.vul(Rect2i(81, TOP, 108, ONDER - TOP), R.DEUR, func(x: int, y: int):
		var a := diep(x, y)
		return _toon(x, y, a) if a > DAG else null)
	for y in range(ZON.y - 44, ZON.y + 1):
		for x in range(90, 180):
			var q = _glas(x + 0.5, y + 0.5)
			if q is Color: d.kleur(x, y, q if gloed <= 0.0 else GLAS[maxi(0, GLAS.find(q) - 1)])
			elif q != null: d.zet(x, y, R.DEUR, q)
	_beslag(d)
	# het licht erachter piept langs de rechterkant en onderlangs
	for y in range(BOOG + 6, ONDER): d.kleur(184, y, GLAS[(1 if y > BOOG + 40 else 2 if y > BOOG + 20 else 4) - int(gloed > 0.0)])
	for x in range(86, 185): d.kleur(x, ONDER - 1, GLAS[0 if absi(x - 135) < 30 else 1 if absi(x - 135) < 42 else 2])

## Naar binnen open; het scharnier zit links. Alles wat op het blad staat schuift in perspectief mee.
static func _blad_open(d: Doek, stand: float) -> void:
	var hoek := deg_to_rad(80.0 * stand)
	var c := cos(hoek)
	var s := sin(hoek) / 300.0
	for y in range(TOP, ONDER):
		for x in range(85, 185):
			if diep(x, y) <= DAG: continue
			var som := 0.0
			var n := 0
			var glas := 0
			var koper := 0
			var glans := 0.0
			for k in 5:                                       # een pixel ziet hier een paar kolommen van de deur tegelijk
				var px := x + (k + 0.5) / 5.0
				var noemer := c - (px - MIDDEN) * s
				if noemer <= 0.0: continue
				var u := (px - 85.0) / noemer
				var vy := EINDER + (y + 0.5 - EINDER) * (1.0 + u * s)
				var a := diep(84.5 + u, vy - 0.5)
				if u > 100.0 or a <= DAG or vy > ONDER - 2: continue
				n += 1
				var q = _glas(85.0 + u, vy)
				var g = _koper(int(85.0 + u), int(vy))
				if q is Color: glas += 1
				elif g != null:
					koper += 1
					glans += g
				else: som += q if q != null else _toon(int(85.0 + u), int(vy), a)
			if n < 3: continue
			if glas * 2 > n: d.kleur(x, y, GLAS[1])
			elif koper * 2 > n: d.zet(x, y, R.GOUD, roundi(glans / koper) + 1)
			else: d.zet(x, y, R.DEUR, roundi(som / (n - glas - koper)) + (2 if glas > 0 else 1))
	# de knop steekt uit
	var t := 1.0 + (KNOP.x - 85.0) * s
	var k := Vector2((85.0 + (KNOP.x - 85.0) * (c + MIDDEN * s)) / t, EINDER + (KNOP.y - EINDER) / t)
	var half := Vector2(lerpf(8.0, 3.8, stand), 8.0) / t
	for y in range(floori(k.y - 9), ceili(k.y + 9)):
		for x in range(floori(k.x - 9), ceili(k.x + 9)):
			var r := ((Vector2(x - 0.5, y + 0.5) - k) / half).length()
			if r < 1.0: d.zet(x, y, R.GOUD, 3 if r > 0.80 else -2 if x + 0.5 > k.x + 1.0 and y + 0.5 < k.y - 1.0 and r < 0.6 else 0)

## De toon van het blad op een plek: stijlen, vier vakken met een schuine rand, en wat nerf.
static func _toon(x: int, y: int, a: float) -> int:
	if a < 5.0: return 3 if x > 135 or y < BOOG - 28 else -1
	if a < 6.0 and x > 135: return -1
	var nerf := 1 if Ruis.punt(x, y / 19, 4) < 0.16 else 0
	for v: Array in [[95, 324, 131, 366], [139, 324, 175, 366], [95, 384, 131, 420], [139, 384, 175, 420]]:          # links, boven, rechts, onder
		if x < v[0] or x >= v[2] or y < v[1] or y >= v[3]: continue
		var l: int = x - v[0]
		var b: int = y - v[1]
		var r: int = v[2] - 1 - x
		var o: int = v[3] - 1 - y
		var m := mini(mini(l, r), mini(b, o))
		if m == 0: return 3 if b == 0 or r == 0 else 1 if l == 0 else -1
		if m == 4: return 2 if o == m or l == m else 0
		if m < 4: return -1 if b == m or r == m and o != m else 1
		return -1 if m == 5 and (b == 5 or r == 5) else nerf
	return nerf

## Het glas boven in de deur: een zon die opkomt, met zeven stralen. Een kleur voor glas, een toon voor hout, null = hier niets van.
static func _glas(x: float, y: float):
	var p := Vector2(x - ZON.x, ZON.y - y)
	var r := p.length()
	if p.y < 0.0 or r > 41.0: return null
	var h := rad_to_deg(p.angle())
	var u := fposmod(h + 15.0, 30.0) - 15.0
	var af := absf(u) / 180.0 * PI * r
	if r > 40.0 or p.y < 1.0: return 3
	if r > 12.0 and af < 1.6: return -1 if u > 0.0 and h < 90.0 or u < 0.0 and h > 90.0 else 1
	if r > 10.0 and r <= 13.0: return -1 if r > 11.6 else 1
	return GLAS[clampi(int(r / 9.0) + (1 if af < 2.6 and r > 13.0 else 0), 0, 5)]

## Het platte koper op de deur: de brievenbus, een schopplaat en het plaatje van het slot. Een toon, of null = hier niets.
static func _koper(x: int, y: int):
	if x >= 121 and x < 149 and y >= 371 and y < 379:
		if y in [374, 375] and x > 123 and x < 146: return 6 if y == 374 else 4
		return 2 if x == 121 or y == 378 else 0 if x == 148 else -3 if y < 374 else -1
	if x >= 92 and x < 178 and y >= 425 and y < 432: return 3 if y == 431 or x == 92 else -3 if y == 425 else -2 if (x + y) % 23 < 5 else -1
	if x >= 173 and x < 180 and y >= 380 and y < 395: return 2 if x == 173 or y == 394 else 1 if x == 179 else -1
	return null

## De scharnieren links, en rechts het sleutelgat waar licht doorheen komt en een grote ronde knop.
static func _beslag(d: Doek) -> void:
	for y: int in [314, 370, 423]: d.stempel(85, y, ["aabbc", "abbcc", "bbccd", "dddd."], {"a": [R.GOUD, -3], "b": [R.GOUD, -1], "c": [R.GOUD, 1], "d": [R.GOUD, 3]})
	d.vul(Rect2i(92, 371, 88, 61), R.GOUD, _koper)
	d.stempel(175, 385, ["lll", "lll", ".l.", ".l.", ".l."], {"l": GLAS[0]})
	for y in range(362, 382):
		for x in range(166, 188):
			var p := Vector2(x, y) + Vector2(0.5, 0.5) - KNOP
			var r := p.length()
			if r >= 8.2: continue
			d.zet(x, y, R.GOUD, 4 if r > 7.2 else 1 if r > 6.4 else -5 if (p - Vector2(2.0, -2.6)).length() < 1.7 else -3 if (p - Vector2(1.6, -2.0)).length() < 3.6 else -1 if (p - Vector2(0.8, -1.0)).length() < 5.0 else 1)

# ------------------------------------------------------------------ stoep en straat

static func _stoep(d: Doek, schaduw := true) -> void:
	if schaduw: for y in range(ONDER + 10, ONDER + 19): for x in range(56, 206): d.tint(x, y, 1)
	d.vul(Rect2i(62, ONDER, 146, 16), R.STEEN, func(x: int, y: int):
		var j := y - ONDER
		var in_ := maxi(0, 4 - j)
		if x < 62 + in_ or x >= 208 - in_: return null
		if j < 6: return -1 if j > 0 else 0
		return -2 if j == 6 else 4 if j == 15 else 2 if x > 63 else 3)

## De steen onder een pixel van de straat, in perspectief: (nummer in de rij, rij).
static func _tegel(x: int, y: int) -> Vector2i:
	var v := 112.5 / (y + 0.5 - EINDER)
	var rij := int((1.0 - v) / 0.078)
	var u := (x + 0.5 - MIDDEN) * v / 41.0 + (0.5 if rij % 2 else 0.0) + 50.0
	var k := floori(u)
	if u - k < Ruis.punt(k, rij, 7) * 0.34: k -= 1
	return Vector2i(k, rij)

static func _straat(d: Doek) -> void:
	d.vul(Rect2i(0, GROND, BREED, HOOG - GROND), R.VLOER, func(x: int, y: int) -> int:
		var ik := _tegel(x, y)
		if _tegel(x + 1, y) != ik or _tegel(x, y + 1).y != ik.y: return 2
		if y > GROND and _tegel(x, y - 1).y != ik.y: return -1
		return [0, 0, 1, 0, -1][Ruis.heel(ik.x, ik.y, 4) % 5])

# ------------------------------------------------------------------ wat er staat en hangt

## Een deurtje voor de muizen: de grote deur in het klein.
static func _muizendeur(d: Doek) -> void:
	var m := 242.0
	var boog := 426
	for y in range(415, GROND):
		for x in range(231, 253):
			var a := 7.0 - (Vector2(x + 0.5 - m, y + 0.5 - boog).length() if y < boog else absf(x + 0.5 - m))
			if a <= -3.0: continue
			if a <= 1.0: d.zet(x, y, R.STEEN, 4 if a <= -2.0 else 0 if a <= 0.0 else 5)
			elif y < boog - 1 and a > 2.0: d.kleur(x, y, GLAS[4 if a < 3.0 else 2 if y < boog - 3 else 1])
			else: d.zet(x, y, R.DEUR, 3 if x in [241, 242] and y > boog + 1 else 0 if a < 3.0 or y <= boog + 1 or y in [boog + 10, boog + 11] else 1)
	d.stempel(245, 435, ["ab", "bc"], {"a": [R.GOUD, -2], "b": [R.GOUD, 0], "c": [R.GOUD, 3]})
	d.vul(Rect2i(232, GROND - 2, 20, 5), R.STEEN, func(_x: int, y: int) -> int: return -1 if y < GROND else 3)

## Een scheepslamp aan de muur.
static func _lamp(d: Doek) -> void:
	d.stempel(26, 222, ["......iiii......", ".....ijjjji.....", "....ijjjjkki....", "...ijjjjjjkki...", "..ijjjjjjjjkki..", ".iiiiiiiiiiiiii.", "..gggggggggGGG..", "...g........g...", "...g........g...", "...g........g...", "...g........g...", "...g........g...",
		"...g........g...", "...g........g...", "...g........g...", "...g........g...", "..gggggggGGGGG..", "...iiiiiiiiii...", ".....ijjkki.....", "......iiii......"],
		{"i": [R.IJZER, 3], "j": [R.IJZER, 1], "k": [R.IJZER, -1], "g": [R.GOUD, 1], "G": [R.GOUD, 2]})
	for y in range(229, 238):
		for x in range(30, 38):
			var r := Vector2((x + 0.5 - 34.0) / 4.6, (y + 0.5 - 233.5) / 5.2).length()
			d.kleur(x, y, GLAS[0 if r < 0.45 else 1 if r < 0.75 else 2 if r < 0.95 else 3])
	for y in range(229, 238): for x: int in [32, 35]: if absi(y - 233) > 2: d.zet(x, y, R.GOUD, 1)

static func _citroenboom(d: Doek) -> void:
	for y in range(449, 463):
		for x in range(0, 46): if Vector2((x + 0.5 - 21.0) / 23.0, (y + 0.5 - 456.0) / 5.4).length() < 1.0: d.tint(x, y, 1)
	d.vorm(Rect2i(8, 414, 40, 48), R.POT, func(x: int, y: int) -> bool: return y >= 418 and absf(x + 0.5 - 27.0) < 16.0 - (y - 418) * 0.12 and y < 459 - pow(absf(x + 0.5 - 27.0) / 11.0, 2.0) * 3.0,
		func(x: int, y: int) -> int: return (2 if x < 17 else 1 if x < 26 else 0 if x < 34 else -1 if x < 38 else 0) + (1 if y < 421 else 0))
	d.vorm(Rect2i(6, 405, 42, 19), R.POT, func(x: int, y: int) -> bool:
			var u := pow((x + 0.5 - 27.0) / 19.0, 2.0)
			return u < 1.0 and y >= 412 - 4.0 * sqrt(1.0 - u) and y < 418 + 4.0 * sqrt(1.0 - u),
		func(x: int, _y: int) -> int: return 1 if x < 17 else 0 if x < 30 else -1)
	for y in range(409, 416):
		for x in range(9, 45): if Vector2((x + 0.5 - 27.0) / 16.5, (y + 0.5 - 412.0) / 3.0).length() < 1.0: d.zet(x, y, R.POT, 4 if y < 412 else 3)
	for y in range(374, 412):
		var k := 24 + (1 if y < 392 else 0)
		for x in range(k, k + 5): d.zet(x, y, R.POT, 5 if x == k else 4 if x < k + 3 else 2 if (x + y / 5) % 3 else 3)
	Groen.bos(d, [[27, 346, 25, 25], [14, 356, 16, 17], [40, 354, 15, 18], [29, 332, 19, 17], [26, 322, 12, 11]], Groen.BLAD, R.GROEN, {"zaad": 3, "vol": true, "kaal": 0.16})
	for q: Array in [[9, 341], [26, 327], [39, 344], [18, 358], [33, 366], [40, 330], [5, 357]]:
		d.stempel(q[0], q[1], [".kkk..", "kaabk.", "aaabbk", "abbbck", "kbbcck", ".kkkk."], {"a": [R.CITROEN, -2], "b": [R.CITROEN, -1], "c": [R.CITROEN, 1], "k": [R.GROEN, 4]})

## Een bougainville langs de rechterkant, om de plek van het vijfde raampje heen.
static func _klimmer(d: Doek) -> void:
	for y in range(280, GROND + 1):
		var x0 := roundi(263.0 + sin(y * 0.055) * 2.4)
		for x in range(x0, x0 + 4): d.zet(x, y, R.POT, 5 if x == x0 else 3 if x == x0 + 2 else 4)
	for q: Array in [[216, 212, 20, -0.12, 1], [230, 214, 24, 0.05, 2], [249, 280, 32, 0.05, 3], [261, 290, 34, 0.12, 4]]: Groen.rank(d, q[0], q[1], q[2], q[3], q[4])
	var bol := [[274, 116, 30, 25], [252, 121, 19, 14], [236, 124, 10, 8], [270, 160, 17, 28], [258, 192, 24, 17], [236, 201, 20, 15], [221, 208, 13, 10], [254, 220, 23, 20], [266, 250, 17, 26], [254, 272, 13, 17]]
	Groen.bos(d, bol, Groen.BLAD, R.GROEN, {"zaad": 4, "toon": 1, "vol": true})
	Groen.bos(d, bol, Groen.BLOEM, R.BLOEM, {"zaad": 24, "stap": 4.2, "kaal": 0.40, "steil": 2.4, "krimp": 0.08, "hart": [R.CITROEN, -1]})
	for q: Array in [[256, 454], [248, 461], [262, 466], [234, 458], [221, 452], [267, 481], [251, 478]]: d.stempel(q[0], q[1], ["ab", ".b"] if int(q[0]) % 2 else ["ab"], {"a": [R.BLOEM, -1], "b": [R.BLOEM, 1]})      # gevallen

## Een meeuw op de dakrand (alleen op een telefoon te zien).
static func _meeuw(d: Doek) -> void:
	d.stempel(63, DAKRAND - 25, [".....rrr........", "....rwwwr.......", "...rwwwwwr......", "...rwwkwwr......", "ooorwwwwwr......", ".oorwwwwwwrrr...", "...rwwwgggggwr..", "...rwwggGGGGGGr.", "...rswwgGGGGGGkr", "....rswwwggggkkr", ".....rsswwwsrrr.", "......rorrorr...", ".......o..o.....", "......oo.oo....."],
		{"w": [R.STEEN, -3], "s": [R.STEEN, 2], "r": [R.STEEN, 5], "k": [R.IJZER, 4], "g": [R.IJZER, -1], "G": [R.IJZER, 0], "o": [R.CITROEN, 1]})
