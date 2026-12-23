# SPDX-License-Identifier: GPL-3.0-or-later
class_name TekenVlak
extends Control
## Hier schrijft het kind een letter, met een vinger, een muis of een pen. De vinger giet licht: de letter is een gleuf in het hout die volloopt, of het kind
## schrijft hem zelf, met een lijn van licht. Elk puntje is een lichtje dat komt aanvliegen.
##   var v := TekenVlak.new()
##   add_child(v); v.position = ..; v.size = ..         344 x 352 op een telefoon, groter mag
##   v.vandaan = <punt op het scherm>                   hier komen de lichtjes vandaan
##   v.vraag("baa", "los", "gleuf")                     "gleuf" = de letter staat er · "pijlen" = alleen waar je begint · "hoofd" = niets
##   var u: Dictionary = await v.klaar                  {letter, vorm, hulp (waar het mee lukte), keer (hoeveel pogingen), lijnen (wat het kind schreef)}
##   await v.spring(vak)                                de letter springt naar zijn plek op het bord (Rect2 op het scherm)
##   TekenVlak.plaat("baa_los", 40.0)                   de gouden letter als plaatje
## Het oordeel staat in kern/schrijver.gd. Lukt het niet, dan waait de lijn weg; na twee keer komt er vanzelf meer hulp. Er is geen fout, en niemand zegt er iets van.

signal klaar(uit: Dictionary)
signal raak()                          ## hij is het: nu wordt hij goud, en straks komt `klaar`
signal romp_af()                       ## de romp staat er, en er hoort nog een lichtje bij
signal lichtje_geland(nr: int)         ## een lichtje kwam aanvliegen en landde: het eerste is 0
signal andere(soort: String, letter: String)      ## het kind schreef iets anders: "bekend" (een letter uit `kent`), "later" (een letter van later), "zoekt" (zo'n letter bestaat niet)

const PX := PixelVak.PX
const DIK := 10.5                      ## halve dikte van de letter in plaat(), in letterhonderdsten
const GLEUF := 0.058                   ## halve breedte van de gleuf, als deel van het vlak: 20 eenheden op een telefoon
const GAT := 1.12                      ## een puntje is iets dikker dan de letter
const RUIM := 1.5                      ## zo ver mag een vinger naast het midden, in halve gleuven
const GAATJE := 30.0                   ## zo'n stukje overslaan mag, in eenheden
const GROOTST := 4.0                   ## eenheden per letterhonderdste
const MARGE := 20.0
const KIJK_NA := 0.4                   ## s na de laatste streek: staat de romp er?
const ZEG_NA := 1.8                    ## s zonder vinger: nu mag er een stuk gaan gloeien, of waait de lijn weg
const TEL_NA := 1.2                    ## s na het laatste lichtje: komt er nog een bij? Zo niet, dan tellen
const GIDS_NA := {"gleuf": 2.0, "pijlen": 5.0, "hoofd": 1000.0}      ## s stil: het vuurvliegje doet de streek voor
const GLOEI_NA := {"gleuf": 1.0, "pijlen": 5.0, "hoofd": 5.0}        ## s zonder lichtje: er gloeit een plekje waar het hoort
const LICHT_OP := 6.0                  ## s stil bij `hoofd`: de letter licht een tel op ...
const PIJLEN_NA := 12.0                ## ... en dan komen de pijlen
const VLUCHT := 0.75                   ## s dat een lichtje erover doet
const MINDER := {"hoofd": "pijlen", "pijlen": "gleuf", "gleuf": "gleuf"}
const TOON := [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24]      ## halve tonen: zo klimt het wijsje mee
const TREE := 44.0                     ## eenheden lijn per toon

const LETTER := preload("res://ui/tekenvlak.gdshader")
const VELD := preload("res://ui/tekenvlak_veld.gdshader")
const KLEUR := {
	"hout": {"vlak": Color("8f6340"), "rand": Color("b98a55"), "nerf": Color("83583a"), "naad": Color("6f4830"), "regel": Color("b98a5c"), "bodem": Color("4d3024"), "schaduw": Color("341f1a"), "lip": Color("c4955f")},
	"nacht": {"vlak": Color("2a3060"), "rand": Color("8a5f3c"), "nerf": Color("353d74"), "regel": Color("56619f"), "bodem": Color("171b40"), "schaduw": Color("0f1230"), "lip": Color("6a76b8")},
}
const GOUD := {"rand": Color("b5651d"), "licht": Color("fff2b0"), "vol": Color("ffd04a"), "diep": Color("f0a024"), "glans": Color("ffffff")}
const LICHT := [Color("d9861c"), Color("ffc94d"), Color("ffe99a"), Color("fffdf0")]      ## een lichtje, van de rand naar het midden
const STER := [Color("ffffff"), Color("ffffff"), Color("fff0b8"), Color("ffdc7a"), Color("ffc14a")]
const GLOED := Color("ff9b3d")          ## telt op bij wat eronder ligt
const GROEN := [Color("23482a"), Color("6cc05a"), Color("a9e88c")]

var stijl := "hout"
var vlak := true                       ## false: geen ondergrond, dan tekent de bouwer die zelf
var vandaan := Vector2.INF             ## waar de lichtjes vandaan komen (op het scherm); INF = van linksboven
var kent: PackedStringArray = []       ## de letters die het kind al kent
var teken := ""                        ## "baa_los"
var hulp := "gleuf"                    ## waar het kind nu mee schrijft

var _nr := 0                           ## de hoeveelste vraag: wat nog beweegt van de vorige houdt dan op
var _fase := ""                        ## "" · "schrijft" · "kijkt" (er beweegt iets) · "af"
var _romp := false                     ## de romp staat er; nu de lichtjes
var _keer := 1
var _mis := 0                          ## pogingen die niets werden, met deze hulp
var _zocht := 0                        ## hoe vaak er een lichtje weer opzweefde
var _schaal := 1.0
var _nul := Vector2.ZERO
var _dik := 20.0                       ## halve breedte van de gleuf, in eenheden
var _punt := PackedVector2Array()      ## de romp op het vlak: elk punt van elke streek
var _streek := PackedInt32Array()      ## bij welke streek
var _langs := PackedVector2Array()     ## welke kant het op gaat
var _raak := PackedByteArray()         ## was de vinger hier?
var _peil := PackedFloat32Array()      ## hoe hoog het licht hier al staat
var _vers := PackedFloat32Array()      ## net gegoten licht is nog wit
var _vloeit := false
var _gaten := PackedVector2Array()     ## waar de lichtjes horen, in de gleuf
var _lijnen: Array[PackedVector2Array] = []
var _vanaf := 0                        ## deze lijnen kwamen nadat er een stuk gloeide: ze mogen ook samen de letter zijn
var _romp_tot := 0                     ## deze lijnen kwamen na de romp: puntjes
var _mist := []                        ## het stuk dat gloeit
var _horen := PackedVector2Array()     ## waar de lichtjes horen, in wat het kind schreef
var _pen := false
var _vinger := -1
var _stil := 0.0
var _keek := false
var _zei := false
var _toon := 0
var _lang := 0.0
var _t := 0.0
var _los_oud := true

