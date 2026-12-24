# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Voor verhaal 2: wat er in de tas zit en over het beeld heen komt, en twee dingen die op meer dan een plek staan. Recht van voren getekend, met het licht van rechts.
##   Tuinspul.maak("tas/koffer")               wat in spel/beeld/spul2 komt: een regel in MATEN, en een functie die zo heet (een / wordt een _)
##   Tuinspul.karretje()                       het karretje van de toeter. Voetpunt: midden onder, waar de wielen de grond raken
##   Tuinspul.KAR_TOETER   KAR_LEI             waar het voetpunt van de toeter en van het leitje (plekken/dak/spullen.gd) komt, vanaf het voetpunt van het karretje. De toeter staat in de bak:
##                                             teken hem dus voor het karretje; het leitje hangt ervoor
##   Tuinspul.kleintje({"beeld": "krul1"})     het kleintje van Waaw: "0" en "1" kruipt hij (naar links), "krul0" is hij half opgekruld en "krul1" is hij een oe-krul. Voetpunt: midden onder
## Wat er achter het natte raam van de kas staat (ruit/...) heeft (0, 0) in het midden. De voorste rand van het theeblad loopt precies langs de lijn van Taa (spel/kern/letters.json): wie de
## letter veegt, veegt het blad tevoorschijn. De twee glazen horen met hun voeten op rij -5.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")
const Ruis := preload("res://kern/ruis.gd")
const R := preload("res://plekken/dak/rijen.gd")
const T := preload("res://beeld1/rijen.gd")
const Dakspul := preload("res://beeld1/dakspul.gd")
const Spullen := preload("res://beeld1/spullen.gd")

const MATEN := {
	"tas/koffer": [28, 28], "tas/pakje": [28, 28], "tas/briefje_waaw": [28, 28], "briefje_waaw": [92, 68],
	"ruit/theeblad": [270, 270], "ruit/kas": [270, 270], "ruit/glas": [60, 80], "ruit/poot": [156, 84],
	"bes": [14, 18], "druppel#0": [10, 14], "druppel#1": [12, 11],
}
const MIDDEN := {"ruit/poot": [124, 40], "bes": [7, 10]}      ## waar (0, 0) ligt; anders het midden. Bij de poot is dat het midden van het glas dat hij pakt
const DICHT := ["ruit/theeblad", "ruit/kas"]      ## zonder rand eromheen
const KAR_TOETER := Vector2i(4, -17)
const KAR_LEI := Vector2i(-20, -6)

const MOERBEI: Array = [Color("#F0C6E4"), Color("#C98BC4"), Color("#9C5FA6"), Color("#7A4790"), Color("#5F387A"), Color("#4B2E65"), Color("#3C2752"), Color("#302143")]      ## dezelfde bessen als aan de tak op de heuvel ...
const WORM: Array = [Color("#FDFCD8"), Color("#F1F4B4"), Color("#DCE88F"), Color("#BFD473"), Color("#9CB963"), Color("#7B9A59")]      ## ... en dezelfde worm: dit is zijn kleine broertje
const OOG := Color("#3D2A38")
const GOUD: Array = [Color("#FFF6C4"), Color("#FFE07A"), Color("#F7B93C"), Color("#DB8E2C"), Color("#A9652B")]      ## een letter die wakker is, op papier
const PAKPAPIER: Array = [Color("#F0D3A6"), Color("#E0BA88"), Color("#CB9F6E"), Color("#AF8259"), Color("#8E6649"), Color("#6E4D3B")]
const KOFFER: Array = [Color("#E2AE7C"), Color("#CB8F60"), Color("#AF744C"), Color("#90593E"), Color("#714335"), Color("#55322C")]

static func maak(naam: String) -> Image:
	var m: Array = MATEN[naam]
	var t := Penseel.new(m[0], m[1])
	var q := naam.split("#")
	var f := q[0].replace("/", "_")
	var hier = load("res://beeld1/tuinspul.gd")
	if q.size() > 1: hier.call(f, t, int(q[1]))
	else: hier.call(f, t)
	var img := t.klaar(not naam in DICHT)
	if naam == "ruit/glas": _damp(img)
	return img

# ------------------------------------------------------------------ in de tas

