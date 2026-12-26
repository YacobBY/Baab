# SPDX-License-Identifier: GPL-3.0-or-later
class_name Toeter
extends Control
## De koperen toeter van het dak, van dichtbij, met zijn leitje eronder. Knijp je in de blauwe bal, dan zegt hij wat erop staat: een letter met een a-streepje is een korte stoot
## ("ra!"), met Alif erachter een lange ("naaa!"). Zonder streepje komt er alleen lucht uit.
##   var t := Toeter.new()      t.size = ..       add_child(t)
##   t.zet("raa")                                 Raa op het leitje, nog zonder streepje     t.zet("noen", true) = Noen met Alif erachter     t.maak_leeg() = niets
##   t.zet("baa", false, ["kaal"], "krul")        hetzelfde met een ander klinkerteken: de oe-krul (met Waaw erachter) of het i-streepje (met Jaa)
##   t.zet("baa", false, ["kaal"], "streepje", ["streepje", "krul"])      het kind kiest zelf: er is plaats voor allebei
##   t.vlak.vraag_streepje(0, "gleuf")            het leitje is een tekenvlak (ui/tekenvlak.gd)
##   t.zet("laam", false, ["kaal"], "rondje")     met een rondje zegt een letter alleen zichzelf. En t.zet("alif", ...) is Alif vooraan, met zijn vogeltje: "a!"
##   t.pfff()      t.stoot("ra", false)      t.pufje("l")           alleen het beeld en het geluid van de hoorn; de stem doet de regie
signal getikt()                        ## een tik op de hoorn of de bal
signal klaar()                         ## een tik op het vinkje: het kind is uitgespeeld

const PX := PixelVak.PX
const HOORN := Vector2i(150, 82)       ## kunstpixels
const MOND := Vector2(33, 31)          ## midden van de beker, op de plaat van de hoorn
const BAL := Vector2(124, 61)          ## hier zit de bal aan de buis
const KOPER := {"rand": Color("4f2418"), "diep": Color("a4552b"), "vol": Color("d98a4b"), "licht": Color("f4c08a"), "glans": Color("fff3dc"), "binnen": Color("33150f"), "keel": Color("6d3420")}
const RUBBER := {"rand": Color("1d3557"), "diep": Color("3a6ea8"), "vol": Color("5a94d2"), "licht": Color("8fc0ec"), "glans": Color("e8f5ff")}
const HOUT := {"rand": Color("4a2c1c"), "diep": Color("8a5a33"), "vol": Color("a9713f"), "licht": Color("cf9a62")}
const KORT := 0.5                      ## s
const LANG := 1.5
const ZACHT := -9.0                    ## dB: 's nachts knijpt het kind zachtjes in de bal, want er slaapt iemand ...
const ZACHT_STEM := -5.0               ## ... en wat hij zegt klinkt ook zachter, maar je verstaat het nog

var vlak := TekenVlak.new()
var keus: Array = []                   ## uit deze klinkertekens kiest het kind zelf
var zacht := false                     ## het is nacht
var _hoorn := Node2D.new()
var _stoot := 0.0                      ## s: zo lang toetert hij nog ...
var _duur := KORT                      ## ... van zoveel
var _lucht := 0.0                      ## s: pfff
var _puft := false                     ## ... en er komt een letter mee
var _zegt := ""                        ## wat er uit de beker komt
var _straks := []                      ## [over zoveel s, geluid, hoe hard]
var _t := 0.0

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vlak.stijl = "lei"
	add_child(vlak)
	add_child(_hoorn)
	_hoorn.draw.connect(_teken)
	resized.connect(_leg)
	ready.connect(_leg)

## De hoorn boven, en het leitje eronder, zo groot als kan.
func _leg() -> void:
	var hoog := hoorn_hoog()
	vlak.position = Vector2(0.0, hoog - 10.0).round()
	vlak.size = Vector2(size.x, size.y - hoog + 10.0).round()
	_hoorn.position = Vector2(size.x - (HOORN.x * 0.5 - 2.0) * _maat() - 8.0, hoog - 2.0).round()      # links blijft er plaats voor wat hij zegt

## Past het niet ruim, dan is de hoorn kleiner: het leitje gaat voor.
func hoorn_hoog() -> float: return clampf(size.y - 330.0, 84.0, HOORN.y * PX * 1.5 + 6.0)
func _maat() -> float: return (hoorn_hoog() - 6.0) / HOORN.y

