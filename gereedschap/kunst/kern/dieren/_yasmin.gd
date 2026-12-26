# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## Yasmin, de eend, van dichtbij in haar plas: dat is Jaa. Haar snavel en haar kop zijn het bochtje bovenin, haar hals gaat eronder terug, en haar borst, haar buik en haar staartje zijn de
## diepe kom. Halverwege haar buik ligt het water. Daaronder kijk je erin: twee poten, en aan elke poot een jojo van Yara, waar de twee lichtjes van Jaa horen.
## Gemaakt met dezelfde ronde vormen als de andere dieren, in een vlak dat recht naar wie kijkt staat. Hoe ze er klein uitziet staat in beeld1/eend.gd.
##   Yasmin.maak(false)    [plaatje, dx, dy]; true = de jojo's gloeien. (0, 0) is het punt midden tussen de jojo's, onderaan
##   Yasmin.punten()       waar de letter ligt, vanaf (0, 0): voor <plek>.json, en voor de proef die Jaa eroverheen legt
const Zet := preload("res://kern/dieren/_zet.gd")
const Yara := preload("res://kern/dieren/yara.gd")

## De lijn die het kind schrijft (spel/kern/letters.json, jaa_los: x naar rechts, y omhoog, in letterhonderdsten).
const JAA := [[163, 97], [132, 82], [100, 57], [104, 30], [145, 18], [137, -3], [95, -18], [65, -22], [27, -15], [15, 19], [27, 51]]
const PUNTJES := [[93, -66], [43, -66]]
const S := 0.70                          ## kunstpixels per letterhonderdste
const DIK := 10.5                        ## halve dikte van de letter met ogen (ui/letterfiguur.gd)
const JOJO := 12                         ## straal van een jojo, in kunstpixels

const RECHTS := Vector3(0.70711, 0.0, -0.70711)          ## over het beeld naar rechts ...
const OP := Vector3(-0.40825, 0.81650, -0.40825)         ## ... omhoog ...
const NAAR := Vector3(0.57735, 0.57735, 0.57735)         ## ... en naar wie kijkt
const VER := Vector3(0, 90, 0)                           ## alles een eind boven de vloer: daaronder tekent dier_rond.gd niets

const GEEL := Color("#FFD84F")           ## haar kop, haar hals, haar buik en haar staartje: samen de letter
const DONS := Color("#FFE98F")           ## een lichte rand dons langs haar borst
const VLEUGEL := Color("#F4B43C")        ## haar rug en haar vleugel liggen in de kom: donkerder, zodat je de kom ziet
const SNAVEL := Color("#F58A35")
const POOT := Color("#EE8033")
const WANG := Color("#FFB18A")
const GOUD := {"d": Color("#D98F2B"), "b": Color("#FFD35A"), "l": Color("#FFF0A8"), "w": Color("#FFFFFF")}
const WATER := [Color("#D9F3F6"), Color("#9FDBE6"), Color("#6FBFD8"), Color("#4C9FC6"), Color("#3A7FAF")]

const LIJN := -6.0                       ## zo hoog ligt het water, in letterhonderdsten
const PLAS := Vector2(84, 98)            ## het midden, en half zo breed als de plas daar is
const DIEP := 88.0                       ## zo diep kijk je erin

func _init() -> void: groot = 1.0
func houding(_naam: String) -> Dictionary: return Gasten.pose_van("rust")

## Een punt van de letter; `d` = zoveel dichterbij.
func _q(x: float, y: float, d := 0.0) -> Vector3: return VER + RECHTS * (x * S / (SX * sqrt(2.0))) + OP * (y * S / (SY * sqrt(6.0))) + NAAR * d
func _r(r: float) -> float: return r * S / (SX * sqrt(2.0))

