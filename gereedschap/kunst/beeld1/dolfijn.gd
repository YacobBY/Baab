# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Dana, de dolfijn die de letter Daal is (docs/VERHAAL-2.md, hoofdstukje 3). Op elke plek met zee roept `modellen.gd` haar hier aan:
##   Dolfijn.hangt({})                    groot, met haar neus omhoog en haar staart plat, zoals ze even boven het water blijft hangen. Voetpunt: hetzelfde als klein
##   Dolfijn.hangt({"zakt": 20})          zoveel rijen lager: ze komt uit het water of valt terug, en wat onder de waterlijn zit zie je niet
##   Dolfijn.hangt({"bal": true})         verhaal 5: met de gouden bal van de goudsmid vlak boven haar neus, precies waar het lichtje van Dhaal hoort. Los is hij Dolfijn.bal(), met zijn midden op
##                                        (0, 0); hangt() met een losse bal: zet die dan op Dolfijn.BAL, vanaf haar voetpunt
##   Dolfijn.springt({"beeld": 2})        klein: zes beeldjes van een boog uit zee, van rechts naar links. Voetpunt: midden onder de boog, op de waterlijn
##   Dolfijn.springt({"beeld": 2, "nacht": true})     in het licht van de maan: die plaat heet dana#2@avond, en het spel neemt hem vanzelf als het donker is
##   Dolfijn.springt({"beeld": 2, "maat": 0.67})      nog kleiner, voor ver weg: 1 is een dolfijn van 24 breed, 0.67 een van 16
## Haar rug is precies de streek van Daal, zo breed als de letter. De lichte buik, de vinnen en de snuit komen daarbuiten: zo zie je een dolfijn, en op haar rug de letter.
const Art := preload("res://kern/art.gd")
const Dak := preload("res://plekken/dak/spullen.gd")

const VAK := Rect2(92, 112, 36, 46)    ## hier ligt de letter (`dana` in tuinhuis.json)
const WATER := 163                     ## de rij waar het water begint
## De streek van Daal (spel/kern/letters.json, daal_los), in letterhonderdsten, y omhoog.
const DAAL := [[44, 88], [57, 69], [77, 50], [74, 25], [47, 14], [25, 15]]

const RUG: Array = [Color("#8FB4CF"), Color("#6F9ABD"), Color("#5784AC"), Color("#466F98"), Color("#385A80")]      ## van zon naar schaduw
const BUIK: Array = [Color("#F6FAF8"), Color("#DDEAEE"), Color("#B9CFDC")]
## Dezelfde kleuren in de nacht. Zonder die kleuren zie je haar niet voor de donkere zee.
const NACHT: Array = [Color("#C3CFF6"), Color("#A3B4EA"), Color("#8295D3"), Color("#6577B6"), Color("#4C5C98"), Color("#F1F4FF"), Color("#D3DCFA"), Color("#B4C1EE"), Color("#141A3C"), Color("#F1F4FF"), Color("#C3CFF6"), Color("#A3B4EA")]
const OOG := Color("#23304A")
const SCHUIM: Array = [Color("#F6FAF8"), Color("#C9ECEA"), Color("#9DDAE0")]

## Een plaat van gewone pixels, op zijn plek in het beeld.
class Vel extends RefCounted:
	var img: Image
	var x0: int
	var y0: int
	func _init(vak: Rect2i) -> void:
		img = Image.create_empty(vak.size.x, vak.size.y, false, Image.FORMAT_RGBA8)
		x0 = vak.position.x
		y0 = vak.position.y
	func zet(x: int, y: int, k: Color) -> void: if x >= x0 and y >= y0 and x < x0 + img.get_width() and y < y0 + img.get_height(): img.set_pixel(x - x0, y - y0, k)
	func veelhoek(p: Array, k: Color) -> void:
		var v := PackedVector2Array(p)
		var r := Rect2(v[0], Vector2.ZERO)
		for q in v: r = r.expand(q)
		for y in range(floori(r.position.y), ceili(r.end.y)): for x in range(floori(r.position.x), ceili(r.end.x)): if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), v): zet(x, y, k)