func zet(letter: String, lang := false, standen := ["kaal", "goud"], klinker := "streepje", keus_: Array = []) -> void:
	keus = keus_
	vlak.leg_bord(Schrift.klank(letter, lang, klinker), standen.slice(0, 2 if lang else 1), {"heel": true, "klinkers": keus})

func maak_leeg() -> void: vlak.haal_bord_weg()

## Een vinkje op de hoek van het leitje, voor als het kind er zelf mee speelt.
func zet_vinkje() -> void:
	var k := Paneel.Knopje.maak("toeter_klaar", "sluit")
	k.pressed.connect(func() -> void: klaar.emit())
	add_child(k)
	var leg := func() -> void: k.position = Vector2(-4.0, vlak.position.y - 16.0)
	resized.connect(leg)
	leg.call()

# ------------------------------------------------------------------ toeteren

## Er zit geen klank in een letter zonder streepje.
func pfff() -> void:
	_lucht = 0.9
	_puft = false
	TekenVlak.klink("toeter_pfff", ZACHT if zacht else 0.0)

## Een letter met een rondje: hij stoot niet, er komt een pufje, en daarin zweeft klein wat hij zegt ("l").
func pufje(zegt: String) -> void:
	pfff()
	_zegt = zegt
	_puft = zegt != ""

## `db`: klinkt er een stem overheen, dan zakt al het andere (ONDER_STEM in kern/geluid.gd). Met 6 erbij hoor je de hoorn er net onder. `na`: zoveel s later begint
## hij te klinken: met een stem erbij op de klinker (Geluid.KLINKER_S).
func stoot(zegt: String, lang: bool, db := 0.0, na := 0.0) -> void:
	_zegt = zegt
	_duur = LANG if lang else KORT
	_stoot = _duur
	_straks = [na, "toeter_lang" if lang else "toeter_kort", db + (ZACHT if zacht else 0.0)]
	_klink(0.0)

func _klink(dt: float) -> void:
	if _straks.is_empty(): return
	_straks[0] -= dt
	if _straks[0] > 0.0: return
	TekenVlak.klink(_straks[1], _straks[2])
	_straks = []

func _process(delta: float) -> void:
	_t += delta
	_klink(delta)
	var was := _stoot + _lucht
	_stoot = maxf(0.0, _stoot - delta)
	_lucht = maxf(0.0, _lucht - delta)
	if was > 0.0 or int(_t * 12.0) != int((_t - delta) * 12.0): _hoorn.queue_redraw()

## Waar je op de hoorn tikt, op dit vlak.
func hoorn_vlak() -> Rect2: return Rect2(_hoorn.position - Vector2(HOORN.x * 0.5, HOORN.y) * _maat(), Vector2(HOORN) * _maat())

func _gui_input(e: InputEvent) -> void:
	accept_event()
	if Scherm.is_tik(e) and hoorn_vlak().has_point(e.position): getikt.emit()

# ------------------------------------------------------------------ tekenen

func _teken() -> void:
	var m := _maat()
	var x := 1.0 - _stoot / _duur if _stoot > 0.0 else 1.0
	var bol := sin(minf(1.0, x * (4.0 if _duur == LANG else 2.0)) * PI * 0.5) * (1.0 - smoothstep(0.72, 1.0, x)) * (0.4 if zacht else 1.0) if _stoot > 0.0 else 0.0      # hij zwelt op zolang hij toetert
	var tril := Vector2(sin(_t * 61.0), cos(_t * 53.0)) * 1.4 * bol
	var zakt := -3.0 * sin(clampf(_lucht / 0.9, 0.0, 1.0) * PI)
	var nul := Transform2D(-0.05 * bol, Vector2(m, m) * (1.0 + 0.07 * bol), 0.0, (tril + Vector2(0.0, zakt)) * PX)
	var knijp := maxf(smoothstep(0.0, 0.07 / _duur, x) * (1.0 - smoothstep(0.75, 1.0, x)) if _stoot > 0.0 else 0.0, 0.8 * sin(clampf(_lucht / 0.9, 0.0, 1.0) * PI))      # iemand knijpt in de bal
	_hoorn.draw_set_transform_matrix(nul * Transform2D(0.0, Vector2(1.0 - 0.3 * knijp, 1.0 - 0.12 * knijp), 0.0, BAL - Vector2(HOORN.x * 0.5, HOORN.y)))
	_hoorn.draw_texture(_bal(), Vector2(-1.0, -_bal().get_height() * 0.5))
	_hoorn.draw_set_transform_matrix(nul)
	_hoorn.draw_texture(_plaat(), Vector2(-HOORN.x * 0.5, -HOORN.y))
	var beker := MOND - Vector2(HOORN.x * 0.5, HOORN.y)
	if _lucht > 0.0: _teken_lucht(beker, 1.0 - _lucht / 0.9)
	if _stoot > 0.0: _teken_golven(beker, x)
	_hoorn.draw_set_transform(Vector2.ZERO)
	if _stoot > 0.0 and _zegt != "": _teken_klank(beker * m, x)
	elif _lucht > 0.0 and _puft: _teken_klank(beker * m + Vector2(-26.0, -10.0) * (1.0 - _lucht / 0.9) * m, 0.45 * sin(clampf(_lucht / 0.9, 0.0, 1.0) * PI))