## Een vloeiende buis door de punten [x, y, straal, dichterbij].
func _buis(pt: Array, k: Color, g: String, vloei := 0.5) -> void:
	var n := pt.size() - 1
	var vorig: Array = pt[0]
	for i in n * 4:
		var t := (i + 1) / 4.0
		var a := mini(int(t), n - 1)
		var u := t - a
		var w: Array = []
		for j in 4: w.append(cubic_interpolate(pt[a][j], pt[a + 1][j], pt[maxi(a - 1, 0)][j], pt[mini(a + 2, n)][j], u))
		_staf(_q(vorig[0], vorig[1], vorig[3]), _q(w[0], w[1], w[3]), _r(vorig[2]), _r(w[2]), k, g, vloei)
		vorig = w

func model() -> void:
	_T = Transform3D.IDENTITY
	# haar rug, achter de vleugel: die vult de kom maar half
	_buis([[128, 4, 16, -4], [96, -2, 20, -4], [62, -2, 20, -4], [36, 6, 14, -4]], VLEUGEL, "rug", 3.0)
	# van haar hals, om haar borst en langs haar buik, tot het puntje van haar staart: de letter
	_buis([[112, 62, 19, 0], [105, 44, 15.5, 0], [112, 28, 14.5, 0], [139, 15, 17.5, 0], [133, -7, 18, 0], [97, -18, 15.5, 0], [64, -21, 15, 0], [31, -14, 15.5, 0], [15, 10, 14, 0], [18, 32, 12.5, 0], [24, 50, 10, 0], [32, 64, 4.5, 0], [40, 70, 2, 0]], GEEL, "lijf", 3.0)
	_buis([[16, 36, 9, -1], [12, 54, 6, -1], [13, 65, 2, -1]], GEEL, "pluim", 2.0)      # nog een veertje: zo is het een staart
	# de vleugel, met twee slagen veren die naar haar staart wijzen
	_buis([[112, 4, 11, 5], [90, 2, 14, 6], [66, 5, 11.5, 6], [44, 16, 4, 5]], VLEUGEL, "vleugel", 2.0)
	_buis([[100, -1, 7, 8], [80, -2, 9, 9], [58, 4, 3, 8]], VLEUGEL.lerp(DONS, 0.4), "veer", 2.0)
	# haar kop, met een platte snavel, schuin omhoog en een beetje open: ze roept iets
	_buis([[118, 74, 28, 3], [119, 75, 28, 3]], GEEL, "wang", 3.0)
	_buis([[138, 84, 13.5, 5], [152, 89, 10.5, 5], [165, 97, 9.5, 5], [174, 104, 7.5, 5]], SNAVEL, "snavel", 3.0)
	_buis([[140, 73, 7, 3], [153, 75, 6, 3], [164, 79, 3.5, 3]], SNAVEL.darkened(0.12), "onder", 2.0)
	# een kuifje
	_buis([[110, 98, 7, 0], [101, 107, 4.5, 0], [92, 110, 1.5, 0]], GEEL, "kuif", 1.0)
	_buis([[114, 99, 6, -1], [110, 110, 3.5, -1], [104, 117, 1.2, -1]], GEEL, "kuif", 1.0)
	Zet.zonder_kop(self)

func _gezicht(_img: Image, _z: Dictionary, _o: Vector2i, _spiegel: bool) -> void: pass

# ------------------------------------------------------------------ op het vel

static func _letter(q: Array) -> Vector2: return Vector2(q[0], -q[1]) * S
static func _nul() -> Vector2: return _letter([(PUNTJES[0][0] + PUNTJES[1][0]) / 2.0, PUNTJES[0][1]]) + Vector2(0, JOJO + 1)