var _groep := Node2D.new()
var _letter := ColorRect.new()
var _stand: Image
var _veld := SubViewport.new()
var _veldvlak := ColorRect.new()
var _inkt := Inkt.new()
var _wenk := Inkt.new()                ## het stuk dat gloeit
var _gloed := Node2D.new()             ## de gloed van lichtjes, vinger en vuurvliegje; telt op bij wat eronder ligt
var _lichtjes: Array[Lichtje] = []
var _wijzer := Node2D.new()
var _sterren := Sterren.new()
var _druppel := Node2D.new()
var _spoor := Vector2(-9999, 0)        ## waar de vinger is, of het laatst was
var _vaart := 0.0                      ## hoe hard hij gaat, van 0 tot 1: zo lang is de staart van de druppel
var _warm := 0.0                       ## zo heet is het licht onder de vinger

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_veld.disable_3d = true
	_veld.add_child(_veldvlak)
	add_child(_veld)
	for q: Array in [[_letter, LETTER], [_veldvlak, VELD], [_inkt, LETTER], [_wenk, LETTER]]:
		var m := ShaderMaterial.new()
		m.shader = q[1]
		(q[0] as Control).material = m
		(q[0] as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	_letter.material.set_shader_parameter("veld", _veld.get_texture())
	_gloed.material = CanvasItemMaterial.new()
	(_gloed.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	for n: Node in [_letter, _wenk, _inkt, _gloed]: _groep.add_child(n)
	_gloed.draw.connect(_teken_gloed)
	_wijzer.draw.connect(_teken_wijzer)
	_druppel.draw.connect(_teken_druppel)
	for n: Node in [_groep, _wijzer, _sterren, _druppel]: add_child(n)
	_druppel.hide()
	resized.connect(func() -> void: if _fase == "schrijft": _leg())

func _enter_tree() -> void:
	_los_oud = Input.use_accumulated_input
	Input.use_accumulated_input = false                 # elke tussenstap van de vinger telt, ook als het toestel hapert

func _exit_tree() -> void:
	Input.use_accumulated_input = _los_oud

# ------------------------------------------------------------------ vragen

## vraag("baa", "los", "gleuf")      vorm: los begin midden eind; hulp: gleuf pijlen hoofd
func vraag(letter: String, vorm := "los", hulp_ := "gleuf") -> void:
	teken = "%s_%s" % [letter, vorm]
	hulp = hulp_
	_nr += 1
	_keer = 1
	_mis = 0
	_zocht = 0
	_fase = "schrijft"
	_groep.scale = Vector2.ONE
	_groep.position = Vector2.ZERO
	_groep.show()
	_leg()

## Leeg: er staat nog niets, en er vloog nog niets.
func _veeg() -> void:
	_lijnen.clear()
	_vanaf = 0
	_romp = false
	_romp_tot = 0
	_mist = []
	_horen.clear()
	_pen = false
	_stil = 0.0
	_keek = false
	_zei = false
	_toon = 0
	_lang = 0.0
	for l in _lichtjes: l.queue_free()
	_lichtjes.clear()
	for rij: Variant in [_raak, _peil, _vers]: rij.fill(0)
	_vloeit = true
	_inkt.leeg()
	_wenk.leeg()
	_zet(_inkt, {"rijp": 0.0, "helder": 1.0})

# ------------------------------------------------------------------ waar de letter staat

## Legt de letter zo groot mogelijk in het vlak, en maakt de gleuf.
func _leg() -> void:
	var binnen := Rect2(Vector2.ZERO, size).grow(-MARGE)
	var romp := Schrijver.romp(teken)
	_gaten = Schrijver.puntjes(teken)
	var k := Schrijver.kader(romp + ([_gaten] if not _gaten.is_empty() else []))
	_dik = clampf(minf(size.x, size.y) * GLEUF, 16.0, 28.0)
	_schaal = minf(GROOTST, minf((binnen.size.x - 2.0 * _dik) / maxf(k.size.x, 1.0), (binnen.size.y - 2.0 * _dik) / maxf(k.size.y, 1.0)))
	_nul = binnen.get_center() - k.get_center() * _schaal
	for i in _gaten.size(): _gaten[i] = _nul + _gaten[i] * _schaal
	for rij: Variant in [_punt, _streek, _langs]: rij.clear()
	for nr in romp.size():
		var s := romp[nr]
		for i in s.size():
			_punt.append(_nul + s[i] * _schaal)
			_streek.append(nr)
			_langs.append((s[mini(i + 1, s.size() - 1)] - s[maxi(i - 1, 0)]).normalized())
	for rij: Variant in [_raak, _peil, _vers]: rij.resize(_punt.size())
	var maat := Vector2i((size / PX).ceil())
	_veld.size = maat
	_veldvlak.size = maat
	_inkt.begin(maat, roundi(_dik * 0.56 / PX))
	_wenk.begin(maat, roundi(_dik * 0.6 / PX))
	_veeg()
	_sterren.weg()
	_maak_veld(maat)
	queue_redraw()

## De kaart van de letter voor de shader, en de knoppen die erbij horen.
func _maak_veld(maat: Vector2i) -> void:
	var p := PackedVector4Array()
	for i in _punt.size():
		var nieuw := i == 0 or _streek[i] != _streek[i - 1]
		if nieuw or i % 2 == 0 or i + 1 == _punt.size() or _streek[i + 1] != _streek[i]: p.append(Vector4(_punt[i].x / PX, _punt[i].y / PX, i, float(nieuw)))
	for i in _gaten.size(): p.append(Vector4(_gaten[i].x / PX, _gaten[i].y / PX, _punt.size() + i, 1.0))
	_zet(_veldvlak, {"maat": Vector2(maat), "aantal": p.size(), "punt": p})
	_veld.render_target_update_mode = SubViewport.UPDATE_ONCE
	_letter.size = Vector2(maat) * PX
	_stand = Image.create_empty(256, 1, false, Image.FORMAT_RG8)
	var c: Dictionary = KLEUR[stijl]
	_zet(_letter, {"maat": Vector2(maat), "stand": ImageTexture.create_from_image(_stand), "straal": _dik / PX, "gat": _dik * GAT / PX, "vanaf": float(_punt.size()), "stap": Schrijver.FIJN * _schaal / PX,
		"gleuf": float(hulp == "gleuf"), "schim": 0.0, "schijn": 1.0, "goud": -20.0, "midden": _midden() / PX, "bodem": c["bodem"], "schaduw": c["schaduw"], "lip": c["lip"]})

static func _zet(vlak_: CanvasItem, knoppen: Dictionary) -> void: for naam: String in knoppen: vlak_.material.set_shader_parameter(naam, knoppen[naam])

func _midden() -> Vector2: return Schrijver.kader([_punt, _gaten] if not _gaten.is_empty() else [_punt]).get_center()

## Het licht stroomt: elk geraakt punt loopt in een paar beelden vol. De shader krijgt per punt hoe ver het dichtste licht is, en hoe vers.
func _stroom(delta: float) -> void:
	if not _vloeit: return
	_vloeit = false
	var n := _punt.size()
	var ver := PackedFloat32Array()
	ver.resize(n)
	for i in n:
		if _raak[i] == 1 and _peil[i] < 1.0 and (hulp == "gleuf" or _fase == "kijkt"):
			_peil[i] = 1.0 if Hoofd.rust else minf(1.0, _peil[i] + delta / 0.16)
			_vloeit = true
		if _vers[i] > 0.0:
			_vers[i] = maxf(0.0, _vers[i] - delta / 0.9)
			_vloeit = true
		ver[i] = 1.0 - _peil[i] if _peil[i] > 0.0 else 3.0
	var stap := Schrijver.FIJN * _schaal / _dik
	for i in range(1, n): if _streek[i] == _streek[i - 1]: ver[i] = minf(ver[i], ver[i - 1] + stap)
	for i in range(n - 2, -1, -1): if _streek[i] == _streek[i + 1]: ver[i] = minf(ver[i], ver[i + 1] + stap)
	var rij := PackedByteArray()
	rij.resize(512)
	for i in n:
		rij[i * 2] = int((1.0 - minf(ver[i], 3.0) / 3.0) * 255.0)
		rij[i * 2 + 1] = int(_vers[i] * 255.0)
	_stand.set_data(256, 1, false, Image.FORMAT_RG8, rij)
	(_letter.material.get_shader_parameter("stand") as ImageTexture).update(_stand)

# ------------------------------------------------------------------ de vinger

## Een vinger geeft ook een namaakmuis, en een muis een namaakvinger: die tellen niet. Ligt er al een hand op het glas, dan wint de vinger die beweegt.
func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch and e.pressed: _neer(e.position, e.index)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed: _neer(e.position, 0)
	else: return
	accept_event()

func _input(e: InputEvent) -> void:
	if not _pen or e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenDrag and e.index == _vinger or e is InputEventMouseMotion and _vinger == 0: _sleep(make_input_local(e).position)
	elif e is InputEventScreenTouch and not e.pressed and e.index == _vinger: _op()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed: _op()

func _neer(p: Vector2, vinger: int) -> void:
	if _fase != "schrijft": return
	if _pen:
		if Schrijver.lengte(_lijnen[-1]) > 14.0: return
		_lijnen.pop_back()
	_pen = true
	_vinger = vinger
	_keek = false
	_zei = false
	_lijnen.append(PackedVector2Array([p]))
	_wenk.leeg()
	_mist = []
	_spoor = p
	_vaart = 0.0
	Geluid.speel("tik", -14.0)
	_giet(p, p)
	_raken(p, p)

func _sleep(p: Vector2) -> void:
	p = p.clamp(Vector2.ZERO, size)
	var l := _lijnen[-1]
	var a := l[-1]
	if a.distance_to(p) < 2.0: return
	var b := l[-2].lerp(a, 0.5) if l.size() > 1 else a
	_lijnen[-1].append(p)
	var m := a.lerp(p, 0.5)                              # van midden naar midden, met een bocht: ook met weinig tussenstappen loopt de lijn rond
	var n := clampi(ceili(b.distance_to(m) / 6.0), 1, 12)
	var vorig := b
	for i in range(1, n + 1):
		var t := float(i) / n
		var q := b.lerp(a, t).lerp(a.lerp(m, t), t)
		_giet(vorig, q)
		vorig = q
	_raken(a, p)

func _op() -> void:
	_pen = false
	_stil = 0.0
	var l := _lijnen[-1]
	if l.size() > 1: _giet(l[-2].lerp(l[-1], 0.5), l[-1])
	if not _romp and hulp == "gleuf" and _vol(): _romp_klaar()
	elif _romp: _kijk_puntjes()

## Licht uit de vinger. In de gleuf loopt het vanzelf waar het moet; zonder gleuf blijft het staan als een lijn.
func _giet(a: Vector2, b: Vector2) -> void:
	_sterren.spoor(a, b, STER)
	if hulp == "gleuf": return
	_inkt.lijn(a / PX, b / PX, _lang / PX)
	_lang += a.distance_to(b)
	if _lang > TREE * (_toon + 1):
		_toon += 1
		Geluid.toon("tinkel", TOON[mini(_toon, TOON.size() - 1)], -15.0)

## Welke punten van de romp kwam de vinger langs? Daar loopt de gleuf vol.
func _raken(a: Vector2, b: Vector2) -> void:
	var nieuw := false
	var l := _lijnen[-1]
	var k := l.size() - 1
	while k > 0 and l[k].distance_to(b) < 12.0: k -= 1
	var heen := (b - l[k]).normalized()                                  # nul bij een tik: dan telt alles wat eronder ligt
	for i in _punt.size():
		if _raak[i] == 1 or heen != Vector2.ZERO and absf(heen.dot(_langs[i])) < 0.45: continue      # dwars eroverheen telt niet
		if Geometry2D.get_closest_point_to_segment(_punt[i], a, b).distance_to(_punt[i]) > RUIM * _dik: continue
		nieuw = true
		_vul(i)
	if not nieuw: return
	if hulp == "gleuf" and _toon < roundi(_raak.count(1) * (TOON.size() - 1.0) / _punt.size()):
		_toon += 1
		Geluid.toon("tinkel", TOON[mini(_toon, TOON.size() - 1)], -13.0)
	for nr in _streek[-1] + 1: if _open(nr).x < 0: for i in _punt.size(): if _streek[i] == nr and _raak[i] == 0: _vul(i)

func _vul(i: int) -> void:
	_raak[i] = 1
	if hulp != "gleuf": return
	_vers[i] = 1.0
	_vloeit = true

## Het eerste stuk van een streek waar nog niemand was: [van, tot] in _punt; (-1, -1) = vol genoeg. Een klein gaatje telt niet.
func _open(nr: int) -> Vector2i:
	var van := _streek.find(nr)
	var n := _streek.count(nr)
	var begin := -1
	for i in range(van, van + n + 1):
		if i < van + n and _raak[i] == 0:
			if begin < 0: begin = i
		elif begin >= 0:
			if (i - begin) * Schrijver.FIJN * _schaal > GAATJE: return Vector2i(begin, i - 1)
			begin = -1
	return Vector2i(-1, -1)

func _vol() -> bool: return range(_streek[-1] + 1).all(func(nr: int) -> bool: return _open(nr).x < 0) and not _geklad()

## Heel veel lijn, en maar weinig langs de letter: dan was het kliederen, ook als alles onderweg geraakt is.
func _geklad() -> bool:
	var ver := 0.0
	var alles := 0.0
	for l in _lijnen: for i in range(1, l.size()):
		var d := l[i - 1].distance_to(l[i])
		var m := (l[i - 1] + l[i]) * 0.5
		var best := INF
		var wie := 0
		for k in _punt.size():
			var x := _punt[k].distance_squared_to(m)
			if x < best:
				best = x
				wie = k
		alles += d
		if sqrt(best) > RUIM * _dik or absf(_langs[wie].dot((l[i] - l[i - 1]).normalized())) < 0.5: ver += d
	var letter := 0.0
	for l in Schrijver.romp(teken): letter += Schrijver.lengte(l) * _schaal
	return ver > minf(alles * 0.3, letter * 0.4) or alles > letter * Schrijver.VEEL

# ------------------------------------------------------------------ kijken wat er staat

func _process(delta: float) -> void:
	_t += delta
	if teken == "": return
	_stroom(delta)
	_inkt.bij()
	_wenk.bij()
	_sterren.stap(delta)
	_gloei(delta)
	_gloed.queue_redraw()
	if _fase != "schrijft": return
	_wijzer.queue_redraw()
	if _pen: return
	_stil += delta
	if _romp: _wacht_op_lichtjes()
	elif _lijnen.is_empty(): _wacht_op_je()
	elif hulp == "gleuf": _gids()
	elif not _keek and _stil > KIJK_NA:
		_keek = true
		_kijk()
	elif not _zei and _stil > ZEG_NA:
		_zei = true
		_zeg()

## Alles wat beweegt in de shader, en de druppel onder de vinger.
func _gloei(delta: float) -> void:
	if _pen:
		_vaart = lerpf(_vaart, minf(1.0, _spoor.distance_to(_lijnen[-1][-1]) / maxf(delta, 0.001) / 300.0), minf(1.0, delta * 12.0))
		_spoor = _lijnen[-1][-1]
	_warm = float(_pen) if Hoofd.rust else move_toward(_warm, float(_pen), delta * 4.0)
	var nu := {"tijd": 0.0 if Hoofd.rust else _t, "heet": _warm, "vinger": _spoor / PX}
	_zet(_letter, nu)
	_zet(_inkt, nu)
	if not _mist.is_empty(): _zet(_wenk, {"tijd": nu["tijd"], "helder": 0.35 if Hoofd.rust else 0.3 + 0.12 * sin(_t * 4.0)})
	_druppel.visible = _pen
	if _pen: _druppel.queue_redraw()

## Er staat nog niets. Bij `hoofd` licht de letter na een tijdje een tel op, en dan komen de pijlen; anders doet het vuurvliegje het voor.
func _wacht_op_je() -> void:
	if hulp == "hoofd":
		_zet(_letter, {"schim": smoothstep(LICHT_OP, LICHT_OP + 0.25, _stil) * (1.0 - smoothstep(LICHT_OP + 1.2, LICHT_OP + 1.6, _stil))})
		if _stil > PIJLEN_NA: hulp = "pijlen"
	_gids()

## De plek van romp() op dit vlak.
func _plek() -> Transform2D: return Transform2D(0.0, Vector2(_schaal, _schaal), 0.0, _nul)

## Het kind houdt even op. Staat de romp er al?
func _kijk() -> void:
	var u := Schrijver.oordeel(teken, _lijnen, _plek())
	if not u["romp"] and not _nieuw().is_empty() and Schrijver.oordeel(teken, _nieuw(), _plek())["romp"]:      # hij begon ernaast opnieuw
		_laat_oud()
		u = Schrijver.oordeel(teken, _lijnen, _plek())
	if u["romp"]: _romp_klaar(u["horen"])

## Het is nog niet af, en het kind is klaar: een stuk dat mist gaat gloeien, een andere letter komt dag zeggen, en al het andere waait weg.
func _zeg() -> void:
	var u := Schrijver.oordeel(teken, _lijnen, _plek())
	if u["soort"] == "leeg": return
	if u["soort"] == "ander":
		_andere_letter(u["letter"])
		return
	if u["soort"] != "stuk" and not _nieuw().is_empty():
		var v := Schrijver.oordeel(teken, _nieuw(), _plek())
		if v["soort"] == "stuk":
			_laat_oud()
			u = v
	if u["soort"] == "stuk" and Rect2(Vector2.ZERO, size).grow(_dik).encloses(Schrijver.kader(u["mist"])):      # past het stuk dat mist er niet meer bij, dan liever opnieuw
		_vanaf = _lijnen.size()
		_mist = u["mist"]
		for l: PackedVector2Array in _mist: _wenk.streek(l)
		Geluid.speel("hint", -8.0)
	else: _mislukt()

func _nieuw() -> Array[PackedVector2Array]: return _lijnen.slice(_vanaf if _vanaf > 0 else _lijnen.size())

func _laat_oud() -> void:
	var nieuw := _nieuw()
	_sterren.waai(_langs_inkt(_lijnen.slice(0, _vanaf), 50), STER)
	_lijnen = nieuw
	_vanaf = 0
	_teken_inkt()

## De lijn opnieuw: alleen wat er nog telt.
func _teken_inkt() -> void:
	_inkt.leeg()
	if hulp != "gleuf": for l in _lijnen: _inkt.streek(l)

# ------------------------------------------------------------------ de lichtjes

## De romp staat er. Zonder puntjes is de letter af; anders is het nu de beurt aan de lichtjes. Zette het kind ze er al, dan komen ze meteen.
func _romp_klaar(horen := PackedVector2Array()) -> void:
	_stil = 0.0
	if _gaten.is_empty() and (hulp == "gleuf" or Schrijver.splits(teken, _lijnen, _schaal)["puntjes"].is_empty()):
		_gelukt()
		return
	_romp = true
	_horen = _gaten if hulp == "gleuf" else horen
	_romp_tot = _lijnen.size()
	if hulp == "gleuf":                                     # even wit van trots, en dan goudgeel
		_vers.fill(1.0)
		_vloeit = true
	else: _schuif(_inkt, "rijp", 1.0, 0.5)
	var eind := _lijnen[-1]
	if hulp == "gleuf" and eind[-1].distance_to(_dichtbij(eind[-1], _gaten)) < 1.6 * _dik: _roep(_dichtbij(eind[-1], _gaten))      # in een adem door naar het puntje
	elif hulp != "gleuf": _kijk_puntjes()
	if _lichtjes.is_empty(): romp_af.emit()

## Er kwam iets bij nadat de romp er stond: is het een puntje?
func _kijk_puntjes() -> void:
	if hulp != "gleuf":
		for p: Vector2 in Schrijver.splits(teken, _lijnen, _schaal)["puntjes"]:
			if not _lichtjes.any(func(l: Lichtje) -> bool: return l.naar.distance_to(p) < Schrijver.SAMEN * _schaal): _roep(p)
		return
	var l := _lijnen[-1]
	var vrij := Array(_gaten).filter(func(g: Vector2) -> bool: return not _lichtjes.any(func(x: Lichtje) -> bool: return x.naar == g))
	var p := Schrijver.kader([l]).get_center()
	if vrij.is_empty() or Schrijver.kader([l]).size.length() > 5.0 * _dik: return
	var gat := _dichtbij(p, vrij)
	if p.distance_to(gat) < 1.8 * _dik or p.distance_to(_dichtbij(p, _punt)) > 1.2 * _dik and _boven(p) == _boven(gat): _roep(gat)      # ruim: aan de goede kant is goed
	elif p.distance_to(_dichtbij(p, _punt)) > 1.2 * _dik: _roep(p)

func _boven(p: Vector2) -> bool: return Schrijver.is_boven((p - _nul) / _schaal, Schrijver.romp(teken))

static func _dichtbij(p: Vector2, plekken: Variant) -> Vector2:
	var best := Vector2.INF
	for q: Vector2 in plekken: if best == Vector2.INF or q.distance_to(p) < best.distance_to(p): best = q
	return best

## Een lichtje komt aanvliegen en landt op p.
func _roep(p: Vector2) -> void:
	var l := Lichtje.new()
	l.straal = roundi(_dik * GAT / PX)
	l.sterren = _sterren
	_groep.add_child(l)
	_lichtjes.append(l)
	var van := get_global_transform().affine_inverse() * vandaan if vandaan != Vector2.INF else Vector2(-20.0, -120.0)
	l.vlieg(van, p, VLUCHT, _geland)
	Geluid.speel("zwiep", -8.0)

func _geland(l: Lichtje) -> void:
	_stil = 0.0
	if hulp != "gleuf": _teken_romp()
	Geluid.toon("ster", TOON[mini(_lichtjes.find(l) * 2, TOON.size() - 1)], -4.0)
	lichtje_geland.emit(_lichtjes.find(l))

## De romp staat er. Zijn er lichtjes, dan wachten we even of er nog een bij komt, en dan tellen we.
func _wacht_op_lichtjes() -> void:
	if _lichtjes.is_empty() or not _lichtjes.all(func(l: Lichtje) -> bool: return l.ligt()): return
	if hulp == "gleuf":
		if _stil > 0.4 or Hoofd.rust:
			if _lichtjes.any(func(l: Lichtje) -> bool: return not l.naar in _gaten): _tel_op()
			elif _lichtjes.size() == _gaten.size(): _gelukt()
	elif _stil > TEL_NA or Hoofd.rust and _tel()["soort"] == "goed": _tel_op()

func _tel() -> Dictionary:
	if hulp != "gleuf": return Schrijver.oordeel(teken, _lijnen, _plek())
	var boven := _lichtjes.filter(func(l: Lichtje) -> bool: return _boven(l.naar)).size()
	var wie := Schrijver.letter_van(teken, boven, _lichtjes.size() - boven)
	return {"soort": "goed" if wie == Schrijver.letter(teken) else "ander" if wie != "" else "zoekt", "letter": wie}

func _tel_op() -> void:
	var u := _tel()
	if u["soort"] == "goed": _gelukt()
	elif u["soort"] == "ander": _andere_letter(u["letter"])
	else: _zoekt()

## Zo'n letter bestaat niet: het lichtje zweeft weer op. De tweede keer hupt het zelf naar de goede plek.
func _zoekt() -> void:
	_zocht += 1
	andere.emit("zoekt", "")
	_lijnen.assign(_lijnen.slice(0, _romp_tot) if hulp == "gleuf" else Schrijver.splits(teken, _lijnen, _schaal)["romp"])
	if _zocht < 2:
		_laat_los()
		return
	_fase = "kijkt"
	for i in _horen.size():
		if i < _lichtjes.size(): _lichtjes[i].vlieg(_lichtjes[i].position, _horen[i], 0.5, _geland)
		else: _roep(_horen[i])
	for l: Lichtje in _lichtjes.slice(_horen.size()): _zweef(l)
	while not _lichtjes.all(func(l: Lichtje) -> bool: return l.ligt()): if not await _wacht(): return
	if not Hoofd.rust and not await _wacht(0.35): return
	_gelukt()

## Alle lichtjes zweven weer op; de romp blijft staan, en het kind mag het nog eens doen.
func _laat_los() -> void:
	for l: Lichtje in _lichtjes.duplicate(): _zweef(l)
	_romp_tot = _lijnen.size()
	_stil = 0.0
	Geluid.speel("blaadjes", -10.0)
	if hulp != "gleuf": _teken_romp()

func _zweef(l: Lichtje) -> void:
	_lichtjes.erase(l)
	l.ga_weg()

func _teken_romp() -> void:
	_inkt.leeg()
	for l: PackedVector2Array in Schrijver.splits(teken, _lijnen, _schaal)["romp"]: _inkt.streek(l)

# ------------------------------------------------------------------ niet gelukt, of iemand anders

## Een andere letter: die komt dag zeggen, en dan is het vlak weer leeg voor een nieuwe poging. In de gleuf blijft de romp staan.
func _andere_letter(letter: String) -> void:
	andere.emit("bekend" if letter in kent else "later", letter)
	_keer += 1
	if hulp == "gleuf":
		_lijnen = _lijnen.slice(0, _romp_tot)
		_laat_los()
	else: _mislukt(false)

## De lijn laat los en waait weg, als pluisjes. Na twee keer komt de hulp een trede terug.
func _mislukt(telt := true) -> void:
	_fase = "kijkt"
	if telt: _keer += 1
	_mis += 1
	_sterren.waai(_langs_inkt(_lijnen, 80), STER)
	Geluid.speel("blaadjes", -6.0)
	_inkt.leeg()
	for l: Lichtje in _lichtjes.duplicate(): _zweef(l)
	if not Hoofd.rust and not await _wacht(0.8): return
	_veeg()
	if _mis >= 2:
		_mis = 0
		hulp = MINDER[hulp]
		if hulp == "gleuf": _schuif(_letter, "gleuf", 1.0, 0.5)
	_fase = "schrijft"

## Laat een knop van de shader zacht naar een andere stand gaan.
func _schuif(wat: Control, knop: String, naar: float, s: float) -> void:
	if Hoofd.rust: _zet(wat, {knop: naar})
	else: wat.create_tween().tween_property(wat.material, "shader_parameter/" + knop, naar, s)

## false = er kwam intussen een nieuwe vraag, of het vlak is weg.
func _wacht(s := 0.0) -> bool:
	var nr := _nr
	if s > 0.0: await get_tree().create_timer(s).timeout
	else: await get_tree().process_frame
	return is_inside_tree() and nr == _nr

func _langs_inkt(lijnen: Array, n: int) -> PackedVector2Array:
	var uit := PackedVector2Array()
	var totaal := 0.0
	for l: PackedVector2Array in lijnen: totaal += Schrijver.lengte(l)
	for l: PackedVector2Array in lijnen:
		var k := roundi(n * Schrijver.lengte(l) / maxf(totaal, 1.0))
		if k < 2: uit.append(l[0])
		else: uit.append_array(Schrijver.verdeel(l, k))
	return uit

# ------------------------------------------------------------------ gelukt

func _gelukt() -> void:
	_fase = "kijkt"
	_wijzer.queue_redraw()
	var uit := {"letter": Schrijver.letter(teken), "vorm": Schrijver.vorm(teken), "hulp": hulp, "keer": _keer,
		"lijnen": _lijnen.map(func(l: PackedVector2Array) -> PackedVector2Array: return _plek().affine_inverse() * l)}
	raak.emit()
	if Hoofd.rust: _zet(_letter, {"goud": 1000.0})
	elif not await _word_goud(): return
	_inkt.leeg()
	_fase = "af"
	klaar.emit(uit)

## De eigen lijn valt uiteen in sterren, en die vliegen elk naar hun plek in de letter: zo wordt jouw letter de letter van het bord. Dan wordt hij goud, van
## binnen naar buiten, en stuitert even.
func _word_goud() -> bool:
	if hulp != "gleuf":
		var van := _langs_inkt(_lijnen, 90)
		for i in mini(100, _punt.size()): _sterren.vlieg(van[i * van.size() / mini(100, _punt.size())], _punt[i * _punt.size() / mini(100, _punt.size())], 0.1 + 0.4 * i / 100.0, 0.42, STER)
		for i in 5: get_tree().create_timer(i * 0.09).timeout.connect(Geluid.toon.bind("tinkel", TOON[i * 2], -10.0))
		for i in _lichtjes.size(): _lichtjes[i].vlieg(_lichtjes[i].position, _gaten[i], 0.5, func(_l: Lichtje) -> void: pass)
		var klok := 0.0
		_raak.fill(0)
		while klok < 0.95:
			if not await _wacht(): return false
			klok += get_process_delta_time()
			_zet(_inkt, {"helder": 1.0 - smoothstep(0.0, 0.4, klok)})
			for i in clampi(int((klok - 0.4) / 0.45 * _punt.size()), 0, _punt.size()): if _raak[i] == 0:
				_raak[i] = 1
				_vers[i] = 1.0
				_vloeit = true
	Geluid.speel("tover", -3.0)
	var m := _midden()
	_letter.create_tween().tween_property(_letter.material, "shader_parameter/goud", size.length() * 0.7 / PX, 0.5).from(0.0)
	for i in range(0, _punt.size(), maxi(1, _punt.size() / 40)): _sterren.spat(_punt[i], m, STER)
	var veer := create_tween()
	var was := 1.0
	for s: Array in [[1.12, 0.1], [0.96, 0.1], [1.03, 0.09], [1.0, 0.08]]:
		veer.tween_method(_rek.bind(m), was, s[0], s[1])
		was = s[0]
	return await _wacht(0.8)

func _rek(s: float, m: Vector2) -> void:
	_groep.scale = Vector2(s, s)
	_groep.position = m - m * s

## De letter springt met een boog naar een vak op het scherm, en laat sterren vallen. Daarna is het vlak leeg.
func spring(vak: Rect2) -> void:
	if _punt.is_empty(): return
	var k := Schrijver.kader([_punt, _gaten] if not _gaten.is_empty() else [_punt]).grow(_dik)
	var klein := minf(vak.size.x / k.size.x, vak.size.y / k.size.y)
	var m := _midden()
	var doel := get_global_transform().affine_inverse() * vak.get_center()
	_zet(_letter, {"gleuf": 0.0, "schijn": 0.0})
	Geluid.speel("zwiep")
	if not Hoofd.rust:
		var klok := 0.0
		while klok < 1.0:
			klok = minf(1.0, klok + get_process_delta_time() / 0.6)
			var s := lerpf(1.0, klein, klok * klok)
			var p := m.lerp(doel, klok * klok * (3.0 - 2.0 * klok)) - Vector2(0, sin(klok * PI) * 40.0)
			_groep.scale = Vector2(s, s)
			_groep.position = p - m * s
			for i in 2: _sterren.een(p + Vector2(randf_range(-20, 20), randf_range(-20, 20)) * s, Vector2(0, 14), STER)
			if not await _wacht(): return
		for i in 18: _sterren.spat(doel + Vector2.from_angle(i / 18.0 * TAU) * 6.0, doel, STER)
	Geluid.speel("plop")
	_groep.hide()

# ------------------------------------------------------------------ voordoen, en voor de proefspeler

## Er is op Stip getikt: het vuurvliegje doet de streek nu meteen voor.
func doe_voor() -> void: _stil = maxf(_stil, GIDS_NA["pijlen"])

## Waar het vuurvliegje nu is; INF = het rust even.
func _vliegje() -> Vector2:
	if Hoofd.rust or _stil < GIDS_NA[hulp]: return Vector2.INF
	var o := beurt()
	if o.x < 0: return Vector2.INF
	var duur := maxf(0.8, (o.y - o.x) * Schrijver.FIJN * _schaal / 220.0)
	var nu := fmod(_stil - GIDS_NA[hulp], duur + 1.8)
	if nu > duur: return Vector2.INF
	var i := lerpf(o.x, o.y, nu / duur)
	return _punt[int(i)].lerp(_punt[mini(int(i) + 1, o.y)], fmod(i, 1.0))

func _gids() -> void:
	var p := _vliegje()
	if p != Vector2.INF and randf() < 0.6: _sterren.een(p, Vector2(0, 8), STER, randi_range(1, 2))

## Het stuk van de romp dat nu aan de beurt is: [van, tot] in _punt; (-1, -1) = de romp is vol.
func beurt() -> Vector2i:
	if not _romp and not _punt.is_empty(): for nr in _streek[-1] + 1: if _open(nr).x >= 0: return _open(nr)
	return Vector2i(-1, -1)

## De volgende haal: {"sleep": ["pen_van", "pen_naar"]}, ook voor een puntje; {} = even wachten.
func zet() -> Dictionary: return {"sleep": ["pen_van", "pen_naar"]} if not vlakken().is_empty() else {}

## De vlakken bij zet(), in de coordinaten van `van` (het scherm eromheen).
func vlakken(van: Control = null) -> Dictionary:
	if _fase != "schrijft" or _pen: return {}
	var schuif := global_position - (van.global_position if van != null else global_position) - Vector2(12, 12)
	var o := beurt()
	if o.x < 0:
		if not _romp or _lichtjes.size() >= _gaten.size(): return {}
		var g := _gaten[_lichtjes.size()]
		return {"pen_van": Rect2(g + schuif, Vector2(24, 24)), "pen_naar": Rect2(g + schuif + Vector2(3, 0), Vector2(24, 24))}
	var tot := o.x
	while tot < o.y and range(o.x + 1, tot + 1).all(func(i: int) -> bool: return Geometry2D.get_closest_point_to_segment(_punt[i], _punt[o.x], _punt[tot + 1]).distance_to(_punt[i]) < 6.0): tot += 1      # zo ver als een rechte haal nog langs de letter gaat
	return {"pen_van": Rect2(_punt[o.x] + schuif, Vector2(24, 24)), "pen_naar": Rect2(_punt[tot] + schuif, Vector2(24, 24))}

func stand() -> Dictionary:
	return {"letter": Schrijver.letter(teken), "vorm": Schrijver.vorm(teken), "hulp": hulp, "fase": _fase, "romp": _romp, "lichtjes": _lichtjes.size(), "lijnen": _lijnen.size(), "keer": _keer}

# ------------------------------------------------------------------ tekenen

func _draw() -> void:
	var ci := get_canvas_item()
	var c: Dictionary = KLEUR[stijl]
	if vlak:
		PixelVak._vorm(ci, Rect2(Vector2.ZERO, size), Stijl.RAND, 5)
		PixelVak._vorm(ci, Rect2(Vector2.ZERO, size).grow(-PX * 2), c["rand"], 4)
		PixelVak._vorm(ci, Rect2(Vector2.ZERO, size).grow(-PX * 6), c["schaduw"], 3)
		var b := Rect2(Vector2.ZERO, size).grow(-PX * 7)
		PixelVak._vorm(ci, b, c["vlak"], 2)
		var lot := RandomNumberGenerator.new()
		lot.seed = 3
		for i in int(b.size.y / 9.0):                      # nerven, of sterren in de verte
			var p := b.position + Vector2(lot.randf() * b.size.x * (0.94 if stijl == "nacht" else 0.8), 6.0 + i * 9.0)
			if stijl == "nacht":
				for q: Vector2 in [Vector2.ZERO, Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN] if i % 5 == 0 else [Vector2.ZERO]: draw_rect(Rect2(((p / PX).round() + q) * PX, Vector2(PX, PX)), c["lip"] if q == Vector2.ZERO else c["regel"])
			else: draw_rect(Rect2((p / PX).round() * PX, Vector2(roundf(lot.randf_range(12, b.size.x * 0.2) / PX) * PX, PX)), c["nerf"])
		if stijl == "hout": for i: int in [1, 2]:           # drie planken
			var y := roundf((b.position.y + b.size.y * i / 3.0) / PX) * PX
			draw_rect(Rect2(b.position.x, y, b.size.x, PX), c["naad"])
			draw_rect(Rect2(b.position.x, y + PX, b.size.x, PX), (c["rand"] as Color).lerp(c["vlak"], 0.75))
	if teken == "": return
	var h := roundf(_nul.y / PX) * PX                      # de regel waar je op schrijft
	if h > MARGE and h < size.y - MARGE * 0.5: for x in range(int(MARGE), int(size.x - MARGE), 12): draw_rect(Rect2(x, h, 6.0, PX), c["regel"])

## De groene pijl waar je begint, en het vuurvliegje.
func _teken_wijzer() -> void:
	if _fase != "schrijft" or _pen or _romp: return
	if hulp != "hoofd": for nr in _streek[-1] + 1:
		var o := _open(nr)
		if o.x < 0 or hulp == "pijlen" and _lijnen.size() > nr: continue
		var kant := (_punt[mini(o.x + ceili(26.0 / (Schrijver.FIJN * _schaal)), o.y)] - _punt[o.x]).normalized()
		_plaatje(_wijzer, _pijlplaat(kant.angle()), _punt[o.x] + kant * (8.0 + (0.0 if Hoofd.rust else 3.0 * sin(_t * 4.5))))
		if hulp == "gleuf": break
	if _vliegje() != Vector2.INF: _plaatje(_wijzer, _lichtplaat(4), _vliegje())

static func _plaatje(op: CanvasItem, t: Texture2D, p: Vector2, s := 1.0) -> void: op.draw_texture_rect(t, Rect2(((p / PX).round() - t.get_size() * 0.5 * s) * PX, t.get_size() * PX * s), false)

## Wat gloeit: de lichtjes, de plek waar een vergeten lichtje hoort, het vuurvliegje, en de vinger.
func _teken_gloed() -> void:
	for l in _groep.get_children(): if l is Lichtje: _gloedvlek(l.position, l.gloed() * _dik, 0.55 * l.modulate.a)
	if _pen: _gloedvlek(_spoor, _dik * 3.4, 0.6)
	if _fase != "schrijft" or _pen: return
	if _vliegje() != Vector2.INF: _gloedvlek(_vliegje(), _dik * 1.8, 0.6)
	if not _romp or _lichtjes.size() >= _horen.size(): return
	var a := smoothstep(GLOEI_NA[hulp], GLOEI_NA[hulp] + 1.0, _stil) * (0.8 if Hoofd.rust else 0.75 + 0.25 * sin(_t * 3.5))
	for g in _horen: if not _lichtjes.any(func(l: Lichtje) -> bool: return l.naar == g):
		_gloedvlek(g, _dik * 2.8, a)
		_gloedvlek(g, _dik * 1.3, a)

func _gloedvlek(p: Vector2, r: float, a: float) -> void: _gloed.draw_texture_rect(_gloedplaat(), Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(GLOED, a))

## De druppel warm licht onder de vinger, met een staart langs de lijn. Eerst alle randen, dan alle buiken: zo is het een druppel en geen rij kralen.
func _teken_druppel() -> void:
	for laag in 4: for i in range(6, -1, -1):
		var r := roundi((_dik * 0.72 - i * 1.8) * [1.0, 0.84, 0.64, 0.36][laag] / PX)
		if r > 0: _plaatje(_druppel, _schijf(r, LICHT[laag]), _terug(_lijnen[-1], i * 6.0 * _vaart))

## Het punt dat zo ver voor het eind van de lijn ligt.
static func _terug(l: PackedVector2Array, ver: float) -> Vector2:
	for i in range(l.size() - 1, 0, -1):
		var d := l[i].distance_to(l[i - 1])
		if d >= ver: return l[i].move_toward(l[i - 1], ver)
		ver -= d
	return l[0]

# ------------------------------------------------------------------ plaatjes, elk een keer gemaakt

static var _platen := {}

## De gouden letter als plaatje, met zijn lichtjes of nog zonder; allebei even groot. `hoog` = hoe hoog 100 letterhonderdsten worden (Alif is er 150), in
## eenheden. Teken hem PX keer zo groot.
static func plaat(teken_: String, hoog := 40.0, lichtjes := true) -> ImageTexture:
	var sleutel := "%s %d %s" % [teken_, hoog, lichtjes]
	if not _platen.has(sleutel):
		var s := hoog / 100.0 / PX
		var gaten := Schrijver.puntjes(teken_)
		var k := Schrijver.kader(Schrijver.romp(teken_) + ([gaten] if not gaten.is_empty() else [])).grow(DIK * GAT + 3.0 / s)
		var r := maxi(2, roundi(DIK * s))
		var beeld := Image.create_empty(ceili(k.size.x * s), ceili(k.size.y * s), false, Image.FORMAT_RGBA8)
		var fijn := PackedVector2Array()
		for l in Schrijver.romp(teken_): for p in Schrijver.verdeel(l, maxi(2, roundi(Schrijver.lengte(l) * s))): fijn.append((p - k.position) * s)
		for q: Array in [[r, "rand", 0, 0], [r - 1, "diep", 0, 0], [r - 2, "vol", 0, -1], [r / 2 - 1, "licht", -r / 6, -r / 4]] if r > 5 else [[r + 1, "rand", 0, 0], [r, "diep", 0, 0], [r - 1, "vol", 0, -1]]:
			for p in fijn: _stempel(beeld, q[0], GOUD[q[1]], Vector2i(p) + Vector2i(q[2], q[3]))
		var lot := RandomNumberGenerator.new()
		lot.seed = 7
		for p in fijn:                                     # hier en daar een sprankje
			var q := Vector2i(p) + Vector2i(lot.randi_range(-r / 2, r / 2), lot.randi_range(-r / 2, r / 2))
			if lot.randf() < (0.25 if r > 5 else 0.05) and Rect2i(Vector2i.ZERO, beeld.get_size()).has_point(q) and beeld.get_pixelv(q).a > 0.0: beeld.set_pixelv(q, GOUD["glans"])
		if lichtjes: for g in gaten:
			var l := _lichtplaat(maxi(2, roundi(DIK * GAT * s))).get_image()
			beeld.blend_rect(l, Rect2i(Vector2i.ZERO, l.get_size()), Vector2i((g - k.position) * s) - l.get_size() / 2)
		_platen[sleutel] = ImageTexture.create_from_image(beeld)
	return _platen[sleutel]

static var _schijven := {}
static func _schijf(r: int, kleur: Color) -> ImageTexture:
	var sleutel := [r, kleur]
	if not _schijven.has(sleutel):
		var d := Image.create_empty(r * 2 + 1, r * 2 + 1, false, Image.FORMAT_RGBA8)
		for y in r * 2 + 1:
			var half := int(sqrt((r + 0.35) * (r + 0.35) - (y - r) * (y - r)))
			d.fill_rect(Rect2i(r - half, y, half * 2 + 1, 1), kleur)
		_schijven[sleutel] = ImageTexture.create_from_image(d)
	return _schijven[sleutel]

static func _stempel(op: Image, r: int, kleur: Color, p: Vector2i) -> void:
	r = maxi(r, 1)
	op.blend_rect(_schijf(r, kleur).get_image(), Rect2i(0, 0, r * 2 + 1, r * 2 + 1), p - Vector2i(r, r))

static var _lichten := {}
## Een lichtje van straal r: een bolletje warm licht, wit in het midden.
static func _lichtplaat(r: int) -> ImageTexture:
	if not _lichten.has(r):
		var b := Image.create_empty(r * 2 + 3, r * 2 + 3, false, Image.FORMAT_RGBA8)
		var m := Vector2i(r + 1, r + 1)
		for i in 4: _stempel(b, roundi(r * [1.0, 0.86, 0.68, 0.44][i]), LICHT[i], m)
		_lichten[r] = ImageTexture.create_from_image(b)
	return _lichten[r]

static var _gloedje: ImageTexture
## Een zachte gloed, in trapjes.
static func _gloedplaat() -> ImageTexture:
	if _gloedje == null:
		var n := 64
		var b := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
		for y in n: for x in n: b.set_pixel(x, y, Color(1, 1, 1, roundf(pow(maxf(0.0, 1.0 - Vector2(x - 31.5, y - 31.5).length() / 32.0), 1.7) * 10.0) / 10.0))
		_gloedje = ImageTexture.create_from_image(b)
	return _gloedje

static var _pijlen := {}
## De groene pijl, in deze richting.
static func _pijlplaat(hoek: float) -> ImageTexture:
	var trap := roundi(hoek / TAU * 72.0)
	if not _pijlen.has(trap):
		var n := 37
		var b := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
		for y in n: for x in n:
			var q := Vector2(x - n / 2, y - n / 2)
			var d := _pijlvorm(q.rotated(-trap / 72.0 * TAU))
			if d < 1.6: b.set_pixel(x, y, GROEN[0] if d > 0.0 else GROEN[2] if _pijlvorm((q - Vector2(1.2, 1.8)).rotated(-trap / 72.0 * TAU)) > 0.0 else GROEN[1])
		_pijlen[trap] = ImageTexture.create_from_image(b)
	return _pijlen[trap]

## Hoe ver ligt q buiten een pijl die naar rechts wijst, met ronde hoeken?
static func _pijlvorm(q: Vector2) -> float:
	var steel := (Vector2(absf(q.x + 6.0) - 5.0, absf(q.y) - 2.4).max(Vector2.ZERO)).length() - 1.5
	var best := INF
	for z: Array in [[Vector2(-1, -8.5), Vector2(8.5, 0)], [Vector2(8.5, 0), Vector2(-1, 8.5)], [Vector2(-1, 8.5), Vector2(-1, -8.5)]]: best = minf(best, q.distance_to(Geometry2D.get_closest_point_to_segment(q, z[0], z[1])))
	return minf(steel, (-best if Geometry2D.is_point_in_polygon(q, PackedVector2Array([Vector2(-1, -8.5), Vector2(8.5, 0), Vector2(-1, 8.5)])) else best) - 1.5)

# ------------------------------------------------------------------ licht

## Een lijn van licht, als kaart in kunstpixels voor de shader: rood = hoe dicht bij het midden van de lijn, groen = hoe ver langs de lijn.
class Inkt extends TextureRect:
	var _maat := Vector2i.ONE
	var _kaart := PackedByteArray()
	var _kop := PackedByteArray()              ## de afdruk van de vinger
	var _d := 1
	var _waas: ImageTexture
	var _vuil := true

	func begin(maat: Vector2i, r: int) -> void:
		_maat = maat
		_d = r * 2 + 1
		_kop.resize(_d * _d)
		for y in _d: for x in _d: _kop[y * _d + x] = int(255.0 * maxf(0.0, 1.0 - Vector2(x - r, y - r).length() / (r + 0.5)))
		_kaart.resize(maat.x * maat.y * 2)
		_kaart.fill(0)
		var b := Image.create_from_data(maat.x, maat.y, false, Image.FORMAT_RG8, _kaart)
		texture = ImageTexture.create_from_image(b)
		_waas = ImageTexture.create_from_image(_klein(b))
		size = Vector2(maat) * PX
		TekenVlak._zet(self, {"inkt": true, "maat": Vector2(maat), "waas": _waas})

	static func _klein(b: Image) -> Image:
		for i in 2: b.shrink_x2()
		return b

	func leeg() -> void:
		_kaart.fill(0)
		_vuil = true

	## Van a naar b, in kunstpixels; `langs` = hoe ver de lijn al is.
	func lijn(a: Vector2, b: Vector2, langs: float) -> void:
		var n := maxi(1, ceili(a.distance_to(b) / maxf(1.0, _d * 0.12)))
		for i in n + 1: _druk(a.lerp(b, float(i) / n), int(langs + a.distance_to(b) * i / n) % 256)
		_vuil = true

	func streek(l: PackedVector2Array) -> void:
		var langs := 0.0
		for i in l.size():
			lijn(l[maxi(i - 1, 0)] / PX, l[i] / PX, langs)
			langs += l[maxi(i - 1, 0)].distance_to(l[i]) / PX

	## Waar lijnen over elkaar gaan wint de hoogste: dan vloeien ze in elkaar.
	func _druk(p: Vector2, fase: int) -> void:
		var hoek := Vector2i(p.floor()) - Vector2i(_d / 2, _d / 2)
		for y in range(maxi(0, -hoek.y), mini(_d, _maat.y - hoek.y)):
			var k := ((hoek.y + y) * _maat.x + hoek.x) * 2
			var rij := y * _d
			for x in range(maxi(0, -hoek.x), mini(_d, _maat.x - hoek.x)):
				var h := _kop[rij + x]
				if h > _kaart[k + x * 2]:
					_kaart[k + x * 2] = h
					_kaart[k + x * 2 + 1] = fase

	func bij() -> void:
		if not _vuil: return
		_vuil = false
		var b := Image.create_from_data(_maat.x, _maat.y, false, Image.FORMAT_RG8, _kaart)
		(texture as ImageTexture).update(b)
		_waas.update(_klein(b))

## Een lichtje. Het komt aanvliegen met een boog en een staart van sterren, landt, en ligt dan zacht te gloeien; of het zweeft weer weg.
class Lichtje extends Node2D:
	var straal := 15
	var sterren: Sterren
	var naar := Vector2.INF
	var _van := Vector2.ZERO
	var _boog := Vector2.ZERO
	var _duur := 0.0                           ## 0 = het ligt
	var _klok := 0.0
	var _klap := 0.0                           ## net geland
	var _weg := false
	var _dan := Callable()

	func ligt() -> bool: return _duur == 0.0

	func vlieg(van: Vector2, naar_: Vector2, s: float, dan: Callable) -> void:
		_van = van
		naar = naar_
		_boog = van.lerp(naar_, 0.45) - Vector2(0.0, 40.0 + van.distance_to(naar_) * 0.22)
		position = van
		_duur = s
		_klok = 0.0
		_dan = dan
		if Hoofd.rust: _land()

	func ga_weg() -> void:
		_weg = true
		_klok = 0.0
		if Hoofd.rust: queue_free()

	func _land() -> void:
		position = naar
		_duur = 0.0
		_klap = 0.0 if Hoofd.rust else 1.0
		for i in 14: sterren.spat(naar + Vector2.from_angle(i / 14.0 * TAU) * 8.0, naar, TekenVlak.STER)
		_dan.call(self)

	func _process(delta: float) -> void:
		_klok += delta
		_klap = maxf(0.0, _klap - delta * 2.2)
		if _weg:
			position += Vector2(sin(_klok * 5.0) * 26.0, -70.0 - 160.0 * _klok) * delta
			modulate.a = 1.0 - smoothstep(0.4, 1.1, _klok)
			sterren.een(position, Vector2(0, 20), TekenVlak.STER, 1)
			if _klok > 1.1: queue_free()
		elif _duur > 0.0:
			var t := minf(1.0, _klok / _duur)
			t = t * t * (3.0 - 2.0 * t) * 0.5 + t * 0.5
			var was := position
			position = _van.lerp(_boog, t).lerp(_boog.lerp(naar, t), t)
			for i in 3: sterren.een(was.lerp(position, i / 3.0), (was - position) * 0.8, TekenVlak.STER, randi_range(1, 3))
			if _klok >= _duur: _land()
		queue_redraw()

	## Hoe ver zijn gloed komt, in halve gleuven.
	func gloed() -> float: return 3.2 + 1.8 * _klap + (0.0 if Hoofd.rust else 0.25 * sin(_klok * 3.0))

	func _draw() -> void:
		var stralen := 0.0 if Hoofd.rust else maxf(0.0, sin(_klok * 1.7)) * 0.6 + _klap                # af en toe een twinkeling
		if ligt() and stralen > 0.0: for q: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			for i in int(straal * 0.7 * stralen): draw_rect(Rect2((q * (straal + 2 + i) - Vector2(0.5, 0.5)) * PX, Vector2(PX, PX)), Color(TekenVlak.LICHT[2], 1.0 - i / (straal * 0.7)))
		TekenVlak._plaatje(self, TekenVlak._lichtplaat(straal if ligt() else maxi(4, straal * 2 / 3)), Vector2.ZERO, 1.0 + 0.35 * _klap * sin(_klap * 9.0))

## Alle sterren van het vlak in een knoop: vaste rijen, een plaatje, dus een oude tablet tekent ze in een keer.
class Sterren extends Node2D:
	const N := 170
	const VORM := 9
	static var _vel: ImageTexture
	var p := PackedVector2Array()
	var v := PackedVector2Array()
	var doel := PackedVector2Array()
	var t := PackedFloat32Array()              ## verstreken; negatief = nog even wachten
	var duur := PackedFloat32Array()           ## 0 = vrij
	var kleur := PackedColorArray()
	var groot := PackedByteArray()
	var soort := PackedByteArray()             ## 0 = zweeft · 1 = vliegt naar doel · 2 = waait weg
	var _nr := 0
	var _levend := 0
	var _over := 0.0

	func _init() -> void:
		for rij: Variant in [p, v, doel, t, duur, kleur, groot, soort]: rij.resize(N)
		duur.fill(0.0)
		if _vel == null: _vel = _maak()

	static func _maak() -> ImageTexture:
		var img := Image.create_empty(VORM * 5, VORM, false, Image.FORMAT_RGBA8)
		for f in 5:
			for i in range(-f, f + 1):
				for q: Vector2i in [Vector2i(i, 0), Vector2i(0, i)]: img.set_pixelv(Vector2i(f * VORM + 4, 4) + q, Color(1, 1, 1, 1.0 if absi(i) < f or f < 2 else 0.6))
			if f >= 2: for q: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]: img.set_pixelv(Vector2i(f * VORM + 4, 4) + q, Color(1, 1, 1, 0.75))
		return ImageTexture.create_from_image(img)

	func weg() -> void:
		duur.fill(0.0)
		queue_redraw()

	func _nieuw(plek: Vector2, vaart: Vector2, s: float, kleuren: Array, maat: int, soort_ := 0) -> int:
		var i := _nr
		_nr = (_nr + 1) % N
		p[i] = plek
		v[i] = vaart
		t[i] = 0.0
		duur[i] = s
		kleur[i] = kleuren[randi() % kleuren.size()]
		groot[i] = maat
		soort[i] = soort_
		_levend = maxi(_levend, 1)
		return i

	func een(plek: Vector2, vaart: Vector2, kleuren: Array, maat := -1) -> void:
		if not Hoofd.rust: _nieuw(plek, vaart + Vector2(randf_range(-6, 6), randf_range(-6, 6)), randf_range(0.45, 0.9), kleuren, maat if maat >= 0 else randi_range(1, 3))

	## Druppels langs een stukje lijn: ongeveer een per zeven eenheden.
	func spoor(a: Vector2, b: Vector2, kleuren: Array) -> void:
		if Hoofd.rust: return
		_over += a.distance_to(b)
		while _over > 7.0:
			_over -= 7.0
			_nieuw(a.lerp(b, randf()) + Vector2(randf_range(-10, 10), randf_range(-10, 10)), Vector2(randf_range(-14, 14), randf_range(-26, 4)), randf_range(0.4, 1.2), kleuren, [1, 1, 2, 2, 3][randi() % 5])

	func vlieg(a: Vector2, b: Vector2, na: float, s: float, kleuren: Array) -> void:
		var i := _nieuw(a, (b - a).orthogonal() * randf_range(-0.35, 0.35) + Vector2(0, -30), s, kleuren, randi_range(2, 3), 1)
		doel[i] = b
		t[i] = -na

	func waai(plekken: PackedVector2Array, kleuren: Array) -> void:
		if Hoofd.rust: return
		for q in plekken: t[_nieuw(q, Vector2(randf_range(-30, 30), randf_range(-90, -30)), randf_range(0.7, 1.3), kleuren, randi_range(1, 2), 2)] = -randf() * 0.25

	func spat(q: Vector2, midden: Vector2, kleuren: Array) -> void:
		if not Hoofd.rust: _nieuw(q, (q - midden).normalized().rotated(randf_range(-0.5, 0.5)) * randf_range(40, 150), randf_range(0.5, 1.0), kleuren, 3)

	func stap(dt: float) -> void:
		if _levend == 0: return
		_levend = 0
		for i in N:
			if duur[i] <= 0.0: continue
			_levend += 1
			t[i] += dt
			if t[i] >= duur[i]: duur[i] = 0.0
			elif t[i] > 0.0 and soort[i] != 1:
				p[i] += v[i] * dt
				if soort[i] == 0: v[i] = v[i] * (1.0 - 2.2 * dt) + Vector2(0, 26.0 * dt)
				else: v[i] += Vector2(sin(t[i] * 7.0 + i) * 90.0, -50.0) * dt
		queue_redraw()

	func _draw() -> void:
		for i in N:
			if duur[i] <= 0.0 or t[i] < 0.0 and soort[i] == 0: continue
			var x := clampf(t[i] / duur[i], 0.0, 1.0)
			var q := p[i]
			var f := int(groot[i] * minf(1.0, minf(x * 6.0 + 0.4, (1.0 - x) * 2.6)) + 0.5)
			if soort[i] == 1:
				var y := x * x * (3.0 - 2.0 * x)
				q = p[i].lerp(doel[i], y) + v[i] * sin(x * PI)
				f = groot[i]
			q = (q / PX).round() * PX
			draw_texture_rect_region(_vel, Rect2(q - Vector2(4, 4) * PX, Vector2(VORM, VORM) * PX), Rect2(f * VORM, 0, VORM, VORM), kleur[i])