static func _punt(q: Array) -> Vector2: return VAK.position + Vector2((q[0] - 14.5) * VAK.size.x / 73.0, (98.5 - q[1]) * VAK.size.y / 95.0)

static func _vloeiend(p: Array) -> PackedVector2Array:
	var c := Curve2D.new()
	for i in p.size():
		var over: Vector2 = p[mini(p.size() - 1, i + 1)] - p[maxi(0, i - 1)]
		c.add_point(p[i], -over / 6.0, over / 6.0)
	return c.tessellate(5, 2.0)

## Waar dit punt langs de lijn ligt: [deel van 0 (neus) tot 1 (staart), afstand opzij; onder nul is de kant van de buik].
static func _langs(q: Vector2, lijn: PackedVector2Array, lang: float) -> Vector2:
	var best := Vector2(0, 1e9)
	var ver := 0.0
	for i in lijn.size() - 1:
		var c := Geometry2D.get_closest_point_to_segment(q, lijn[i], lijn[i + 1])
		var af := q.distance_to(c)
		if af < absf(best.y): best = Vector2((ver + c.distance_to(lijn[i])) / lang, af * (-1.0 if (lijn[i + 1] - lijn[i]).cross(q - lijn[i]) > 0.0 else 1.0))
		ver += lijn[i].distance_to(lijn[i + 1])
	return best

static func _lengte(lijn: PackedVector2Array) -> float:
	var uit := 0.0
	for i in lijn.size() - 1: uit += lijn[i].distance_to(lijn[i + 1])
	return uit

# ------------------------------------------------------------------ groot

static func hangt(p := {}) -> Art.Plaat:
	var v := Vel.new(Rect2i(78, 98, 66, 72))
	var lijn := _vloeiend(DAAL.map(_punt))
	var lang := _lengte(lijn)
	# de vinnen: de rugvin, en de staart, met een punt omhoog en een omlaag
	v.veelhoek([Vector2(125, 126), Vector2(131, 127), Vector2(137, 133), Vector2(133, 134.5), Vector2(130, 138), Vector2(127, 141)], RUG[3])
	v.veelhoek([Vector2(101, 147), Vector2(96, 146), Vector2(91, 141), Vector2(86, 138), Vector2(86.5, 143), Vector2(89, 148), Vector2(91, 151.5), Vector2(88, 155), Vector2(86, 160), Vector2(92, 160), Vector2(97, 158), Vector2(101, 156.5)], RUG[2])
	v.veelhoek([Vector2(98, 149), Vector2(91, 142), Vector2(87.5, 140), Vector2(89.5, 145), Vector2(93, 150)], RUG[1])
	# de snuit: twee kaken
	v.veelhoek([Vector2(101.5, 119), Vector2(94.5, 112), Vector2(95, 109.5), Vector2(97.5, 109), Vector2(106, 112.5), Vector2(106, 118)], RUG[1])
	v.veelhoek([Vector2(101.5, 120.5), Vector2(94, 113.6), Vector2(94.5, 112), Vector2(103, 118)], BUIK[1])
	for y in range(98, 170): for x in range(78, 144):
		var q := Vector2(x + 0.5, y + 0.5)
		var s := _langs(q, lijn, lang)
		var rug := 5.2 - 1.3 * smoothstep(0.72, 0.9, s.x)
		var buik := 4.7 + 6.6 * pow(sin(PI * clampf((s.x + 0.06) / 0.84, 0.0, 1.0)), 1.2) - 0.9 * smoothstep(0.72, 0.9, s.x)
		if s.y > rug or s.y < -buik: continue
		if s.y < -4.4 and s.x > 0.02:
			v.zet(x, y, BUIK[0 if s.y > -buik + 2.2 else 1])
			continue
		var zon := s.y / 5.2                                 # rond, met de zon van rechtsboven: het licht ligt op haar rug, en aan de kant van de buik is het donkerder
		var t := 1.0 if zon > 0.62 else 0.0 if zon > 0.1 and s.x > 0.06 and s.x < 0.5 else 1.0 if zon > -0.35 else 2.0
		if s.x > 0.6: t += 1.0
		v.zet(x, y, RUG[clampi(int(t), 0, 4)])
	# de zijvin, over de buik
	v.veelhoek([Vector2(114, 131), Vector2(119, 135), Vector2(114, 140), Vector2(107, 144), Vector2(104, 144), Vector2(107, 138)], RUG[3])
	v.veelhoek([Vector2(114, 131), Vector2(117, 133.5), Vector2(111, 138.5), Vector2(105.5, 142.5), Vector2(108, 138)], RUG[2])
	# haar oog, met een glimpje, en haar mond: die lacht
	for q: Vector2i in [Vector2i(107, 120), Vector2i(108, 120), Vector2i(107, 121), Vector2i(108, 121), Vector2i(107, 122), Vector2i(108, 122)]: v.zet(q.x, q.y, OOG)
	v.zet(108, 120, Color.WHITE)
	for q: Vector2i in [Vector2i(96, 112), Vector2i(97, 113), Vector2i(98, 114), Vector2i(99, 115), Vector2i(100, 116), Vector2i(101, 117), Vector2i(102, 118), Vector2i(103, 119), Vector2i(104, 119)]: v.zet(q.x, q.y, RUG[4])
	var uit := _in_het_water(v, int(p.get("zakt", 0)), p.get("zakt", 0) == 0)
	return uit if not p.get("bal", false) else _met_bal(uit)

