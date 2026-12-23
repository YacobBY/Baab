# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De voordeur van het beginscherm: een muur in de vroege ochtend, met een grote blauwe deur waar het licht doorheen piept. Recht van voren, 270 bij 600.
##   Voordeur.bouw()             dicht
##   Voordeur.bouw(0.45)         op een kier        Voordeur.bouw(1.0)     open: een pad, de zee, en de vuurtoren in de eerste zon
##   Voordeur.bouw(0.0, 1.0)     dicht, met meer licht erachter: wissel die twee langzaam af en de deur ademt
## Alle maten zijn kunstpixels van het plaatje; onderdelen/titel.gd zet wat het spel nodig heeft in titel.json.
const Doek := preload("res://beeld1/doek.gd")
const Gevel := preload("res://beeld1/gevel.gd")
const Uitzicht := preload("res://beeld1/uitzicht.gd")
const R := preload("res://beeld1/rijen.gd")
const Ruis := preload("res://kern/ruis.gd")

const MIDDEN := Gevel.MIDDEN
const STRAAL := 54.0                 ## van de boog; de opening is dus 108 breed
const BOOG := 298                    ## hier begint de boog
const TOP := 244
const ONDER := 437                   ## hier begint de stoep
const DAG := 4.0                     ## zo dik is de muur om de deur te zien
const ZON := Vector2(135, 307)       ## het midden van het bovenlicht, een zon die opkomt
const KNOP := Vector2(176.5, 372)
const WACHT := [60, 224, 150, 230]   ## de deur met zijn lijst en de stoep: dit stuk staat op de pagina terwijl het spel laadt

## Hoe diep binnen de opening; onder nul = zoveel erbuiten.
static func diep(x: float, y: float) -> float:
	if y < BOOG: return STRAAL - Vector2(x + 0.5 - MIDDEN, y + 0.5 - BOOG).length()
	return STRAAL - absf(x + 0.5 - MIDDEN)

static func bouw(stand := 0.0, gloed := 0.0) -> Image:
	var d := Doek.new(Gevel.BREED, Gevel.HOOG)
	Gevel.achter(d)
	_lijst(d)
	_dagkant(d)
	if stand > 0.0:
		Uitzicht.teken(d, Rect2i(81, TOP, 108, ONDER - TOP), func(x: int, y: int) -> bool: return diep(x, y) > DAG)
		_blad_open(d, stand)
	else: _blad(d, gloed)
	Gevel.voor(d)
	_stoep(d)
	return d.klaar(func(x: int, y: int) -> float: return _licht(x, y, stand, gloed))

## Alleen de dichte deur met zijn lijst en de stoep, de rest doorzichtig: precies het stuk WACHT van het grote plaatje.
static func los() -> Image:
	var d := Doek.new(Gevel.BREED, Gevel.HOOG)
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
	var l := 2.3 + 2.5 * maxf(0.0, (y - 96) / 380.0) + 0.9 * (1.0 - x / 270.0) * clampf((Gevel.GROND - y) / 140.0, 0.0, 1.0)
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

# ------------------------------------------------------------------ om de deur heen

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
			if q is Color: d.kleur(x, y, q if gloed <= 0.0 else R.GLAS[maxi(0, R.GLAS.find(q) - 1)])
			elif q != null: d.zet(x, y, R.DEUR, q)
	_beslag(d)
	# het licht erachter piept langs de rechterkant en onderlangs
	for y in range(BOOG + 6, ONDER): d.kleur(184, y, R.GLAS[(1 if y > BOOG + 40 else 2 if y > BOOG + 20 else 4) - int(gloed > 0.0)])
	for x in range(86, 185): d.kleur(x, ONDER - 1, R.GLAS[0 if absi(x - 135) < 30 else 1 if absi(x - 135) < 42 else 2])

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
				var vy := Gevel.EINDER + (y + 0.5 - Gevel.EINDER) * (1.0 + u * s)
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
			if glas * 2 > n: d.kleur(x, y, R.GLAS[1])
			elif koper * 2 > n: d.zet(x, y, R.GOUD, roundi(glans / koper) + 1)
			else: d.zet(x, y, R.DEUR, roundi(som / (n - glas - koper)) + (2 if glas > 0 else 1))
	# de knop steekt uit
	var t := 1.0 + (KNOP.x - 85.0) * s
	var k := Vector2((85.0 + (KNOP.x - 85.0) * (c + MIDDEN * s)) / t, Gevel.EINDER + (KNOP.y - Gevel.EINDER) / t)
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
	return R.GLAS[clampi(int(r / 9.0) + (1 if af < 2.6 and r > 13.0 else 0), 0, 5)]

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
	d.stempel(175, 385, ["lll", "lll", ".l.", ".l.", ".l."], {"l": R.GLAS[0]})
	for y in range(362, 382):
		for x in range(166, 188):
			var p := Vector2(x, y) + Vector2(0.5, 0.5) - KNOP
			var r := p.length()
			if r >= 8.2: continue
			d.zet(x, y, R.GOUD, 4 if r > 7.2 else 1 if r > 6.4 else -5 if (p - Vector2(2.0, -2.6)).length() < 1.7 else -3 if (p - Vector2(1.6, -2.0)).length() < 3.6 else -1 if (p - Vector2(0.8, -1.0)).length() < 5.0 else 1)

# ------------------------------------------------------------------ de stoep

static func _stoep(d: Doek, schaduw := true) -> void:
	if schaduw: for y in range(ONDER + 10, ONDER + 19): for x in range(56, 206): d.tint(x, y, 1)
	d.vul(Rect2i(62, ONDER, 146, 16), R.STEEN, func(x: int, y: int):
		var j := y - ONDER
		var in_ := maxi(0, 4 - j)
		if x < 62 + in_ or x >= 208 - in_: return null
		if j < 6: return -1 if j > 0 else 0
		return -2 if j == 6 else 4 if j == 15 else 2 if x > 63 else 3)
