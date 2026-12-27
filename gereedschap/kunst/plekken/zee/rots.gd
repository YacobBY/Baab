# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De toren van heel dichtbij, zijn rots met de trap de zee in, en ervoor de lage rots met gras, het bord op zijn paal en de schapen.
##   toren({"raam": "schildpad"})     schildpad, knipper, leeg, wuift0, wuift1, wijst; licht: een lichtje achter dat raam (de nacht), en uit: donker. Voetpunt M.TOREN
##   trots({"droog": 0})              de rots eronder met de trap; droog = zoveel treden onder water zijn er al drooggevallen (0 tot 6). Voetpunt M.TROTS
##   rots()  rotsbord({"licht": false})       voetpunt M.ROTS
##   schapen({"doet": "graast0"})     drie bij elkaar: graast0, graast1, kijkt, mee0, mee1 (ze lopen met je op)
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const R := preload("res://plekken/zee/rijen.gd")
const M := preload("res://plekken/zee/maten.gd")
const Verte := preload("res://plekken/dak/toren.gd")

static func licht(_x: int, _y: int) -> float: return 1.0
static func _rond(u: float) -> int: return 0 if u > 0.40 else 1 if u > -0.25 else 2 if u > -0.70 else 3

const SCHILDPAD := {
	"schildpad": ["..........gggg..", "...ssss..gggggg.", "..sSSsSs.ggoggo.", ".sSsSsSssgggggg.", ".SsSSsSsSgrggrg.", "sSSsSsSSsSggmgg.", "SSsSSsSSsSSggg..", "ssssssssssggg..."],
	"knipper": ["..........gggg..", "...ssss..gggggg.", "..sSSsSs.gggggg.", ".sSsSsSssgdggdg.", ".SsSSsSsSgrggrg.", "sSSsSsSSsSggmgg.", "SSsSSsSSsSSggg..", "ssssssssssggg..."],
	"wuift0": [".gg.......gggg..", ".gGgsss..gggggg.", "..gGgsSs.ggoggo.", "..sgGgSssgggggg.", ".SsSgsSsSgrggrg.", "sSSsSsSSsSggmgg.", "SSsSSsSSsSSggg..", "ssssssssssggg..."],
	"wuift1": ["gg........gggg..", "gGg.ss...gggggg.", ".gGgsSs..ggoggo.", ".sggGgSssgggggg.", ".SsSgsSsSgrggrg.", "sSSsSsSSsSggmgg.", "SSsSSsSSsSSggg..", "ssssssssssggg..."],
	"wijst": ["..........gggg..", "...ssss..gggggg.", "..sSSsSs.gggggg.", ".sSsSsSssgoggog.", ".SsSSsSsSgrggrg.", "sSgGgsSSsSggmgg.", "SSgGgsSSsSSggg..", "ssgGgsssssggg..."],
}      ## zo groot als een hand: 16 bij 8, en hij kijkt naar de boot (gespiegeld getekend, zie onder). Bij wijst hangt zijn poot over de rand
const KLEUR := {"g": Color("#9CCB74"), "G": Color("#7DAF63"), "o": Color("#3E3550"), "d": Color("#5E8A54"), "r": Color("#F2A79A"), "m": Color("#5E7A4A"), "s": Color("#C69B69"), "S": Color("#94704F")}

