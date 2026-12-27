# SPDX-License-Identifier: GPL-3.0-or-later
class_name LetterFiguur
extends Node2D
## Een letter die leeft: hij heeft ogen, kijkt rond, stuitert en rekt. Hij heeft de vorm die het kind schrijft (kern/letters.json), en zijn puntjes zijn lichtjes.
## Zijn kop zit waar je begint met schrijven.
##   var l := LetterFiguur.maak("baa", 60.0)     hoog = hoe hoog een letter zonder stok is, in eenheden; het midden van de letter ligt op (0, 0)
##   LetterFiguur.maak("taa", 44.0, "begin")     smal, zoals hij vooraan in een woord staat
##   l.goud = false   l.lichtjes = false          nog bleek, met een leeg rondje waar zijn lichtje hoort
##   l.toont = 0                                  zijn lichtjes komen nog, een voor een: daarna 1, 2, 3. Er is dan ook geen leeg rondje te zien (Sien, die Sjien wordt)   -1 = gewoon, allemaal
##   l.lichtje_plek(0)                            waar zijn eerste lichtje hoort, in de maat van zijn ouder
##   l.doe("stuiter")   l.kijk_naar(p)   l.praat = true   await l.vlieg(naar, 0.6)

const PX := PixelVak.PX
const DIK := 10.5                      ## halve dikte van zijn lijn, in letterhonderdsten: net zo dik als in het tekenvlak
const DUUR := {"stuiter": 1.0, "rek": 1.1, "wiebel": 0.9, "zwaai": 1.4}
const EIGEN := {"alif": "rek"}         ## wat een letter uit zichzelf doet; de anderen stuiteren
## Zijn ogen zitten waar je begint met schrijven, en zijn mond daaronder. Bij Waaw en Miem zitten ze boven op hun dikke kop, en is hun mond onder het gat erin; bij Daal en Jaa zou zijn mond achter een oog
## zitten. Saad en Daad zijn een slak (verhaal 7): de lus is zijn huisje, en zijn kop komt aan het eind van zijn lijf weer omhoog. In een woord blijft zijn lijf thuis, en kijkt hij uit zijn huisje. De
## dikke Taa en Zaa zijn een trommel, met hun ogen erop. Zover langs zijn lijn: [ogen, mond].
const KOP := {"waaw_los": [0.22, 0.05], "daal_los": [0.1, 0.36], "jaa_los": [0.045, 0.15], "miem_los": [0.19, 0.45], "miem_begin": [0.25, 0.6],
	"saad_los": [0.94, 0.84], "saad_begin": [0.3, 0.47], "saad_midden": [0.47, 0.61], "saad_eind": [0.94, 0.85], "daad_los": [0.94, 0.84], "daad_begin": [0.3, 0.47], "daad_midden": [0.47, 0.61], "daad_eind": [0.94, 0.85],
	"taa_dik_los": [0.31, 0.52], "taa_dik_begin": [0.32, 0.56], "taa_dik_midden": [0.54, 0.67], "taa_dik_eind": [0.51, 0.68], "dhaa_dik_los": [0.31, 0.52], "dhaa_dik_begin": [0.32, 0.56], "dhaa_dik_midden": [0.54, 0.67], "dhaa_dik_eind": [0.51, 0.68]}
const OOG := Color("fffdf6")
const PUPIL := Color("3d2a38")

var letter := ""
var vorm := "los"
var hoog := 60.0
var vrij_boven := INF                  ## zoveel plaats is er boven hem, in eenheden. Is dat weinig, dan stuitert en rekt hij minder hoog: zijn ogen blijven in beeld
var praat := false
var lichtjes := true:                  ## heeft hij zijn lichtje al
	set(w):
		lichtjes = w
		queue_redraw()
var toont := -1:                       ## zoveel van zijn lichtjes zijn er al; -1 = allemaal
	set(w):
		toont = w
		queue_redraw()
var slaapt := false                    ## zijn ogen zijn dicht, en hij ligt stil (de opgerolde Taa) ...
var gluurt := false                    ## ... of een ervan is even open
var goud := true:                      ## false = nog bleek
	set(w):
		goud = w
		queue_redraw()