## Een paar wolkjes die meteen weer zakken.
func _teken_lucht(p: Vector2, x: float) -> void:
	for laag: Array in [[1, Color("8b83a6")], [0, Color("f7f3fb")]]: for i in 7:
		var d := clampf(x * 1.35 - i * 0.07, 0.0, 1.0)
		if d <= 0.0 or d >= 1.0: continue
		var q := p + Vector2(4.0 - d * (44.0 - i * 4.0), -9.0 + (i * 5) % 19 + d * d * 26.0)
		var r := maxi(1, int((3 + (i * 3) % 5) * (1.0 - d * 0.6))) + int(laag[0])
		_hoorn.draw_texture(Schrift.rondje(r, laag[1]), (q - Vector2(r, r)).round(), Color(1, 1, 1, 1.0 - d * d))

## Bogen geluid, steeds groter; bij een lange stoot blijven ze komen.
func _teken_golven(p: Vector2, x: float) -> void:
	for i in 4:
		var d := fposmod(x * _duur * 2.4 - i * 0.25, 1.0)
		if x * _duur * 2.4 < i * 0.25: continue
		var r := 30.0 + d * (14.0 if zacht else 34.0)
		var n := 9 + int(d * 8.0)
		for k in range(-n, n + 1):
			var h := PI * 1.14 + k * 0.055
			_hoorn.draw_rect(Rect2((p + Vector2(14, 6) + Vector2.from_angle(h) * r).round(), Vector2(2, 2)), Color(Bord.KLANK, (1.0 - d) * (1.0 - smoothstep(0.8, 1.0, x))))