static func toren(p := {}) -> Art.Plaat:
	const B := 76
	const H := 150
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var zet := func(x: int, y: int, k: Color) -> void: if x + B / 2 >= 0 and x + B / 2 < B and y >= 0 and y < H: img.set_pixel(x + B / 2, H - 1 - y, k)
	var hoog := -M.OMLOOP
	for y in hoog:
		var half := lerpf(27.0, 21.0, pow(y / float(hoog), 0.85))
		for x in range(-29, 29):
			var u := (x + 0.5) / half
			if absf(u) > 1.0: continue
			var ligt := y + (1.0 - sqrt(1.0 - u * u)) * 4.0
			var band := clampi(int(ligt / (hoog / 5.0)), 0, 4)
			var t := _rond(u)
			var rij: Array = Verte.ROOD if band in [1, 3] else Verte.WIT
			var steen := int(ligt / 4.0)                    # vage voegen, zodat je ziet dat hij dichtbij is
			if int(ligt) % 4 == 0 and Ruis.punt(floori((x + steen * 5) / 7.0), steen, 4) < 0.42: t = mini(3, t + 1)
			zet.call(x, y, rij[t])
			if absf(u) > 0.96 and u < 0.0: zet.call(x, y, rij[3])
	# het onderste raam: een witte lijst met een brede vensterbank
	var r := -M.RAAM.y
	for y in range(r - 8, r + 9): for x in range(-11, 11): zet.call(x, y, Verte.WIT[0] if x > -9 else Verte.WIT[2])
	for x in range(-13, 13): for y in range(r - 10, r - 7): zet.call(x, y, Verte.WIT[0] if y == r - 8 else Verte.WIT[2])
	var raam := str(p.get("raam", "schildpad"))
	var aan: bool = p.get("licht", false)
	for y in range(r - 7, r + 7): for x in range(-9, 9):
		if y == r + 6 and absf(x + 0.5) > 6.0: continue
		var ver := Vector2(x + 0.5, y - r).length()
		zet.call(x, y, Verte.DONKER if not aan else Palet.LICHT if ver < 5.0 else Palet.LICHT_D)
	var beest: Array = SCHILDPAD.get(raam, [])
	for j in beest.size(): for i in 16:
		var c: String = beest[j][15 - i]
		if c != ".": zet.call(i - 8, r - 7 + beest.size() - 1 - j, KLEUR[c])
	# de deur, rond van boven, met treden ervoor
	for y in range(0, 31): for x in range(-12, 12):
		var top := 22.0 + sqrt(maxf(0.0, 81.0 - (x + 0.5) * (x + 0.5) * 0.62)) * 0.95
		if y > top: continue
		var rand := absf(x + 0.5) > 9.6 or y > top - 3.0
		zet.call(x, y, (R.BLOK[2] if (y + x / 5) % 6 != 0 else R.BLOK[4]) if rand else R.PETROL[4 if posmod(x, 5) else 6] if y > 0 else R.PETROL[7])
	for q: Array in [[6, 13], [7, 13], [6, 12], [7, 12]]: zet.call(q[0], q[1], R.OKER[2])
	# de omloop, breed genoeg voor een nest
	for y in 5: for x in range(-29 - y / 2, 29 + y / 2): zet.call(x, hoog - 4 + y, Verte.WIT[3 if y < 2 else 2 if x < -10 else 1])
	for x in range(-31, 31): zet.call(x, hoog, Verte.IJZER[2])
	for x in range(-31, 31):
		if posmod(x, 6) == 0: for y in range(1, 10): zet.call(x, hoog + y, Verte.IJZER[1 if x < 8 else 0])
		zet.call(x, hoog + 10, Verte.IJZER[1 if x < 8 else 0])
	# het lampenhuis, donker, en het rode dak
	for y in range(1, 30): for x in range(-12, 12):
		var stijl: bool = x in [-12, -11, -4, 3, 10, 11]
		var k: Color = Verte.WIT[1 if x > 0 else 2] if stijl or y < 4 else Verte.DONKER
		if not stijl and x in range(5, 9) and y > 14 and x + y < 28: k = Color("#C8A9B0")
		if stijl or y < 4 or y >= 10 or posmod(x, 6) != 0: zet.call(x, hoog + y, k)
	for y in 15:
		var half2 := 17.0 * pow(1.0 - y / 15.5, 0.72)
		for x in range(-18, 18): if absf(x + 0.5) < half2: zet.call(x, hoog + 30 + y, Verte.ROOD[_rond((x + 0.5) / half2)] if y > 1 else Verte.ROOD[3])
	for y in 5: for x in range(-2, 2): zet.call(x, hoog + 45 + y, Palet.GEEL[2 if x >= 0 else 3])
	for y in 6: zet.call(0, hoog + 50 + y, Verte.IJZER[2])
	return Art.Plaat.new(img, -B / 2, -H + 1)

## Een klomp steen met platte vlakken. top = [[x, y], ...], de bovenrand van links naar rechts; daaronder steen tot rij `voet`.
static func _steen(v: Vel, top: Array, voet: int, zaad: int, rij: Array) -> void:
	var lijn := Vel.vloeiend(top)
	for i in lijn.size() - 1:
		var a: Array = lijn[i]
		var c: Array = lijn[i + 1]
		for x in range(roundi(a[0]), roundi(c[0])):
			var y0 := roundi(lerpf(a[1], c[1], (x - a[0]) / maxf(0.001, c[0] - a[0])))
			for y in range(y0, voet):
				var vlak := floori((x + 0.55 * y + zaad * 3) / 11.0) + 7 * floori((y - 0.3 * x) / 8.0)
				var t := 2 + int(3.0 * Ruis.punt(vlak, zaad, 5)) + (1 if y > voet - 6 else 0) + (1 if posmod(roundi(x + 0.55 * y + zaad * 3), 11) == 0 else 0)
				if y < y0 + 2: t = 1
				v.zet(x, y, rij, t)