var _om := Rect2i()                    ## om de letter en zijn lichtjes heen, in kunstpixels; het midden is (0, 0) van de figuur
var _platen := {}
var _dicht: BitMap                     ## waar zijn plaatje niet doorzichtig is
var _punten := PackedVector2Array()
var _kop := Vector2.ZERO
var _mond := Vector2.ZERO
var _dik := 4                          ## halve dikte van de lijn
var _doet := ""
var _over := 0.0                       ## s: zo lang doet hij dat nog
var _t := 0.0
var _straks := randf_range(2.0, 6.0)   ## s: dan doet hij iets uit zichzelf
var _knip := randf_range(1.0, 4.0)     ## s: dan knippert hij
var _blik := Vector2(-0.4, 0.2)        ## waar hij heen kijkt, -1 tot 1 ...
var _wil := Vector2(-0.4, 0.2)
var _kijk := 1.0
var _doel := Vector2.INF               ## ... of naar dit punt op het scherm

static var _streken := {}

static func maak(letter_: String, hoog_ := 60.0, vorm_ := "los") -> LetterFiguur:
	var l := LetterFiguur.new()
	l.letter = letter_
	l.vorm = vorm_
	l.hoog = hoog_
	l.add_to_group("letterfiguur")                       # zo weet de regie waar er letters in beeld staan
	l._bouw()
	return l

## stuiter · rek · wiebel · zwaai
func doe(wat: String) -> void:
	_doet = wat
	_over = 0.0 if Hoofd.rust else DUUR[wat]

## Een punt op het scherm; Vector2.INF = weer rondkijken.
func kijk_naar(p: Vector2) -> void: _doel = p

## Waar hij staat, met zijn lichtjes, om (0, 0) heen.
func vlak() -> Rect2: return Rect2(Vector2(_om.size) * -0.5 * PX, Vector2(_om.size) * PX)

func lichtje_plek(i: int) -> Vector2: return position + (_punten[i] - _midden()) * PX * scale

## Hoeveel plaats hij nodig heeft, om (0, 0) heen: met zijn ogen, en als hij stuitert. `zwaait`: ook als hij zwaait.
func ruimte(zwaait := false) -> Rect2:
	var r := _dik + 2.0
	var k := Rect2(Vector2(_om.position), Vector2(_om.size)).merge(Rect2(_kop - Vector2(2.0 * r, r), Vector2(4.0 * r + 1.0, 2.0 * r)))
	var opzij := k.size.y * 0.24 if zwaait else k.size.x * 0.09
	return Rect2((k.position - _midden()) * PX, k.size * PX).grow_individual(opzij * PX, 0.0, opzij * PX, 0.0)

## Zit er op dit punt (om (0, 0) heen, in eenheden) iets van hem: zijn lijn, zijn ogen of een lichtje? Dan zie je niet wat erachter staat.
func bedekt(p: Vector2) -> bool:
	var q := p / PX + _midden()
	for m: Vector2 in Array(_punten) + [_kop - Vector2(_dik, 0.0), _kop + Vector2(_dik, 0.0)]: if q.distance_to(m) < _dik + 2.0: return true
	var hier := Vector2i((q - Vector2(_om.position) + Vector2(9, 9)).floor())
	return Rect2i(Vector2i.ZERO, _dicht.get_size()).has_point(hier) and _dicht.get_bitv(hier)

## Vliegt met een boog naar een plek (zoals `position`).
func vlieg(naar: Vector2, s: float) -> void:
	if Hoofd.rust or s <= 0.0:
		position = naar
		return
	var van := position
	var boog := minf(70.0, van.distance_to(naar) * 0.3)
	var tw := create_tween()
	tw.tween_method(func(x: float) -> void: position = van.lerp(naar, smoothstep(0.0, 1.0, x)) - Vector2(0.0, sin(x * PI) * boog), 0.0, 1.0, s)
	await tw.finished

# ------------------------------------------------------------------ de vorm