## De koffer van de zusjes: bruin leer, met een geel en een blauw lint eromheen, elk met een strikje.
static func tas_koffer(t: Penseel) -> void:
	t.ring(14, 8.6, 5.4, 5.0, 2.2, KOFFER, {"toon": 4, "van": 180, "tot": 360})
	t.bk(1.4, 8.4, 26.6, 25.4, KOFFER, {"toon": 2, "rond": 3.0})
	t.bk(1.4, 14.6, 26.6, 25.4, KOFFER, {"toon": 3, "rond": 3.0, "op": true})
	t.st([[2.4, 14.4], [25.6, 14.4]], 1.0, [KOFFER[5]], {"op": true, "glad": true})
	for q: Array in [[1.4, 8.4], [23.0, 8.4], [1.4, 21.8], [23.0, 21.8]]: t.bk(q[0], q[1], q[0] + 3.6, q[1] + 3.6, KOFFER, {"toon": 1, "rond": 1.6, "op": true, "glad": true})      # leren hoekjes
	for q: Array in [[8.0, Palet.GEEL, 2], [20.0, Palet.BLAUW, 3]]:
		t.bk(q[0] - 1.5, 8.6, q[0] + 1.5, 25.2, q[1], {"toon": q[2], "op": true, "glad": true})
		t.bk(q[0] + 0.5, 8.6, q[0] + 1.5, 25.2, q[1], {"toon": q[2] - 1, "op": true, "glad": true, "lijn": false})
		t.vh([[q[0], 15.4], [q[0] - 4.2, 12.6], [q[0] - 4.2, 18.4]], q[1], {"toon": q[2], "glad": true})
		t.vh([[q[0], 15.4], [q[0] + 4.2, 12.6], [q[0] + 4.2, 18.4]], q[1], {"toon": q[2] - 1, "glad": true})
		t.bk(q[0] - 1.2, 14.0, q[0] + 1.2, 17.0, q[1], {"toon": q[2] + 1, "glad": true})
	t.bk(12.6, 13.2, 15.4, 16.8, Palet.GEEL, {"toon": 3, "rond": 0.6})

## Het pakje van Baba: bruin papier, en een touwtje met een strik.
static func tas_pakje(t: Penseel) -> void:
	t.vh([[3.0, 10.6], [7.0, 6.4], [25.4, 6.4], [22.6, 10.6]], PAKPAPIER, {"toon": 0, "glad": true})
	t.vh([[22.6, 10.6], [25.4, 6.4], [25.4, 21.0], [22.6, 25.2]], PAKPAPIER, {"toon": 1, "glad": true})
	t.bk(3.0, 10.6, 22.8, 25.4, PAKPAPIER, {"toon": 2})
	t.vh([[3.0, 25.4], [3.0, 19.0], [9.0, 25.4]], PAKPAPIER, {"toon": 3, "op": true, "glad": true})      # een vouw in het papier
	t.st([[3.8, 19.6], [8.6, 24.8]], 0.9, [PAKPAPIER[4]], {"op": true, "glad": true})
	var touw := [Color("#FFF8E6"), Color("#F3E2C4"), Color("#D3B893"), Color("#A5876B")]
	t.st([[12.8, 10.8], [12.8, 25.2]], 1.7, touw, {"toon": 1, "op": true, "glad": true})
	t.st([[3.2, 17.4], [22.6, 17.4], [25.2, 13.6]], 1.7, touw, {"toon": 1, "op": true, "glad": true})
	t.st([[12.8, 10.6], [16.2, 6.6]], 1.7, touw, {"toon": 0, "op": true, "glad": true})
	t.ring(9.6, 5.8, 4.0, 3.0, 1.5, touw, {"toon": 1, "hoek": 24, "glad": true})
	t.ring(18.4, 5.4, 4.0, 3.0, 1.5, touw, {"toon": 0, "hoek": -24, "glad": true})
	t.st([[13.8, 8.0], [10.8, 13.0]], 1.4, touw, {"toon": 1, "glad": true})
	t.st([[14.6, 8.0], [18.0, 12.4]], 1.4, touw, {"toon": 1, "glad": true})
	t.ov(14.2, 7.6, 1.8, 1.6, touw, {"toon": 2, "glad": true})

## Het briefje uit de toren, met de middelste letter wakker. Die kwam aan toen het kind hem in de lucht schreef.
static func tas_briefje_waaw(t: Penseel) -> void:
	Spullen.tas_briefje(t)
	for j in Spullen.INKT_KLEIN.size():
		for i in range(5, 10): if Spullen.INKT_KLEIN[j][i] == "#" and j >= 2:
			for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: if t._haal(4 + i + q.x, 9 + j + q.y) != null and t._haal(4 + i + q.x, 9 + j + q.y) != Spullen.INKT_DOF: t._stip(4 + i + q.x, 9 + j + q.y, GOUD[1])
	for j in Spullen.INKT_KLEIN.size(): for i in range(5, 10): if Spullen.INKT_KLEIN[j][i] == "#" and j >= 2: t._stip(4 + i, 9 + j, GOUD[3])