## Wat hij zegt komt als een hokje uit de beker: een korte klank is een klein hokje, een lange klank wordt steeds breder.
func _teken_klank(p: Vector2, x: float) -> void:
	var lang := _duur == LANG
	var groei := smoothstep(0.0, 0.5 if not lang else 0.25, x)
	var hoog := 40.0
	var f := Stijl.LEES_VET
	var maat := 30
	var kaal := f.get_string_size(_zegt, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x
	var b := kaal + 18.0
	if lang: b *= 1.0 + 0.5 * smoothstep(0.1, 0.75, x)
	var m := p + Vector2(-20.0 - b * 0.5, -6.0) * groei
	m.x = maxf(m.x, -_hoorn.position.x + b * 0.5 * groei)      # nooit voorbij de rand
	var vak := Rect2((m - Vector2(b, hoog) * 0.5 * groei).round(), (Vector2(b, hoog) * groei).round())
	if vak.size.y < 14.0: return
	PixelVak._vorm(_hoorn.get_canvas_item(), vak, Bord.KLANK, 4)
	PixelVak._vorm(_hoorn.get_canvas_item(), vak.grow(-2.0 * PX), Stijl.PAPIER, 3)
	var s := maxf(groei, 0.5)                                # de letters zelf blijven een maat: voor elke andere zou de motor een nieuw vel maken (ui/bord.gd, MATEN)
	var y := vak.get_center().y + (f.get_ascent(maat) - f.get_descent(maat)) * 0.5 * s
	var los := (vak.size.x - 18.0 * groei - kaal * groei) / _zegt.length()      # bij een lange klank gaan de letters uit elkaar
	var hier := vak.position.x + 9.0 * groei + los * 0.5
	for c in _zegt:
		_hoorn.draw_set_transform(Vector2(hier, y), 0.0, Vector2(s, s))
		_hoorn.draw_string(f, Vector2.ZERO, c, HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Bord.KLANK)
		hier += f.get_string_size(c, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x * s + los
	_hoorn.draw_set_transform(Vector2.ZERO)

static var _beeld: ImageTexture
## De hoorn: een buis die naar de beker toe steeds wijder wordt, uit schijven, met het licht van linksboven; net als de gouden letters. Hij ligt op een blokje hout.
static func _plaat() -> ImageTexture:
	if _beeld != null: return _beeld
	var b := Image.create_empty(HOORN.x, HOORN.y, false, Image.FORMAT_RGBA8)
	for y in range(62, HOORN.y):                             # het blokje: van onderen breder
		var half := 11 + (y - 62) / 2
		for x in range(101 - half, 102 + half): b.set_pixel(x, y, HOUT["rand"] if absi(x - 101) == half or y == HOORN.y - 1 else HOUT["licht"] if x - 101 < 3 - half else HOUT["diep"] if x - 101 > half - 5 or y > HOORN.y - 5 else HOUT["vol"])
	var as_ := PackedVector2Array()
	var bocht := [Vector2(124, 61), Vector2(114, 61), Vector2(101, 59), Vector2(80, 51), Vector2(57, 41), Vector2(36, 32)]
	for i in bocht.size() - 1:
		for k in 16: as_.append((bocht[i] as Vector2).cubic_interpolate(bocht[i + 1], bocht[maxi(i - 1, 0)], bocht[mini(i + 2, bocht.size() - 1)], k / 16.0))
	var wijd := func(t: float) -> float: return 4.6 + 3.2 * t + 21.0 * pow(t, 3.4)
	for laag: Array in [["rand", 1.0, 1.5, 0.0], ["diep", 1.0, 0.0, 0.0], ["vol", 0.86, 0.0, 0.12], ["licht", 0.52, 0.0, 0.36], ["glans", 0.16, 0.0, 0.52]]:
		for i in as_.size():
			var t := float(i) / (as_.size() - 1)
			var r: float = wijd.call(t)
			if laag[0] != "glans" or t > 0.06: TekenLicht._stempel(b, maxi(1, roundi(r * laag[1] + laag[2])), KOPER[laag[0]], Vector2i(as_[i] - Vector2(r, r) * laag[3] * 0.7))
	for t: float in [0.02, 0.26, 0.6]:                       # banden om de buis; de eerste houdt de bal vast
		var i := int(t * (as_.size() - 1))
		var langs := (as_[i + 1] - as_[i]).normalized()
		var r: float = wijd.call(t) + 1.5
		for k in range(-int(r * 2.0), int(r * 2.0) + 1):
			var s := k * 0.5 / r                                 # -1 = de bovenkant
			var kleur: Color = KOPER["rand"] if absf(s) > 0.9 else KOPER["glans"] if s > -0.62 and s < -0.2 else KOPER["licht"] if s < 0.25 else KOPER["vol"]
			for d in 5: b.set_pixelv(Vector2i(as_[i] + langs.orthogonal() * k * 0.5 + langs * (d - 2)), KOPER["rand"] if d in [0, 4] else kleur)
	var uit: Vector2 = (bocht[-1] - bocht[-2]).normalized()
	for y in HOORN.y: for x in 80:                           # de beker: je kijkt er schuin in, en voor de rand is er niets meer
		var q := Vector2(x + 0.5, y + 0.5) - MOND
		var e := Vector2(q.dot(uit) / 11.5, q.dot(uit.orthogonal()) / 30.5).length()
		if e < 1.0: b.set_pixel(x, y, KOPER["rand"] if e > 0.955 else KOPER["glans"] if e > 0.86 and q.y < -4.0 else KOPER["licht"] if e > 0.84 else KOPER["diep"] if e > 0.76 else KOPER["keel"] if e > 0.5 else KOPER["binnen"])
		elif q.dot(uit) > 0.0: b.set_pixel(x, y, Color.TRANSPARENT)
	_beeld = ImageTexture.create_from_image(b)
	return _beeld

static var _rubber: ImageTexture
## De blauwe bal van rubber.
static func _bal() -> ImageTexture:
	if _rubber != null: return _rubber
	const R := 12
	var b := Image.create_empty(R * 2 + 3, R * 2 + 3, false, Image.FORMAT_RGBA8)
	var m := Vector2i(R + 1, R + 1)
	for laag: Array in [["rand", 12, 0], ["diep", 11, 0], ["vol", 9, 1], ["licht", 5, 3], ["glans", 1, 5]]: TekenLicht._stempel(b, laag[1], RUBBER[laag[0]], m - Vector2i(laag[2], laag[2]))
	_rubber = ImageTexture.create_from_image(b)
	return _rubber