static var _gemaakt := {}              ## "baa 110" -> wat er voor die letter in die maat uitgerekend is

## Uitrekenen duurt op een trage telefoon een tiende tel per letter. Dus maar een keer: daarna, of als `vooruit()` van een hoofdstukje het al deed, staat hij er meteen.
func _bouw() -> void:
	var sleutel := "%s %s" % [letter, hoog] if vorm == "los" else "%s %s %s" % [letter, hoog, vorm]
	if not _gemaakt.has(sleutel):
		_reken_uit()
		_gemaakt[sleutel] = {"_om": _om, "_platen": _platen, "_dicht": _dicht, "_punten": _punten, "_kop": _kop, "_mond": _mond, "_dik": _dik}
	for naam: String in _gemaakt[sleutel]: set(naam, _gemaakt[sleutel][naam])

## De letter zoals je hem schrijft; heeft hij (nog) geen streken, dan de letter uit het lettertype, wat dikker.
func _reken_uit() -> void:
	if _streken.is_empty(): _streken = JSON.parse_string(FileAccess.get_file_as_string("res://kern/letters.json"))["letters"]
	var stukjes: Array[Rect2i] = []
	var teken := "%s_%s" % [letter, vorm if _streken.has("%s_%s" % [letter, vorm]) else "los"]
	if _streken.has(teken):
		var s := hoog / 102.0 / PX
		var lijn := PackedVector2Array()                     # langs de eerste streek, elke kunstpixel een punt
		_dik = maxi(3, roundi(DIK * s))
		for l in Schrijver.lees(_streken[teken]):
			if l.size() == 1:
				_punten.append(l[0] * s)
				continue
			var k := Schrijver.kader([l])
			for i in l.size(): l[i] = Vector2(k.get_center().x if k.size.x < 8.0 else l[i].x, l[i].y) * s      # Alif staat kaarsrecht
			var p := Schrijver.verdeel(l, maxi(2, ceili(Schrijver.lengte(l))))
			for q in p: _stip(stukjes, q)
			if lijn.is_empty(): lijn = p
		_zet_gezicht(teken, lijn)
	else:
		var s := Schrift.letter(letter)
		var maat := roundi(hoog * 1.7 / PX)
		_dik = maxi(3, roundi(DIK * hoog / 102.0 / PX))
		for r in s.strepen(0, maat): stukjes.append(r.grow(1))
		_punten = s.lichtjes(0, maat)
		var top := stukjes[0]
		for r in stukjes: if r.end.x - r.position.y * 1.5 > top.end.x - top.position.y * 1.5: top = r
		_kop = _midden_op(stukjes, top.get_center().x, top.position.y + _dik)
		_mond = _midden_op(stukjes, _kop.x, _kop.y + _dik * 2.3)
	_om = stukjes[0]
	for r in stukjes: _om = _om.merge(r)
	for p in _punten: _om = _om.merge(Rect2i(Vector2i(p.floor()), Vector2i.ONE).grow(_dik + 2))
	_om = _om.grow(2)
	var ruim := _om.grow(9)
	for soort: String in ["goud", "bleek"]:
		var b := Schrift.relief(stukjes, ruim, Schrift.STIJL[soort])
		b[0].blit_rect_mask(b[1], b[1], Rect2i(Vector2i.ZERO, ruim.size), Vector2i.ZERO)
		_platen[soort] = ImageTexture.create_from_image(b[0])
		if soort == "goud":
			_dicht = BitMap.new()
			_dicht.create_from_image_alpha(b[0], 0.5)
	_platen["gloed"] = ImageTexture.create_from_image(Schrift.gloed(stukjes, ruim))

## Waar zijn ogen en zijn mond komen, langs deze lijn met op elke kunstpixel een punt.
func _zet_gezicht(teken: String, lijn: PackedVector2Array) -> void:
	var kop := roundi(_dik * 1.4)
	while kop < mini(_dik * 3, lijn.size() - 1) and _raakt(lijn[kop]): kop += 1      # zijn ogen zitten niet voor een lichtje
	var plek: Array = [kop, kop + roundi(_dik * 2.3)] if not KOP.has(teken) else KOP[teken].map(func(d: float) -> int: return roundi(lijn.size() * d))
	_kop = lijn[mini(plek[0], lijn.size() - 1)]
	_mond = lijn[mini(plek[1], lijn.size() - 1)]