## Hetzelfde van dichtbij.
static func briefje_waaw(t: Penseel) -> void:
	Dakspul.briefje(t)
	var l: Array = Dakspul.LIJNEN[2].map(func(q: Array) -> Array: return [13.0 + q[0] * 0.37, 21.0 + q[1] * 0.37])
	t.slinger(l, 9.0, [Color("#FFF3BE")], {"lijn": false, "glad": true, "op": true})
	t.slinger(l, 6.0, [Color("#FFE27F")], {"lijn": false, "glad": true, "op": true})
	for i in [0, 1]: t.slinger(Dakspul.LIJNEN[i].map(func(q: Array) -> Array: return [13.0 + q[0] * 0.37, 21.0 + q[1] * 0.37]), 3.6, Dakspul.DOF, {"toon": 1, "lijn": false})      # zijn buurman slaapt nog
	t.slinger(l, 4.4, GOUD, {"toon": 2})
	t.slinger(l.map(func(q: Array) -> Array: return [q[0] + 0.5, q[1] - 0.7]), 1.2, [GOUD[0]], {"op": true, "glad": true})

# ------------------------------------------------------------------ klein spul

## Een losse moerbei: een trosje bolletjes. Dezelfde als aan de tak op de heuvel.
static func bes(t: Penseel) -> void:
	var m := Vector2(7, 10)
	var half := Vector2(4.4, 5.6)
	t.st([[m.x, m.y - half.y - 3.4], [m.x, m.y - half.y + 1.0]], 1.0, Palet.LOOF, {"toon": 5, "glad": true})
	t.ov(m.x, m.y, half.x, half.y, MOERBEI, {"toon": 5, "glad": true})
	for j in 5:
		for i in 4:
			var q := m - half + Vector2((i + (0.5 if j % 2 else 0.0)) * 3.0, j * 2.76)
			var u := (q - m) / half
			if u.length() > 1.0: continue
			var licht := u.dot(Vector2(0.55, -0.62)) + (Ruis.punt(i, j, 5) - 0.5) * 0.25
			var k := clampi(roundi(3.0 - licht * 2.4), 1, 6)
			for r: Array in [[0, 0, 0], [1, 0, 0], [0, 1, 1], [1, 1, 1]]: if t._haal(floori(q.x) + r[0], floori(q.y) + r[1]) != null: t._stip(floori(q.x) + r[0], floori(q.y) + r[1], MOERBEI[mini(7, k + r[2])])
			if licht > 0.3 and t._haal(floori(q.x) + 1, floori(q.y)) != null: t._stip(floori(q.x) + 1, floori(q.y), MOERBEI[maxi(0, k - 2)])

## 0: een druppel die valt, of langs het glas loopt. 1: een ronde druppel die op het glas blijft zitten.
static func druppel(t: Penseel, k: int) -> void:
	if k == 0:
		t.vh([[5.2, 0.6], [6.6, 4.0], [8.8, 7.6], [8.8, 10.4], [7.0, 12.8], [3.4, 12.8], [1.4, 10.4], [1.4, 7.6], [3.8, 4.0]], Palet.WATER, {"toon": 2, "bol": true})
		t.st([[6.8, 7.6], [6.8, 9.2]], 1.3, [Color("#FFFFFF")], {"op": true, "glad": true})
	else:
		t.ov(6, 5.6, 5.2, 4.8, Palet.WATER, {"toon": 2, "bol": true})
		t.st([[7.6, 3.4], [8.6, 4.4]], 1.3, [Color("#FFFFFF")], {"op": true, "glad": true})
		t.stip([[3, 8]], Palet.WATER[0])

# ------------------------------------------------------------------ het karretje, en het kleintje