static func maak(gloeit: bool) -> Array:
	var h := new()
	h.C = {"b": GEEL, "l": DONS, "d": GEEL, "e": WANG}
	h.geg = {"kleuren": h.C}
	h._bouw("rust")
	var pl: Art.Plaat = h._teken(h._kijk(0), 0, false)
	var o: Vector3 = h._naar(h._q(0, 0), 0)
	var uit := Rect2i(-120, -175, 240, 200)
	var img := Image.create_empty(uit.size.x, uit.size.y, false, Image.FORMAT_RGBA8)
	var nul := _nul()
	var px := func(q: Array) -> Vector2i: return Vector2i((_letter(q) - nul).round()) - uit.position
	for q: Array in PUNTJES: _poot(img, px.call(q), px.call([q[0], -24]))
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i((Vector2(pl.dx, pl.dy) - Vector2(o.x, o.y) - nul).round()) - uit.position)
	_warm(img)
	_oog(img, px.call([124, 82]))
	_blos(img, px.call([121, 63]))
	_neusgat(img, px.call([152, 95]))
	_water(img, px.call([PLAS.x, LIJN]))
	for q: Array in PUNTJES: _jojo(img, px.call(q), gloeit)
	return [img, uit.position.x, uit.position.y]

## Geel in de schaduw wordt groen. Bij een eend is het daar warm, naar oranje toe.
const SCHADUW := Color("#E8973A")
static func _warm(img: Image) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.95 or absf(c.h - GEEL.h) > 0.045 or c.v < 0.62: continue
			var donker := clampf((GEEL.v - c.v) * 2.6, 0.0, 1.0)
			if donker > 0.02: img.set_pixel(x, y, (GEEL if c.h > 0.118 else VLEUGEL).lerp(SCHADUW if c.h > 0.118 else SCHADUW.darkened(0.14), donker * 0.85))

const OOG := ["..zz..", ".zzzz.", "zwwzzz", "zwwzzz", "zzzzzz", "zzzzwz", ".zzzz.", "..zz.."]
static func _oog(img: Image, m: Vector2i) -> void:
	for j in OOG.size(): for i in 6: if OOG[j][i] != ".": img.set_pixelv(m + Vector2i(i - 3, j - 4), Color.WHITE if OOG[j][i] == "w" else Color("#4A2F38"))
static func _blos(img: Image, m: Vector2i) -> void:
	for y in range(-2, 3): for x in range(-4, 5): if x * x / 16.0 + y * y / 5.0 <= 1.0: img.set_pixelv(m + Vector2i(x, y), WANG)
static func _neusgat(img: Image, m: Vector2i) -> void: for i in 2: img.set_pixelv(m + Vector2i(i, 0), SNAVEL.darkened(0.4))

## Een poot recht omlaag, en een plat voetje met drie tenen dat de jojo vasthoudt.
static func _poot(img: Image, m: Vector2i, van: Vector2i) -> void:
	var donker := POOT.darkened(0.42)
	var voet := m.y - JOJO - 5
	for y in range(van.y, voet + 1): for x in range(-3, 4): img.set_pixel(m.x + x, y, donker if absi(x) == 3 else POOT.lightened(0.22) if x == 1 else POOT)
	for y in range(voet - 2, m.y - JOJO + 3):
		var half := 5 + (y - voet + 2) * 2
		half = mini(half, 14)
		for x in range(-half, half + 1):
			var teen := y > m.y - JOJO and absi(posmod(x + 5, 10) - 5) == 5
			if teen: continue
			img.set_pixel(m.x + x, y, donker if absi(x) >= half - 0 or y == m.y - JOJO + 2 else POOT.lightened(0.22) if x > 3 else POOT)