const BAL := Vector2i(-1, -65)        ## het midden van de gouden bal, vanaf haar voetpunt: het lichtje van Dhaal (dhaal_los in letters.json)
const GOUD: Array = [Color("#FFF1B8"), Color("#F9CF55"), Color("#E9AC36"), Color("#C98529"), Color("#7C4A22")]

## De gouden bal: warmer en doffer dan een lichtje, met een band eromheen. `rol` 0 tot 3: hij draait een kwartslag verder.
static func bal(p := {}) -> Art.Plaat:
	var img := Image.create_empty(13, 13, false, Image.FORMAT_RGBA8)
	var h := int(p.get("rol", 0)) * PI / 4.0 + 0.4
	for y in 13: for x in 13:
		var q := Vector2(x - 6, y - 6)
		if q.length() > 6.3: continue
		if q.length() > 5.3:
			img.set_pixel(x, y, GOUD[4])
			continue
		var l := (q - Vector2(1.8, -2.0)).length()
		var t := 0 if l < 1.3 else 1 if l < 4.0 else 2 if l < 6.4 else 3
		if absf(q.rotated(-h).y - 0.10 * q.rotated(-h).x * q.rotated(-h).x + 1.0) < 0.7 and t > 0: t = mini(t + 1, 3)
		img.set_pixel(x, y, GOUD[t])
	return Art.Plaat.new(img, -6, -6)

static func _met_bal(dana: Art.Plaat) -> Art.Plaat:
	var b := bal({"rol": 0})
	var top := mini(dana.dy, BAL.y + b.dy)
	var uit := Image.create_empty(dana.img.get_width(), dana.img.get_height() + dana.dy - top, false, Image.FORMAT_RGBA8)
	uit.blit_rect(dana.img, Rect2i(Vector2i.ZERO, dana.img.get_size()), Vector2i(0, dana.dy - top))
	uit.blend_rect(b.img, Rect2i(Vector2i.ZERO, b.img.get_size()), BAL + Vector2i(b.dx - dana.dx, b.dy - top))
	return Art.Plaat.new(uit, dana.dx, top)