## Een houten karretje met twee blauwe wielen: twee planken hoog, 62 breed.
static func karretje(_p := {}) -> Art.Plaat:
	var t := Penseel.new(68, 34)
	var o := Vector2(34, 32)                                 # het voetpunt
	t.bk(o.x - 26, o.y - 10, o.x + 28, o.y - 7, R.HOUT, {"toon": 6, "glad": true})
	t.bk(o.x - 30, o.y - 20, o.x + 31, o.y - 9.4, R.HOUT, {"toon": 4, "rond": 1.0})
	for q: Array in [[-19.4, 3, -15.2], [-14.6, 4, -10.4]]: t.bk(o.x - 29.4, o.y + q[0], o.x + 30.4, o.y + q[2], R.HOUT, {"toon": q[1], "op": true, "glad": true})
	t.st([[o.x - 29.6, o.y - 14.9], [o.x + 30.6, o.y - 14.9]], 1.0, [R.HOUT[7]], {"op": true, "glad": true})      # de kier tussen de planken
	t.st([[o.x - 28.6, o.y - 19.2], [o.x + 30.2, o.y - 19.2]], 1.0, [R.HOUT[1]], {"op": true, "glad": true})
	t.verf(Rect2i(0, 0, 68, 34), func(x: int, y: int, c: Color) -> Color:
		var i := R.HOUT.find(c)
		return R.HOUT[mini(i + 1, 9)] if i in [3, 4] and Ruis.punt((x + y * 7) / 6, y, 11) < 0.2 else c)
	for x: float in [-27.0, 0.0, 27.6]:                      # drie staanders met een spijker
		t.bk(o.x + x - 2, o.y - 21, o.x + x + 2, o.y - 9, R.HOUT, {"toon": 3})
		t.stip([[int(o.x + x), int(o.y) - 17], [int(o.x + x), int(o.y) - 12]], R.HOUT[7])
	for x: float in [-18.0, 20.0]:                           # wielen met spaken
		var m := o + Vector2(x, -8.0)
		t.ov(m.x, m.y, 8.4, 8.4, T.DEUR, {"toon": 4})
		t.ov(m.x, m.y, 6.0, 6.0, [R.HOUT[7]], {"lijn": false, "glad": true})
		for h in 3: t.st([[m.x - cos(h * PI / 3.0 + 0.26) * 6.2, m.y - sin(h * PI / 3.0 + 0.26) * 6.2], [m.x + cos(h * PI / 3.0 + 0.26) * 6.2, m.y + sin(h * PI / 3.0 + 0.26) * 6.2]], 1.7, T.DEUR, {"toon": 3, "lijn": false, "glad": true})
		t.ov(m.x, m.y, 2.4, 2.4, T.GOUD, {"toon": 3})
		t.ring(m.x, m.y, 8.2, 8.2, 1.2, [T.DEUR[2]], {"van": -80, "tot": 20, "op": true, "glad": true})
	return Art.Plaat.new(t.klaar(), -int(o.x), -int(o.y))

## Het kleintje van Waaw. Een dikke kop met twee oogjes, een rond lijf met ringen, en een puntig staartje; het kijkt naar links.
static func kleintje(p := {}) -> Art.Plaat:
	var b: String = str(p.get("beeld", "0"))
	var t := Penseel.new(20, 18)
	var kop := {"0": Vector2(4.8, 12.4), "1": Vector2(5.6, 12.4), "krul0": Vector2(6.8, 9.0), "krul1": Vector2(11.6, 6.0)}[b] as Vector2
	var lijf: Array = {
		"0": [[8, 14.4], [11, 14.8], [14, 14.6], [18.4, 15.4]], "1": [[8, 14], [10.4, 10.0], [13.4, 10.0], [15.6, 15.2]],
		"krul0": [[8, 13], [11, 15.4], [15, 14.4], [16.6, 10.4]], "krul1": [[14.4, 9.6], [12.8, 12.6], [8.6, 14.8], [2.6, 15.4]]}[b]
	var c := Curve2D.new()
	for i in lijf.size():
		var a := Vector2(lijf[maxi(0, i - 1)][0], lijf[maxi(0, i - 1)][1])
		var e := Vector2(lijf[mini(lijf.size() - 1, i + 1)][0], lijf[mini(lijf.size() - 1, i + 1)][1])
		c.add_point(Vector2(lijf[i][0], lijf[i][1]), (a - e) / 6.0, (e - a) / 6.0)
	var lang := c.get_baked_length()
	for i in 24:                                             # van zijn kop naar zijn staart: steeds dunner, met af en toe een ring
		var q := c.sample_baked(lang * i / 23.0)
		t.ov(q.x, q.y, lerpf(2.7, 1.3, i / 23.0), lerpf(2.6, 1.3, i / 23.0), WORM, {"toon": 3 if i % 6 == 4 else 2, "lijn": false, "glad": true})
	t.verf(Rect2i(0, 0, 20, 18), func(x: int, y: int, k: Color) -> Color:      # licht van boven, en een donkere buik
		var i := WORM.find(k)
		return WORM[4 if t._haal(x, y + 1) == null else maxi(1, i - 1) if t._haal(x, y - 1) == null else i])
	t.ov(kop.x, kop.y, 4.3, 4.2, WORM, {"toon": 2, "bol": true})
	for x: float in [-2.4, 1.2]:                             # oogjes met een lichtje erin
		t.stip([[floori(kop.x + x), floori(kop.y)], [floori(kop.x + x), floori(kop.y) - 1]], OOG)
	t.stip([[floori(kop.x - 0.6), floori(kop.y) + 2]], Palet.ROZE[4])
	return Art.Plaat.new(t.klaar(), -10, -17)

# ------------------------------------------------------------------ achter het raam van de kas