func _raakt(kop: Vector2) -> bool:
	for p in _punten: if absf(p.x - kop.x) < _dik * 3 + 5 and absf(p.y - kop.y) < _dik * 2 + 5: return true
	return false

## Het midden van de letter op regel y, zo dicht mogelijk bij x.
static func _midden_op(stukjes: Array[Rect2i], x: float, y: float) -> Vector2:
	var uit := Vector2(INF, y)
	for r in stukjes: if y >= r.position.y and y < r.end.y and absf(r.get_center().x - x) < absf(uit.x - x): uit.x = r.get_center().x
	return uit if uit.x != INF else Vector2(x, y)

func _stip(stukjes: Array[Rect2i], p: Vector2) -> void:
	for y in range(-_dik, _dik + 1):
		var half := int(sqrt((_dik + 0.35) * (_dik + 0.35) - y * y))
		stukjes.append(Rect2i(int(floorf(p.x)) - half, int(floorf(p.y)) + y, 2 * half + 1, 1))

# ------------------------------------------------------------------ bewegen

func _process(delta: float) -> void:
	if Hoofd.rust or not is_visible_in_tree(): return
	_t += delta
	_over = maxf(0.0, _over - delta)
	_straks -= delta
	if _straks < 0.0:
		_straks = randf_range(4.0, 7.0)
		if _over <= 0.0 and not praat and not slaapt: doe(EIGEN.get(letter, "stuiter"))
	_knip -= delta
	if _knip < -0.13: _knip = randf_range(1.8, 4.5)
	_kijk -= delta
	if _kijk < 0.0:
		_kijk = randf_range(0.8, 2.6)
		_wil = Vector2(randf_range(-1.0, 1.0), randf_range(-0.6, 0.8)).limit_length(1.0)
	if _doel != Vector2.INF: _wil = ((_doel - to_global((_kop - _midden()) * PX)) / 60.0).limit_length(1.0)
	_blik = _blik.lerp(_wil, 1.0 - exp(-delta * 9.0))
	queue_redraw()

func _midden() -> Vector2: return Vector2(_om.position) + Vector2(_om.size) * 0.5

## Hoe hij nu staat: omhoog (kunstpixels), breed en hoog (1 = gewoon), en scheef.
func _houding() -> Array:
	var x: float = 1.0 - _over / DUUR[_doet] if _over > 0.0 else 1.0
	if slaapt and x >= 1.0: return [0.0, Vector2(1.0, 1.0 + sin(_t * 2.2) * 0.02), 0.0]      # hij ademt
	var op := sin(_t * 1.9) * 0.9
	if x >= 1.0: return [op, Vector2.ONE, 0.0]
	var weg := 1.0 - x
	match _doet:
		"stuiter":
			var h := absf(sin(x * PI * 3.0)) * sqrt(weg)
			var plat := (1.0 - absf(sin(x * PI * 3.0))) * weg
			return [-minf(h * hoog * 0.42, vrij_boven / PX), Vector2(1.0 + plat * 0.16, 1.0 - plat * 0.2), 0.0]
		"rek":
			var r := minf(sin(minf(1.0, x * 1.5) * PI) * 0.34 - sin(maxf(0.0, x - 0.66) * PI * 6.0) * 0.07 * weg * 3.0, vrij_boven / PX / _om.size.y)
			return [0.0, Vector2(1.0 - r * 0.3, 1.0 + r), 0.0]
		"wiebel": return [op, Vector2.ONE, sin(x * TAU * 3.0) * 0.17 * weg]
	return [op, Vector2.ONE, sin(x * TAU * 2.0) * 0.24 * sin(x * PI)]

# ------------------------------------------------------------------ tekenen