static func _schuim(v: Vel, x0: int, x1: int, y: int, zaad: int) -> void:
	for x in range(x0, x1):
		var op := roundi(1.3 * sin(x * 0.27 + zaad) + 0.8 * sin(x * 0.61))
		v.kleur(x, y + op, Color("#FFFFFA"))
		if posmod(x * 7 + zaad, 5) < 3: v.kleur(x, y + op + 1, Color("#D9F4F2"))

## De rots van de toren, met de trap recht naar beneden. Onder water zie je de treden nog lopen, blauw en een beetje schots.
static func trots(p := {}) -> Art.Plaat:
	var droog: int = p.get("droog", 0)
	var v := Vel.new(120, 100)
	var o := Vector2i(60, 50)
	var zak := droog * 4
	_steen(v, [[o.x - 38, o.y - 12], [o.x - 30, o.y - 22], [o.x - 12, o.y - 25], [o.x + 14, o.y - 25], [o.x + 30, o.y - 21], [o.x + 42, o.y - 10]], o.y + zak, 3, R.ROTS)
	v.omlijn(7)
	for i in M.TREDEN:
		var y := o.y - 22 + i * 5
		var half := 13 + i
		var nat := y + 5 > o.y + zak
		for yy in range(y, y + 5):
			var schuin := roundi(1.4 * sin(yy * 0.9 + i)) if nat else 0
			for x in range(-half, half):
				var t := (1 if yy == y else 2) if yy < y + 3 else 5
				if nat:
					v.kleur(o.x + x + schuin, yy, Color(Color("#D8F6F2"), snappedf((0.66 if yy < y + 3 else 0.28) * (1.0 - clampf((yy - o.y - zak) / 32.0, 0.0, 0.7)), 0.08)))
				else: v.zet(o.x + x, yy, R.BLOK, t + (1 if absi(x) > half - 2 else 0))
	_schuim(v, o.x - 41, o.x - 14 - 4, o.y + zak, 2)
	_schuim(v, o.x + 14 + 4, o.x + 45, o.y + zak, 5)
	if droog < 6: _schuim(v, o.x - 18, o.x + 18, o.y + zak + 1, 9)
	return v.plaat(o, licht)

static func rots(_p := {}) -> Art.Plaat:
	var v := Vel.new(120, 80)
	var o := Vector2i(60, 60)
	_steen(v, [[o.x - 48, o.y - 4], [o.x - 42, o.y - 18], [o.x - 24, o.y - 27], [o.x + 2, o.y - 30], [o.x + 22, o.y - 27], [o.x + 32, o.y - 16], [o.x + 38, o.y - 4]], o.y, 8, R.ROTS)
	var gras: Array = [[o.x - 44, o.y - 16], [o.x - 40, o.y - 22], [o.x - 22, o.y - 29], [o.x + 2, o.y - 32], [o.x + 22, o.y - 29], [o.x + 31, o.y - 19], [o.x + 33, o.y - 13]]
	var onder: Array = []
	for x in range(33, -45, -4): onder.append([o.x + x, o.y - 10 + 3 * sin(x * 0.8) - 2 * cos(x * 0.21)])
	v.vh(gras + onder, R.WEI, func(x: int, y: int) -> int: return 2 + (1 if Ruis.vlek(x * 1.0, y * 2.0, 7.0, 4) > 0.55 else 0) - (1 if Ruis.punt(x, y, 12) > 0.94 else 0))
	v.omlijn(7)
	for i in 13:
		var x := o.x - 32 + i * 5
		v.st([[x, o.y - 15 - (i * 5) % 9], [x + (i % 3) - 1, o.y - 19 - (i * 5) % 9]], 1.2, R.WEI, 1 + i % 2, {"lijn": false})
	for q: Array in [[-26, -20], [14, -17], [26, -20]]: v.stempel(o.x + q[0], o.y + q[1], [".a.", "aba", ".a."], {"a": Color("#FFFDF2"), "b": Color("#F8CE70")})
	_schuim(v, o.x - 51, o.x + 41, o.y, 4)
	return v.plaat(o, licht)