const RUIT: Array = [Color("#F6FDF6"), Color("#E3F5EA"), Color("#CDEBDF"), Color("#B4DDD3"), Color("#9ACBC5"), Color("#82B6B4")]
const LIJST: Array = [Color("#FFFEF6"), Color("#F3F3E8"), Color("#DFE3DB"), Color("#C4CCC9"), Color("#A5B0B4")]
const VACHT: Array = [Color("#FFFDF8"), Color("#F1ECEE"), Color("#DAD3DD"), Color("#BCB2C6")]
const NEUS: Array = [Color("#A58A92"), Color("#7B606C"), Color("#5D4653"), Color("#453340")]
const POOT: Array = [Color("#9C95AC"), Color("#807991"), Color("#676078"), Color("#524B62"), Color("#3F394E"), Color("#302B3C")]

const GLAS_KLEUR := Color("#E6F5EC")
const GLAS := 0.26                     ## zoveel lichter is wat er achter glas ligt. Overal evenveel: dan delen de twee ramen hun kleuren in het vel

## Een rondje punten dat vloeiend loopt, voor een grote vorm.
static func _rond(punten: Array) -> Array:
	var c := Curve2D.new()
	var n := punten.size()
	for i in n + 1:
		var a := Vector2(punten[posmod(i - 1, n)][0], punten[posmod(i - 1, n)][1])
		var b := Vector2(punten[(i + 1) % n][0], punten[(i + 1) % n][1])
		c.add_point(Vector2(punten[i % n][0], punten[i % n][1]), (a - b) / 6.0, (b - a) / 6.0)
	return Array(c.tessellate(4, 5.0)).map(func(q: Vector2) -> Array: return [q.x, q.y])

## De kas van binnen: ramen, een plank vol potten, en een werktafel. Alles zacht: het ligt achter glas.
static func _kas(t: Penseel) -> void:
	t.schuif = Vector2(135, 135)
	t.bk(-135, -135, 135, 135, RUIT, {"toon": 1, "glad": true})
	for q: Array in [[-104, 10, 46, 40, 2], [-50, 22, 40, 34, 3], [24, 14, 54, 38, 2], [96, 24, 50, 44, 3], [-14, -8, 30, 22, 2]]: t.ov(q[0], q[1], q[2], q[3], RUIT, {"toon": q[4], "glad": true, "lijn": false})      # buiten is het groen
	for x: float in [-92, 0, 92]: t.bk(x - 4, -135, x + 4, 30, LIJST, {"toon": 1, "lijn": false})
	t.bk(-135, -74, 135, -67, LIJST, {"toon": 1, "lijn": false})
	# de werktafel
	t.bk(-135, 14, 135, 108, R.HOUT, {"toon": 2, "glad": true, "lijn": false})
	for q: Array in [[14, 18, 1], [41, 43, 4], [72, 74, 4]]: t.bk(-135, q[0], 135, q[1], R.HOUT, {"toon": q[2], "glad": true, "lijn": false})
	t.verf(Rect2i(0, 149, 270, 94), func(x: int, y: int, c: Color) -> Color:
		return R.HOUT[3] if c == R.HOUT[2] and Ruis.punt((x + y * 11) / 17, y, 4) < 0.13 else c)
	t.bk(-135, 100, 135, 112, R.HOUT, {"toon": 4, "glad": true, "lijn": false})
	t.bk(-135, 112, 135, 135, R.HOUT, {"toon": 6, "glad": true, "lijn": false})

static func _pot(t: Penseel, x: float, y: float, m: float) -> void:
	t.vh(([[x - 17 * m, y - 24 * m], [x + 17 * m, y - 24 * m], [x + 12.5 * m, y], [x - 12.5 * m, y]]), T.POT, {"toon": 3})
	t.vh(([[x + 4 * m, y - 23 * m], [x + 13 * m, y - 23 * m], [x + 9.5 * m, y - 1], [x + 3 * m, y - 1]]), T.POT, {"toon": 2, "op": true, "glad": true, "lijn": false})
	t.bk(x - 19 * m, y - 32 * m, x + 19 * m, y - 23 * m, T.POT, {"toon": 2, "rond": 2})
	t.bk(x - 18 * m, y - 24.4 * m, x + 18 * m, y - 23 * m, [T.POT[5]], {"op": true, "glad": true})
	t.ov(x, y - 31.6 * m, 16.5 * m, 3.2 * m, Palet.AARDE, {"toon": 4, "lijn": false, "glad": true})