## De plas: vanboven een ovaal, en daaronder kijk je in het water. Wat erin zit krijgt de kleur van het water, en blijft goed te zien.
static func _water(img: Image, m: Vector2i) -> void:
	var half := PLAS.y * S
	var diep := DIEP * S
	for y in range(-9, int(diep) + 2):
		for x in range(-int(half) - 1, int(half) + 2):
			var p := m + Vector2i(x, y)
			if not Rect2i(Vector2i.ZERO, img.get_size()).has_point(p): continue
			var u := x / half
			var boven := sqrt(maxf(0.0, 1.0 - u * u)) * 7.0              # de rand van het ovaal op deze x
			var onder := diep * pow(maxf(0.0, 1.0 - pow(absf(u), 2.6)), 0.55)
			if absf(u) > 1.0 or y < -boven or y > maxf(onder, boven): continue
			var was := img.get_pixelv(p)
			var lijf := was.a > 0.5
			var golf := boven * 0.55 + sin(x * 0.42) * 0.8               # hier raakt het water haar buik
			if y < golf:
				if lijf: continue
				var rand := y < -boven + 1.2
				img.set_pixelv(p, WATER[0] if rand else WATER[1] if posmod(x * 2 + y * 9, 23) > 5 or absi(y) > 4 else WATER[0])
				continue
			if y < golf + 1.6: img.set_pixelv(p, WATER[0])
			elif lijf: img.set_pixelv(p, was.lerp(WATER[1], 0.26 if was.h > 0.09 else 0.12))
			else:
				var rand := y > onder - 1.4 or absf(u) > 0.985
				var d := y / diep
				var k: Color = WATER[4] if rand else WATER[2] if d < 0.30 else WATER[2].lerp(WATER[3], 0.5) if d < 0.62 else WATER[3]
				if not rand and u < -0.1 and absf(u + 0.86 - d * 0.5) < 0.035 and d < 0.6: k = WATER[1]
				img.set_pixelv(p, Color(k, 1.0 if rand else 0.86))

## Een jojo, recht van voren. Gloeit hij, dan is hij van goud, met een zachte krans eromheen.
static func _jojo(img: Image, m: Vector2i, gloeit: bool) -> void:
	var kl: Dictionary = GOUD if gloeit else Yara.JOJO
	if gloeit:
		for y in range(-JOJO - 9, JOJO + 10):
			for x in range(-JOJO - 9, JOJO + 10):
				var af := Vector2(x, y).length() - JOJO
				var p := m + Vector2i(x, y)
				if af < 0.0 or af > 8.5 or not Rect2i(Vector2i.ZERO, img.get_size()).has_point(p): continue
				var sterk := 0.55 if af < 3.0 else 0.32 if af < 6.0 else 0.14
				var was := img.get_pixelv(p)
				img.set_pixelv(p, Color(was.lerp(Color("#FFE38A"), sterk), was.a) if was.a > 0.5 else Color(Color("#FFE38A"), sterk))
	for y in range(-JOJO, JOJO + 1):
		for x in range(-JOJO, JOJO + 1):
			var r := Vector2(x, y).length()
			if r > JOJO + 0.3: continue
			var licht := (x - y) / float(JOJO)
			var k: Color = kl["d"] if r > JOJO - 1.2 or absf(r - 7.0) < 0.5 else kl["b"] if r > 7.0 else kl["l"] if r > 3.2 else kl["w"]
			if r <= JOJO - 1.2 and r > 7.5: k = k.lerp(Color.WHITE, 0.30) if licht > 0.75 else k.lerp(kl["d"], 0.30) if licht < -0.75 else k
			img.set_pixel(m.x + x, m.y + y, k)

## Waar de letter ligt, vanaf (0, 0) van de plaat: `vak` = [x, y, breed, hoog], waar Jaa met zijn twee lichtjes precies overheen past (tel er in <plek>.json `eend.wie` bij op);
## `jojos` = het midden van elke jojo; `nul` en `schaal`: van letterhonderdsten naar kunstpixels.
static func punten() -> Dictionary:
	var om := Rect2(_letter(JAA[0]), Vector2.ZERO)
	for q: Array in JAA: om = om.expand(_letter(q))
	om = om.grow(DIK * S)
	for q: Array in PUNTJES: om = om.merge(Rect2(_letter(q), Vector2.ZERO).grow(DIK * S + 2.0))
	om = Rect2(om.position - _nul(), om.size).grow(2.0)
	return {"vak": [roundi(om.position.x), roundi(om.position.y), roundi(om.size.x), roundi(om.size.y)], "schaal": S, "nul": [-_nul().x, -_nul().y], "jojos": PUNTJES.map(func(q: Array) -> Array: return [roundi(_letter(q).x - _nul().x), roundi(_letter(q).y - _nul().y)])}
