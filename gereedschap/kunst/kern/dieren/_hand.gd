# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## De hand van Yara van dichtbij, met haar twee jojo's eronder: dat is Jaa. Haar arm komt van rechts het beeld in, haar duim is het bochtje bovenin, haar vingers zijn de diepe kom, en
## de jojo's hangen waar zijn twee lichtjes horen. Gemaakt met dezelfde ronde vormen als zijzelf, veel groter, in een vlak dat recht naar wie kijkt staat.
##   Hand.maak(false)      [plaatje, dx, dy]; true = de jojo's gloeien. (0, 0) is het punt midden tussen de jojo's, onderaan
##   Hand.punten()         waar de letter ligt, vanaf (0, 0): voor <plek>.json, en voor de proef die Jaa eroverheen legt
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

const VACHT := Color("#FFF0DC")
const WIT := Color("#FFFDF8")
const KUSSEN := Color("#F5AEB4")
const TOUW := Color("#8C6B66")
const GOUD := {"d": Color("#D98F2B"), "b": Color("#FFD35A"), "l": Color("#FFF0A8"), "w": Color("#FFFFFF")}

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
	# de arm, van rechts, met een rossige vlek, en de palm
	_buis([[340, 104, 30, 0], [250, 106, 30, 0], [192, 92, 29, 0], [153, 62, 28, 0], [141, 26, 25, 0]], VACHT, "hand", 4.0)
	for q: Array in [[256, 118, 24], [282, 104, 26], [238, 98, 13], [300, 126, 20]]: _kleur(_q(q[0], q[1], _r(28)), Vector3.ONE * _r(q[2]), Yara.ORANJE, "hand")
	for q: Array in [[130, 14, 60], [166, 44, 26]]: _kleur(_q(q[0], q[1]), Vector3.ONE * _r(q[2]), WIT, "hand")
	# de vingers: de voorste volgt de letter, de andere komen er binnen de kom achter vandaan
	_buis([[108, 2, 15, -7], [80, -4, 14, -7], [60, 8, 13, -7], [57, 30, 12, -7], [63, 45, 11, -7]], WIT, "vinger3", 3.0)
	_buis([[118, -2, 16, -3.5], [78, -14, 15, -3.5], [46, -4, 14, -3.5], [37, 22, 13, -3.5], [44, 50, 12, -3.5]], WIT, "vinger2", 3.0)
	_buis([[142, 6, 24, 0], [112, -11, 18, 0], [84, -20, 15.5, 0], [56, -21, 14.5, 0], [29, -13, 14, 0], [16, 12, 14, 0], [18, 36, 13.5, 0], [27, 54, 12.5, 0]], WIT, "hand", 4.0)
	# roze kussentjes op de toppen die je van binnen ziet
	_kleur(_q(74, 42, -5), Vector3.ONE * _r(11), KUSSEN, "vinger3")
	_kleur(_q(57, 47, -1), Vector3.ONE * _r(10), KUSSEN, "vinger2")
	# de duim
	_buis([[150, 66, 24, 2], [130, 53, 19, 3], [114, 45, 16.5, 3]], WIT, "duim", 4.0)
	# de touwtjes zitten om haar voorste vinger
	for q: Array in PUNTJES: _vlek.append([Transform3D(Basis(RECHTS, OP, NAAR), _q(q[0], -18)).affine_inverse(), Vector3(0.44, 9.0, 40), TOUW, "hand"])
	Zet.zonder_kop(self)

func _gezicht(_img: Image, _z: Dictionary, _o: Vector2i, _spiegel: bool) -> void: pass

# ------------------------------------------------------------------ op het vel

static func _letter(q: Array) -> Vector2: return Vector2(q[0], -q[1]) * S
static func _nul() -> Vector2: return _letter([(PUNTJES[0][0] + PUNTJES[1][0]) / 2.0, PUNTJES[0][1]]) + Vector2(0, JOJO + 1)