## Een groot blad vanaf zijn steel; hoek in graden, 90 = recht naar beneden.
static func _blad(t: Penseel, x: float, y: float, hoek: float, lang: float, toon: int, rij: Array = Palet.LOOF) -> void:
	var r := Vector2.from_angle(deg_to_rad(hoek))
	var n := r.orthogonal() * (1.0 if r.orthogonal().dot(Vector2(0.5, -0.8)) > 0.0 else -1.0)
	var p := func(u: float, v: float) -> Array: return [x + (r.x * u + n.x * v) * lang, y + (r.y * u + n.y * v) * lang]
	var om := [p.call(0.0, 0.03), p.call(0.1, 0.19), p.call(0.34, 0.31), p.call(0.6, 0.26), p.call(0.84, 0.12), p.call(0.99, 0.01), p.call(0.99, -0.01), p.call(0.84, -0.12), p.call(0.6, -0.26), p.call(0.34, -0.31), p.call(0.1, -0.19), p.call(0.0, -0.03)]
	t.vh(_rond(om) if lang > 40.0 else om, rij, {"toon": toon})
	var half := [p.call(0.02, 0.0), p.call(0.1, 0.16), p.call(0.34, 0.28), p.call(0.6, 0.23), p.call(0.84, 0.1), p.call(0.98, 0.0), p.call(0.5, 0.0)]
	t.vh(_rond(half) if lang > 40.0 else half, rij, {"toon": toon - 1, "op": true, "glad": true, "lijn": false})
	t.st([p.call(0.0, 0.0), p.call(0.93, 0.0)], maxf(1.2, lang * 0.022), [rij[maxi(0, toon - 2)]], {"op": true, "glad": true})
	for u: float in [0.24, 0.42, 0.6]: for k: float in [1.0, -1.0]: t.st([p.call(u, 0.0), p.call(u + 0.14, 0.2 * k * (1.0 - u * 0.5))], 1.0, [rij[maxi(0, toon - (2 if k > 0.0 else 1))]], {"op": true, "glad": true})

## Een plantje in een pot.
static func _stek(t: Penseel, x: float, y: float, m: float) -> void:
	for q: Array in [[-1, -30, 236, 34, 4], [2, -30, 304, 38, 3], [0, -32, 270, 46, 3], [-3, -30, 200, 24, 4], [3, -30, 340, 26, 3]]: _blad(t, x + q[0] * m, y + q[1] * m, q[2], q[3] * m, q[4])
	_pot(t, x, y, m)

## De punt van een natte neus, met een witte snuit eromheen. Wie het is zie je nog niet. `kant`: 1 = hij komt van rechts.
static func _snuit(t: Penseel, x: float, y: float, m: float, kant: float) -> void:
	t.ov(x + 26 * m * kant, y + 6 * m, 46 * m, 33 * m, VACHT, {"toon": 1, "bol": true})
	t.slinger([[x + 4 * m * kant, y + 14 * m], [x + 6 * m * kant, y + 23 * m], [x + 22 * m * kant, y + 28 * m]], 2.4 * m, [NEUS[2]], {"op": true, "glad": true})
	for q: Array in [[26, 10], [33, 17], [36, 8]]: t.ov(x + q[0] * m * kant, y + q[1] * m, 1.5 * m, 1.5 * m, [VACHT[3]], {"op": true, "glad": true})
	t.vh(([[x - 17 * m, y - 6 * m], [x - 9 * m, y - 13 * m], [x + 8 * m, y - 13 * m], [x + 17 * m, y - 6 * m], [x + 14 * m, y + 5 * m], [x + 3 * m, y + 13 * m], [x - 4 * m, y + 13 * m], [x - 14 * m, y + 5 * m]]), NEUS, {"toon": 2, "bol": true})
	t.st([[x + 2 * m, y - 8.4 * m], [x + 9 * m, y - 7.4 * m]], 3.4 * m, [Color("#FFFFFF")], {"op": true, "glad": true})      # nat
	t.ov(x + 12 * m, y - 2.6 * m, 1.5 * m, 1.7 * m, [Color("#FFFFFF")], {"op": true, "glad": true})
	for k: float in [-7.0, 6.0]: t.ov(x + k * m, y + 2.4 * m, 2.6 * m, 2.0 * m, [NEUS[3]], {"op": true, "glad": true})

## Wat achter glas ligt is wat lichter en groener. Van elke kleur wordt er een: dat scheelt in het vel.
static func _achter_glas(t: Penseel) -> void: t.verf(Rect2i(0, 0, 270, 270), func(_x: int, _y: int, c: Color) -> Color: return c.lerp(GLAS_KLEUR, GLAS))