## Zet haar op haar plaats, snijdt af wat onder water zit, en tekent de druppels en het schuim.
static func _in_het_water(v: Vel, zakt: int, hangt_: bool) -> Art.Plaat:
	var los := Dak._omlijn(v.img)
	var uit := Image.create_empty(84, 78, false, Image.FORMAT_RGBA8)
	var x0 := 70
	var y0 := 94
	for y in los.get_height(): for x in los.get_width():
		var py := v.y0 - 1 + y + zakt
		var k := los.get_pixel(x, y)
		if k.a > 0.0 and py < WATER and py >= y0: uit.set_pixel(v.x0 - 1 + x - x0, py - y0, k)
	var stip := func(x: int, y: int, k: Color) -> void: if x >= x0 and y >= y0 and x < x0 + 84 and y < y0 + 78: uit.set_pixel(x - x0, y - y0, k)
	if hangt_:                                                  # het water druipt van haar staart
		for q: Array in [[90, 163, 2], [95, 161, 1], [100, 160, 2], [106, 158, 1], [112, 159, 2], [118, 153, 1], [124, 150, 1], [84, 154, 1], [133, 143, 1]]:
			for j in q[2] + 1: stip.call(q[0], q[1] - 2 + j, SCHUIM[mini(j, 1)])
			if q[2] > 1: stip.call(q[0] + 1, q[1], SCHUIM[1])
	var wijd := 21 if hangt_ else 26
	for x in range(110 - wijd, 111 + wijd):                    # een ring van schuim, waar ze uit kwam
		var u := (x + 0.5 - 110.0) / wijd
		var diep := 3.2 * sqrt(maxf(0.0, 1.0 - u * u))
		stip.call(x, roundi(WATER + 2 + diep), SCHUIM[0 if x % 7 < 4 else 1])
		if x % 5 != 0: stip.call(x, roundi(WATER + 2 - diep), SCHUIM[1 if x % 4 else 2])
	if not hangt_: for q: Array in [[86, 155], [91, 149], [96, 157], [126, 151], [131, 146], [134, 156], [121, 158], [88, 160], [130, 160], [101, 160], [116, 161]]:
		for j in 2: for i in 2: stip.call(q[0] + i, q[1] + j, SCHUIM[(i + j) % 2])
	return Art.Plaat.new(uit, x0 - 111, y0 - WATER)

# ------------------------------------------------------------------ klein

const BOOG := [Vector2(17, 8), Vector2(9, -13), Vector2(-4, -14), Vector2(-17, 8)]      ## zo springt ze, van rechts naar links, vanaf het voetpunt