static func rotsbord(p := {}) -> Art.Plaat:
	var r := M.BORD
	var v := Vel.new(100, 120)
	var o := Vector2i(50, 100)
	var d := o - M.ROTS
	var m := r.get_center().x + d.x
	v.blok(m - 3, r.end.y + d.y - 4, m + 3, o.y - 24, R.HOUT, 3)
	v.blok(r.position.x + d.x, r.position.y + d.y, r.end.x + d.x, r.end.y + d.y, R.OKER if p.get("licht", false) else R.HOUT, func(x: int, y: int) -> int: return 2 + (1 if Ruis.punt(x / 9, y / 2, 5) < 0.2 else 0) - (1 if p.get("licht", false) else 0), {"rond": 3.0})
	for q: Array in [[3, 2], [r.size.x - 4, 2], [3, r.size.y - 4], [r.size.x - 4, r.size.y - 4]]: v.zet(r.position.x + d.x + q[0], r.position.y + d.y + q[1], R.HOUT, 6)
	v.omlijn(7)
	var h := M.HOUT
	for y in range(h.position.y - 1, h.end.y): for x in range(h.position.x - 1, h.end.x): v.kleur(x + d.x, y + d.y, R.BORD[7] if x < h.position.x or y < h.position.y else R.BORD[4])
	return v.plaat(o, licht)

## Het bordje boven de deur van de toren. Het blijft dof: dat is voor morgen.
static func deurbord(_p := {}) -> Art.Plaat:
	var v := Vel.new(80, 80)
	var o := Vector2i(40, 70)
	var r := M.DEURBORD
	v.blok(o.x + r.position.x, o.y + r.position.y, o.x + r.end.x, o.y + r.end.y, R.HOUT, 4, {"rond": 2.0})
	v.omlijn(7)
	var h := M.DEURHOUT
	for y in range(h.position.y, h.end.y): for x in range(h.position.x, h.end.x): v.kleur(o.x + x, o.y + y, R.BORD[5])
	return v.plaat(o, licht)

## Een schaap: een wolk met pootjes. kop: 0 = omlaag, het eet; 1 = een beetje omhoog en kauwen; 2 = het kijkt op.
static func _schaap(v: Vel, x: int, y: int, kant: int, kop: int, stap: int) -> void:
	for i in 4: v.st([[x + [-6, -3, 3, 6][i], y - 6], [x + [-6, -3, 3, 6][i] + ([-1, 1, 1, -1][i] if stap == 1 else 0), y - 1]], 2.0, R.GRIJS, 7, {"lijn": false})
	for q: Array in [[-6, -9, 5], [0, -11, 6], [6, -9, 5], [-3, -7, 5], [3, -7, 5]]: v.ov(x + q[0], y + q[1], q[2], q[2] * 0.86, R.VACHT, 1, {"bol": true, "lijn": false})
	var k := Vector2(x + kant * 11, y - [5, 8, 13][kop])
	v.ov(k.x, k.y, 3.6, 3.2, R.GRIJS, 7, {"lijn": false})
	v.ov(k.x - kant * 1.5, k.y - 3, 3.4, 2.2, R.VACHT, 1, {"lijn": false})
	v.st([[k.x - kant * 3, k.y - 1], [k.x - kant * 6, k.y + 1]], 1.8, R.GRIJS, 6, {"lijn": false})
	v.kleur(int(k.x + kant), int(k.y - 1), Color("#FFFFFA"))

static func schapen(p := {}) -> Art.Plaat:
	var doet := str(p.get("doet", "graast0"))
	var v := Vel.new(120, 60)
	var o := Vector2i(60, 50)
	var kop: Array = {"graast0": [0, 1, 0], "graast1": [1, 0, 0], "kijkt": [2, 2, 2], "mee0": [2, 1, 2], "mee1": [2, 1, 2]}[doet]
	var stap := 1 if doet == "mee1" else 0
	_schaap(v, o.x - 10, o.y - 21, -1, kop[1], stap)
	_schaap(v, o.x - 32, o.y - 11, -1, kop[0], stap)
	_schaap(v, o.x + 18, o.y - 14, 1, kop[2], stap)
	v.omlijn(6)
	return v.plaat(o, licht)