## Het lege theeblad op de werktafel: de voorste rand is de lijn van Taa.
const TAA := [[94, -48], [97.5, 12], [59, 37.6], [4, 47], [-53, 49], [-101, 25], [-94, -21.5]]
static func ruit_theeblad(t: Penseel) -> void:
	_kas(t)
	_blad(t, -138, -96, 24, 104, 4)
	_blad(t, -122, -140, 62, 96, 3)
	_blad(t, -60, -146, 74, 60, 4)
	_stek(t, -98, 122, 0.95)
	_pot(t, 104, 126, 0.9)
	_pot(t, 104, 104, 0.8)
	_snuit(t, 74, -92, 0.62, 1.0)
	_blad(t, 140, -134, 118, 74, 4)
	_blad(t, 146, -92, 152, 58, 3)
	_achter_glas(t)
	# het blad zelf blijft helder: daar gaat het om. Eerst zijn schaduw op de tafel
	t.slinger([[106, 36], [60, 62], [0, 70], [-60, 69], [-110, 48]], 12, [R.HOUT[4].lerp(GLAS_KLEUR, GLAS)], {"op": true, "glad": true})
	var achter := [[-94, -22], [-70, -19], [-36, -21], [0, -23], [40, -25], [74, -29], [95, -44]]
	t.vh(achter + [[92, 8], [58, 28], [4, 37], [-53, 39], [-93, 18]], R.KOPER, {"toon": 4, "glad": true})
	t.vh([[-94, -20], [-36, -19], [0, -21], [74, -27], [95, -42], [93, -20], [60, -14], [0, -10], [-60, -9], [-92, -10]], R.KOPER, {"toon": 5, "op": true, "glad": true, "lijn": false})      # de schaduw van de achterste rand
	for q: Array in [[74, 19, 5], [71, 17, 4], [50, 11.6, 5], [48.4, 10.4, 4]]: t.ov(-4, 6, q[0], q[1], R.KOPER, {"toon": q[2], "op": true, "glad": true, "lijn": false})
	for i in 16:                                             # een krans van bladeren, in het koper gedreven
		var h := TAU * i / 16.0
		t.ov(-4 + cos(h) * 60, 6 + sin(h) * 14.2, 4.2, 1.7, R.KOPER, {"toon": 3, "op": true, "glad": true, "lijn": false, "hoek": rad_to_deg(atan2(cos(h) * 14.2, -sin(h) * 60)) + 24.0})
	for x: float in [-37.0, 21.0]: t.ring(x, -4, 13, 4.0, 1.4, R.KOPER, {"toon": 2, "op": true, "glad": true, "lijn": false})      # hier stonden glazen
	t.slinger(achter, 5.0, R.KOPER, {"toon": 2})
	t.slinger(TAA, 25, R.KOPER, {"toon": 3})
	t.slinger(TAA.map(func(q: Array) -> Array: return [q[0] + 0.6, q[1] - 3.0]), 15, R.KOPER, {"toon": 2, "op": true, "glad": true})
	t.slinger(TAA.slice(0, 5).map(func(q: Array) -> Array: return [q[0] * 0.985 + 1.4, q[1] - 6.4]), 3.2, R.KOPER, {"toon": 1, "op": true, "glad": true})
	t.slinger([[98, -20], [100, 8], [80, 24]], 3.2, R.KOPER, {"toon": 0, "op": true, "glad": true})
	t.slinger([[-104, 30], [-56, 58], [2, 57], [58, 47], [100, 22]], 2.6, R.KOPER, {"toon": 5, "op": true, "glad": true})
	for q: Array in [[94, -48], [-94, -21.5]]:               # zijn opgekrulde einden
		t.ov(q[0], q[1], 13.6, 13.6, R.KOPER, {"toon": 2, "bol": true})
		t.ring(q[0], q[1], 8.4, 8.4, 2.0, R.KOPER, {"toon": 4, "op": true, "glad": true})
		t.ov(q[0], q[1], 3.4, 3.4, R.KOPER, {"toon": 1, "op": true, "glad": true})

## Om vrij op te tekenen: wie veegt vindt een bloempot, een blad, en de punt van een natte neus.
static func ruit_kas(t: Penseel) -> void:
	_kas(t)
	_blad(t, -140, -120, 40, 120, 4)
	_blad(t, -70, -148, 80, 82, 3)
	_blad(t, 8, -150, 96, 58, 4)
	_stek(t, -62, 78, 1.7)
	_pot(t, 60, 120, 0.9)
	_pot(t, 104, 122, 1.05)
	_blad(t, 142, -138, 128, 92, 4)
	_snuit(t, 58, -20, 1.0, 1.0)
	_blad(t, 150, -62, 158, 80, 3)
	_blad(t, 152, 4, 186, 72, 4)
	_blad(t, 150, -30, 176, 62, 2)
	_achter_glas(t)