static func maak(gloeit: bool) -> Array:
	var h := new()
	h.C = {"b": VACHT, "l": WIT, "d": VACHT, "e": KUSSEN}
	h.geg = {"kleuren": h.C}
	h._bouw("rust")
	var pl: Art.Plaat = h._teken(h._kijk(0), 0, false)
	var o: Vector3 = h._naar(h._q(0, 0), 0)
	var uit := Rect2i(-120, -175, 290, 180)                     # vanaf (0, 0) van de letterlijn is dat ruim genoeg
	var img := Image.create_empty(uit.size.x, uit.size.y, false, Image.FORMAT_RGBA8)
	var nul := _nul()
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i((Vector2(pl.dx, pl.dy) - Vector2(o.x, o.y) - nul).round()) - uit.position)
	for q: Array in PUNTJES: _jojo(img, Vector2i((_letter(q) - nul).round()) - uit.position, Vector2i((_letter([q[0], -30]) - nul).round()) - uit.position, gloeit)
	return [img, uit.position.x, uit.position.y]

## Een jojo, recht van voren, aan zijn touwtje. Gloeit hij, dan is hij van goud, met een zachte krans eromheen.
static func _jojo(img: Image, m: Vector2i, touw: Vector2i, gloeit: bool) -> void:
	var kl: Dictionary = GOUD if gloeit else Yara.JOJO
	if gloeit:
		for y in range(-JOJO - 9, JOJO + 10):
			for x in range(-JOJO - 9, JOJO + 10):
				var af := Vector2(x, y).length() - JOJO
				var p := m + Vector2i(x, y)
				if af < 0.0 or af > 8.5 or not Rect2i(Vector2i.ZERO, img.get_size()).has_point(p): continue
				var sterk := 0.42 if af < 3.0 else 0.24 if af < 6.0 else 0.10
				var was := img.get_pixelv(p)
				img.set_pixelv(p, Color(was.lerp(Color("#FFE38A"), sterk), 1.0) if was.a > 0.5 else Color(Color("#FFE38A"), sterk))
	var y0 := m.y - JOJO                                     # van onder haar vinger naar de jojo
	while y0 > touw.y and img.get_pixel(m.x, y0).a < 0.95: y0 -= 1
	for y in range(y0, m.y): for x: int in [0, 1]: img.set_pixel(m.x + x - 1, y, TOUW if x == 0 else TOUW.lightened(0.22))
	for y in range(-JOJO, JOJO + 1):
		for x in range(-JOJO, JOJO + 1):
			var r := Vector2(x, y).length()
			if r > JOJO + 0.3: continue
			var licht := (x - y) / float(JOJO)
			var k: Color = kl["d"] if r > JOJO - 1.2 or absf(r - 7.0) < 0.5 else kl["b"] if r > 7.0 else kl["l"] if r > 3.2 else kl["w"]
			if r <= JOJO - 1.2 and r > 7.5: k = k.lerp(Color.WHITE, 0.30) if licht > 0.75 else k.lerp(kl["d"], 0.30) if licht < -0.75 else k
			img.set_pixel(m.x + x, m.y + y, k)

## Waar de letter ligt, vanaf (0, 0) van de plaat: `vak` = [x, y, breed, hoog], waar Jaa met zijn twee lichtjes precies overheen past (tel er in <plek>.json `hand.wie` bij op);
## `jojos` = het midden van elke jojo; `nul` en `schaal`: van letterhonderdsten naar kunstpixels.
static func punten() -> Dictionary:
	var om := Rect2(_letter(JAA[0]), Vector2.ZERO)
	for q: Array in JAA: om = om.expand(_letter(q))
	om = om.grow(DIK * S)
	for q: Array in PUNTJES: om = om.merge(Rect2(_letter(q), Vector2.ZERO).grow(DIK * S + 2.0))
	om = Rect2(om.position - _nul(), om.size).grow(2.0)
	return {"vak": [roundi(om.position.x), roundi(om.position.y), roundi(om.size.x), roundi(om.size.y)], "schaal": S, "nul": [-_nul().x, -_nul().y], "jojos": PUNTJES.map(func(q: Array) -> Array: return [roundi(_letter(q).x - _nul().x), roundi(_letter(q).y - _nul().y)])}