func _draw() -> void:
	if _platen.is_empty(): return
	var h := _houding()
	var voet := Vector2(_midden().x, _om.end.y)              # hij stuitert, rekt en zwaait vanaf zijn voet
	draw_set_transform((voet - _midden() + Vector2(0.0, h[0])) * PX, h[2], h[1] * PX)
	var hier := Vector2(_om.position) - Vector2(9, 9) - voet
	if goud: draw_texture(_platen["gloed"], hier, Color(1, 1, 1, 0.45 + 0.1 * sin(_t * 2.1)))
	draw_texture(_platen["goud" if goud else "bleek"], hier)
	for i in _punten.size() if toont < 0 else mini(toont, _punten.size()):
		var leeg: ImageTexture = Schrift.lichtje(_dik + 1)["leeg"]
		if lichtjes: Schrift.teken_lichtje(self, _punten[i].floor() - voet, _dik + 1, _t + i * 1.3)
		else: draw_texture(leeg, _punten[i].floor() - voet - (leeg.get_size() * 0.5).floor())
	_teken_gezicht((_kop - voet).floor(), (_mond - voet).floor())

## De opgerolde Taa slaapt met zijn gezicht onderaan op zijn rondje: ogen boven op zijn kop zouden het gat vullen, en dan is hij geen letter meer.
func _teken_slaapgezicht() -> void:
	var m := (Vector2(_om.position.x + _om.size.x * 0.5, _om.end.y - _dik) - Vector2(_midden().x, _om.end.y)).floor()
	for kant: float in [-1.0, 1.0]:
		var o := m + Vector2(kant * (_dik + 1.0), -1.0)
		if gluurt and kant > 0.0:
			_rond(o, 3, Schrift.STIJL["goud"]["rand"])
			_rond(o, 2, OOG)
			_rond(o, 1, PUPIL)
		else: for x in range(-2, 3): draw_rect(Rect2(o + Vector2(x, 1.0 if absi(x) < 2 else 0.0), Vector2.ONE), PUPIL)
	draw_rect(Rect2(m + Vector2(0, 2), Vector2.ONE), PUPIL)

func _teken_gezicht(kop: Vector2, mond: Vector2) -> void:
	if slaapt and letter == "marboeta": return _teken_slaapgezicht()
	var r := _dik + 1
	var rand: Color = Schrift.STIJL["goud" if goud else "bleek"]["rand"]
	for kant: float in [-1.0, 1.0]:
		var m := kop + Vector2(kant * r + (0.0 if kant < 0.0 else 1.0), 0.0)
		_rond(m, r + 1, rand)
		if (slaapt and not (gluurt and kant > 0.0)) or not slaapt and _knip < 0.0 and not Hoofd.rust:                     # knipper
			_rond(m, r, Schrift.STIJL["goud" if goud else "bleek"]["vol"])
			for x in range(-r + 1, r): draw_rect(Rect2(m + Vector2(x, 1.0 + roundf((1.0 - float(x * x) / (r * r)) * 1.6)), Vector2.ONE), PUPIL)
			continue
		_rond(m, r, OOG)
		var p := m + (_blik * (r * 0.42)).round()
		var q := maxi(2, roundi(r * 0.62))
		_rond(p, q, PUPIL)
		draw_rect(Rect2(p + Vector2(-q * 0.6, -q * 0.6).round(), Vector2.ONE * maxf(1.0, roundf(q * 0.5))), Color.WHITE)
		draw_rect(Rect2(p + Vector2(q * 0.35, q * 0.35).round(), Vector2.ONE), Color(1, 1, 1, 0.7))
	var lach := maxi(2, roundi(_dik * 0.45))
	if praat and int(_t * 7.0) % 2 == 0: _rond(mond, lach, PUPIL)
	else: for x in range(-lach, lach + 1): draw_rect(Rect2(mond + Vector2(x, -1.0 if absi(x) == lach else 0.0), Vector2.ONE), PUPIL)

func _rond(m: Vector2, r: int, kleur: Color) -> void:
	var t := Schrift.rondje(r, kleur)
	draw_texture(t, m - Vector2(r, r))