## Een vol glas thee, met een gouden rand en een takje munt. De damp komt er los bovenuit.
static func ruit_glas(t: Penseel) -> void:
	var x := 30.0
	t.vh([[x - 18, 27], [x + 18, 27], [x + 13, 49], [x + 16, 65], [x + 11.6, 78], [x - 11.6, 78], [x - 16, 65], [x - 13, 49]], Palet.WATER, {"toon": 0})
	t.vh([[x - 15.6, 37], [x + 15.6, 37], [x + 10.8, 50], [x + 13.8, 65], [x + 10, 74], [x - 10, 74], [x - 13.8, 65], [x - 10.8, 50]], Palet.HERFST, {"toon": 3, "lijn": false, "glad": true})
	t.vh([[x + 2, 37], [x + 15.6, 37], [x + 10.8, 50], [x + 13.8, 65], [x + 9, 72], [x + 3, 65], [x + 1, 50]], Palet.HERFST, {"toon": 2, "op": true, "lijn": false, "glad": true})
	t.vh([[x + 8, 40], [x + 11.4, 40], [x + 8, 50], [x + 10.6, 64], [x + 8, 66], [x + 5.6, 51]], Palet.HERFST, {"toon": 0, "op": true, "lijn": false, "glad": true})
	t.ov(x, 37, 15.6, 3.6, Palet.HERFST, {"toon": 1, "lijn": false, "glad": true})
	for q: Array in [[-7, 36, 210, 13, 4], [-3, 35, 255, 13, 3], [3, 36, 318, 14, 3], [-1, 38, 172, 9, 4]]: _blad(t, x + q[0], q[1], q[2], q[3], q[4])
	t.ring(x, 27.4, 18, 4.4, 1.6, T.GOUD, {"toon": 2, "glad": true})
	t.st([[x - 14.6, 58], [x, 60.4], [x + 14.6, 58]], 1.6, T.GOUD, {"toon": 2, "op": true, "glad": true})
	for i in 5: t.ov(x - 10.4 + i * 5.2, 55.6 + [0, 1.2, 1.6, 1.2, 0][i], 1.1, 1.3, [T.GOUD[1]], {"op": true, "glad": true})
	t.st([[x - 14.6, 31], [x - 11, 48]], 1.6, [Color("#FFFFFF")], {"op": true, "glad": true})

static func _damp(img: Image) -> void:
	for q: Array in [[20, 24, 21, 1.0], [31, 22, 20, 2.4], [41, 24, 18, 4.0]]:
		for i in int(q[2]):
			var x := int(q[0]) + roundi(sin(i * 0.42 + float(q[3])) * 2.2)
			var a := snappedf(0.72 * (1.0 - i / float(q[2])), 0.12)
			for b in 2: if a > 0.0 and int(q[1]) - i >= 0 and img.get_pixel(x + b, int(q[1]) - i).a == 0.0: img.set_pixel(x + b, int(q[1]) - i, Color(1, 1, 1, a))

## Een grijze poot in een linnen mouw, die van links komt en een glas pakt: vier vingers eromheen, met bleke nagels.
static func ruit_poot(t: Penseel) -> void:
	t.schuif = Vector2(124, 40)
	var linnen := [Color("#FFFAEE"), Color("#F4E9D6"), Color("#E2D2BC"), Color("#C6B29F"), Color("#A28E84")]
	t.vh([[-126, 0], [-88, -9], [-62, -14], [-58, 24], [-86, 32], [-126, 42]], linnen, {"toon": 1})
	t.vh([[-126, 22], [-86, 14], [-59, 8], [-58, 24], [-86, 32], [-126, 42]], linnen, {"toon": 2, "op": true, "glad": true})
	for q: Array in [[[-112, 6], [-98, 26]], [[-90, -2], [-80, 20]]]: t.st(q, 1.4, [linnen[3]], {"op": true, "glad": true})
	t.vh([[-68, -17], [-56, -17], [-51, 26], [-63, 28]], linnen, {"toon": 0})      # de omgeslagen boord
	t.vh([[-55, -13], [-40, -19], [-24, -22], [-12, -18], [-10, 24], [-22, 30], [-40, 28], [-52, 21]], POOT, {"toon": 2})
	t.vh([[-53, 8], [-34, 12], [-11, 12], [-10, 24], [-22, 30], [-40, 28], [-52, 21]], POOT, {"toon": 3, "op": true, "glad": true})
	for i in 4:                                              # vingers, van boven naar beneden, elk met een nagel
		var y: float = [-15.0, -3.6, 8.0, 19.0][i]
		var tot: float = [5.0, 9.0, 8.0, 3.0][i]
		t.st([[-22, y], [tot - 6, y + 1.0]], 11.6, POOT, {"toon": 2})
		t.st([[-18, y - 3.0], [tot - 8, y - 2.0]], 2.6, POOT, {"toon": 1, "op": true, "glad": true})
		t.ov(tot - 0.4, y + 1.2, 3.8, 2.9, Palet.PLEISTER, {"toon": 1})