static func springt(p := {}) -> Art.Plaat:
	var beeld: int = p.get("beeld", 0)
	var maat: float = p.get("maat", 1.0)
	var c := Curve2D.new()
	c.add_point(BOOG[0] * maat, Vector2.ZERO, (BOOG[1] - BOOG[0]) * maat)
	c.add_point(BOOG[3] * maat, (BOOG[2] - BOOG[3]) * maat, Vector2.ZERO)
	var heel := c.get_baked_length()
	var lijf := 23.0 * maat
	var neus := lerpf(8.0 * maat, heel + lijf - 8.0 * maat, beeld / 5.0)      # hier is haar neus op de boog
	var lijn := PackedVector2Array()                         # van haar neus naar haar staart
	for i in 13:
		var ver := neus - lijf * i / 12.0
		var op := c.sample_baked(clampf(ver, 0.0, heel))
		if ver > heel: op += Vector2(-0.35, 0.94) * (ver - heel)
		elif ver < 0.0: op += Vector2(0.35, 0.94) * -ver
		lijn.append(op)
	var v := Vel.new(Rect2i(-26, -26, 52, 40))
	var lang := _lengte(lijn)
	var langs := func(s: float) -> Array:
		var i := clampi(int(s * 12.0), 0, 11)
		var r := (lijn[i + 1] - lijn[i]).normalized()
		return [lijn[i].lerp(lijn[i + 1], s * 12.0 - i), r, Vector2(-r.y, r.x)]      # het punt, naar de staart toe, en de kant van haar rug
	var vin: Array = langs.call(0.5)
	var m := maat
	var rug := _rugkant(lijn)
	v.veelhoek([vin[0] - vin[1] * 2.4 * m + rug * 2.0 * m, vin[0] + vin[1] * 2.6 * m + rug * 6.4 * m, vin[0] + vin[1] * 3.2 * m + rug * 1.6 * m], RUG[3])
	var st: Array = langs.call(1.0)
	v.veelhoek([st[0] - st[1] * 3.0 * m, st[0] + st[1] * 3.6 * m + st[2] * 4.6 * m, st[0] + st[1] * 1.0 * m, st[0] + st[1] * 3.6 * m - st[2] * 4.6 * m], RUG[3])
	for y in range(-26, 14): for x in range(-26, 26):
		var s := _langs(Vector2(x + 0.5, y + 0.5), lijn, lang)
		var dik := maat * (1.1 if s.x < 0.12 else lerpf(2.6, 3.7, smoothstep(0.12, 0.35, s.x)) if s.x < 0.4 else lerpf(3.7, 0.9, smoothstep(0.4, 1.0, s.x)))
		if absf(s.y) > dik: continue
		var buik := s.y < -0.25 * dik
		v.zet(x, y, BUIK[1 if s.x > 0.6 else 0] if buik else RUG[1 if s.y > 0.35 * dik else 2])
	var oog: Array = langs.call(0.2)
	v.zet(floori(oog[0].x), floori(oog[0].y), OOG)
	var z: Array = langs.call(0.36)
	v.veelhoek([z[0] - z[1] * 1.0 * m, z[0] + z[1] * 4.2 * m - rug * 4.6 * m, z[0] + z[1] * 2.4 * m], RUG[4])
	if p.get("nacht", false): _naar_de_nacht(v.img)
	var los := Dak._omlijn(v.img)
	for y in los.get_height(): for x in los.get_width(): if y - 27 >= 0: los.set_pixel(x, y, Color(0, 0, 0, 0))      # onder de waterlijn
	for kant: int in [0, 1]:                                    # waar ze uit het water komt, en waar ze erin gaat
		if kant == 0 and beeld > 2 or kant == 1 and beeld < 4: continue
		var x := roundi((14.0 if kant == 0 else -14.0) * maat)
		var na: int = beeld if kant == 0 else 5 - beeld
		for i in range(roundi(-6 * maat), roundi(6 * maat) + 1): if i % 4 != 3 or na == 0: _stip(los, x + i, 0 if absi(i) > 4 * maat else 1, SCHUIM[0 if i % 3 else 1])
		if na < 2: for q: Array in [[-7, -3], [-5, -6 + na * 2], [6, -4], [4, -7 + na * 2], [8, -2]]: _stip(los, x + roundi(q[0] * maat), roundi(q[1] * maat), SCHUIM[0])
	if p.get("nacht", false): _naar_de_nacht(los)
	return Art.Plaat.new(los, -27, -27)

static func _naar_de_nacht(img: Image) -> void:
	var dag: Array = (RUG + BUIK + [OOG] + SCHUIM).map(func(k: Color) -> int: return k.to_rgba32())
	for y in img.get_height(): for x in img.get_width():
		var i := dag.find(img.get_pixel(x, y).to_rgba32())
		if i >= 0: img.set_pixel(x, y, NACHT[i])

static func _stip(img: Image, x: int, y: int, k: Color) -> void: img.set_pixel(clampi(x + 27, 0, img.get_width() - 1), clampi(y + 27, 0, img.get_height() - 1), k)

## Haar rug is de buitenkant van de boog: die wijst van het midden onder de boog af.
static func _rugkant(lijn: PackedVector2Array) -> Vector2:
	var r := (lijn[8] - lijn[4]).normalized()
	var opzij := Vector2(-r.y, r.x)
	return opzij if opzij.dot(lijn[6] - Vector2(0, 6)) > 0.0 else -opzij
