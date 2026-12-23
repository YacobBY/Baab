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
## Het oordeel staat in kern/schrijver.gd, het licht in ui/tekenlicht.gd en tekenvlak.gdshader. Lukt het niet, dan waait de lijn weg; na twee keer komt er
## vanzelf meer hulp. Er is geen fout, en niemand zegt er iets van.

signal klaar(uit: Dictionary)
signal raak()                          ## hij is het: nu wordt hij goud, en straks komt `klaar`
signal romp_af()                       ## de romp staat er, en er hoort nog een lichtje bij
signal lichtje_geland(nr: int)         ## een lichtje kwam aanvliegen en landde; het eerste is 0
signal niets()                         ## het kind tikte in de gleuf, of begon ergens anders dan bij de pijl: er liep geen licht mee
signal andere(soort: String, letter: String)      ## het kind schreef iets anders: "bekend" (een letter uit `kent`), "later" (een letter van later), "zoekt" (zo'n letter bestaat niet)
signal _beeld(delta: float)            ## elk beeld. Wie hierop wacht houdt vanzelf op als het vlak weg is

const PX := PixelVak.PX
const GLEUF := 0.058                   ## halve breedte van de gleuf, als deel van het vlak: 20 eenheden op een telefoon
const RUIM := 1.5                      ## zo ver mag een vinger naast het midden, in halve gleuven
const DWARS := 0.6                     ## en als hij er dwars overheen gaat
const VOORUIT := 2.4                   ## in de gleuf loopt het licht alleen verder vanaf waar het al is: zo ver mag een vinger vooruit zijn, in halve gleuven
const SCHUIF := 12.0                   ## tikken is geen schrijven: pas als een vinger zo ver schoof loopt er licht mee, in eenheden
const GAATJE := 30.0                   ## zo'n stukje overslaan mag, in eenheden
const GROOTST := 4.0                   ## eenheden per letterhonderdste
const MARGE := 20.0
const KIJK_NA := 0.4                   ## s na de laatste streek: staat de romp er?
const ZEG_NA := 1.8                    ## s zonder vinger: nu mag er een stuk gaan gloeien, of waait de lijn weg
const WENK_NA := 9.0                   ## s dat er een stuk gloeit en er niets gebeurt: dan mag het opnieuw
const TEL_NA := 1.2                    ## s na het laatste lichtje: komt er nog een bij? Zo niet, dan tellen
const LIGT_NA := 0.4                   ## s dat een lichtje in de gleuf even ligt voor er iets gebeurt
const GIDS_NA := {"gleuf": 2.0, "pijlen": 5.0, "hoofd": INF}         ## s stil: het vuurvliegje doet de streek voor
const GLOEI_NA := {"gleuf": 1.0, "pijlen": 5.0, "hoofd": 5.0}        ## s zonder lichtje: er gloeit een plekje waar het hoort
const LICHT_OP := 6.0                  ## s stil bij `hoofd`: de letter licht een tel op ...
const PIJLEN_NA := 12.0                ## ... en dan komen de pijlen
const VLUCHT := 0.75                   ## s dat een lichtje erover doet
const MINDER := {"hoofd": "pijlen", "pijlen": "gleuf", "gleuf": "gleuf"}      ## een trede terug
const TOON := [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24]      ## halve tonen: zo klimt het wijsje mee
const TREE := 44.0                     ## eenheden lijn per toon

const LETTER := preload("res://ui/tekenvlak.gdshader")
const VELD := preload("res://ui/tekenvlak_veld.gdshader")
const GLOED := Color("ff9b3d")         ## telt op bij wat eronder ligt
const KLEUR := {
	"hout": {"vlak": Color("8f6340"), "rand": Color("b98a55"), "nerf": Color("83583a"), "naad": Color("6f4830"), "regel": Color("b98a5c"), "bodem": Color("4d3024"), "schaduw": Color("341f1a"), "lip": Color("c4955f")},
	"nacht": {"vlak": Color("2a3060"), "rand": Color("8a5f3c"), "nerf": Color("56619f"), "naad": Color("2a3060"), "regel": Color("56619f"), "bodem": Color("171b40"), "schaduw": Color("0f1230"), "lip": Color("6a76b8")},
}

var stijl := "hout"
var vlak := true                       ## false: geen ondergrond, dan tekent de bouwer die zelf
var vandaan := Vector2.INF             ## waar de lichtjes vandaan komen (op het scherm); INF = van linksboven
var kent: PackedStringArray = []       ## de letters die het kind al kent
var dekking := 1.0:                    ## van 1 tot 0 verdwijnt het licht rustig; zet modulate.a er even hoog bij. (Zijn kleuren zijn al met hun dekking vermenigvuldigd.)
	set(w):
		dekking = w
		for n: CanvasItem in [_licht, _gloed]: n.self_modulate = Color(w, w, w)
var teken := ""                        ## "baa_los"
var hulp := "gleuf"                    ## waar het kind nu mee schrijft

var _nr := 0                           ## de hoeveelste vraag: wat nog beweegt van de vorige houdt dan op
var _fase := ""                        ## "" · "schrijft" · "hupt" (de lichtjes gaan zelf naar hun plek) · "goud" (hij wordt het) · "af"
var _keer := 1
var _mis := 0                          ## pogingen die niets werden, met deze hulp
var _zocht := 0                        ## hoe vaak er een lichtje weer opzweefde

# de letter op het vlak
var _schaal := 1.0
var _nul := Vector2.ZERO
var _dik := 20.0                       ## halve breedte van de gleuf, in eenheden
var _punt := PackedVector2Array()      ## de romp: elk punt van elke streek
var _streek := PackedInt32Array()      ## bij welke streek
var _langs := PackedVector2Array()     ## welke kant het op gaat
var _gaten := PackedVector2Array()     ## waar de lichtjes horen
var _raak := PackedByteArray()         ## was de vinger bij dit punt?
var _peil := PackedFloat32Array()      ## hoe hoog het licht er staat
var _vers := PackedFloat32Array()      ## net gegoten licht is nog wit
var _vloeit := false

# wat het kind schrijft
var _lijnen: Array[PackedVector2Array] = []
var _vanaf := 0                        ## deze lijnen kwamen nadat er een stuk gloeide: ze mogen ook samen de letter zijn
var _romp := false                     ## de romp staat er; nu de lichtjes
var _romp_tot := 0                     ## bij de gleuf: wat hierna komt zijn puntjes
var _horen := PackedVector2Array()     ## waar de lichtjes horen, in wat het kind schreef
var _pen := false
var _schoof := false                   ## deze vinger schoof al een stukje ...
var _liep := false                     ## ... en er liep licht mee
var _vinger := -1
var _stil := 0.0                       ## s zonder vinger
var _stap := 0                         ## 1 = er is gekeken · 2 = en er is iets mee gedaan
var _toon := 0                         ## hoe ver het wijsje al geklommen is
var _lang := 0.0                       ## zoveel lijn staat er

# wat er beweegt
var _t := 0.0
var _plek := Vector2(-9999, 0)         ## waar de vinger is, of het laatst was
var _vaart := 0.0                      ## hoe hard hij gaat, van 0 tot 1: zo lang is de staart van de druppel
var _warm := 0.0                       ## zo heet is het licht onder de vinger
var _schim := 0.0                      ## zo licht is de letter die even oplicht
var _los_oud := true
var _bewegingen: Array[Tween] = []
var _groep := Node2D.new()             ## de letter en alles wat meebeweegt als hij stuitert of springt
var _licht := TextureRect.new()        ## _doek, op het vlak
var _doek := SubViewport.new()         ## hier wordt al het licht gemengd, een beeldpunt per kunstpixel: dat scheelt een telefoon het meeste werk
var _letter := ColorRect.new()         ## de gleuf met het licht erin, en straks het goud
var _stand: ImageTexture               ## per punt van de romp hoe ver het licht is, voor de shader
var _veld := SubViewport.new()         ## de kaart van de letter (tekenvlak_veld.gdshader)
var _veldvlak := ColorRect.new()
var _inkt := TekenLicht.Inkt.new()
var _wenk := TekenLicht.Inkt.new()     ## het stuk dat gloeit
var _gloed := Node2D.new()             ## telt op bij wat eronder ligt
var _lichtjes: Array[TekenLicht.Lichtje] = []
var _wijzer := Node2D.new()            ## de groene pijl en het vuurvliegje
var _sterren := TekenLicht.Sterren.new()
var _druppel := Node2D.new()

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_veld.add_child(_veldvlak)
	_doek.transparent_bg = true
	for n: Node in [_veld, _letter, _wenk, _inkt]: _doek.add_child(n)      # _veld in _doek: dan is de kaart er altijd eerder dan het licht
	add_child(_doek)
	for q: Array in [[_letter, LETTER], [_veldvlak, VELD], [_inkt, LETTER], [_wenk, LETTER]]:
		var m := ShaderMaterial.new()
		m.shader = q[1]
		(q[0] as Control).material = m
		(q[0] as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zet(_letter, {"veld": _veld.get_texture()})
	_licht.texture = _doek.get_texture()
	_licht.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for q: Array in [[_licht, CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA], [_gloed, CanvasItemMaterial.BLEND_MODE_ADD]]:
		var m := CanvasItemMaterial.new()
		m.blend_mode = q[1]
		(q[0] as CanvasItem).material = m
	_gloed.draw.connect(_teken_gloed)
	_wijzer.draw.connect(_teken_wijzer)
	_druppel.draw.connect(_teken_druppel)
	_druppel.hide()
	for n: Node in [_licht, _gloed]: _groep.add_child(n)
	for n: Node in [_groep, _wijzer, _sterren, _druppel]: add_child(n)
	resized.connect(_herleg)
	TekenLicht.gloed()                                  # dan hoeft het niet als de vinger al beweegt

func _enter_tree() -> void:
	_los_oud = Input.use_accumulated_input
	Input.use_accumulated_input = false                 # elke tussenstap van de vinger telt, ook als het toestel hapert

func _exit_tree() -> void:
	Input.use_accumulated_input = _los_oud

## De gouden letter als plaatje, met zijn lichtjes of nog zonder; allebei even groot. `hoog` = hoe hoog 100 letterhonderdsten worden (Alif is er 150), in
## eenheden. Teken hem PixelVak.PX keer zo groot.
static func plaat(teken_: String, hoog := 40.0, lichtjes := true) -> ImageTexture: return TekenLicht.goud(teken_, hoog, lichtjes)

# ------------------------------------------------------------------ vragen

## vraag("baa", "los", "gleuf")      vorm: los begin midden eind; hulp: gleuf pijlen hoofd
func vraag(letter: String, vorm := "los", hulp_ := "gleuf") -> void:
	teken = "%s_%s" % [letter, vorm]
	hulp = hulp_
	_nr += 1
	for b in _bewegingen: b.kill()                      # een nieuwe vraag mag altijd, ook als de vorige nog goud aan het worden is
	_bewegingen.clear()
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
	_horen.clear()
	_pen = false
	_stil = 0.0
	_stap = 0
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
	var romp := Schrijver.romp(teken)
	_gaten = Schrijver.puntjes(teken)
	var k := Schrijver.kader(romp + ([_gaten] if not _gaten.is_empty() else []))
	_dik = clampf(minf(size.x, size.y) * GLEUF, 16.0, 28.0)
	var past := (size - Vector2.ONE * 2.0 * (MARGE + _dik)) / k.size.max(Vector2.ONE)
	_schaal = clampf(minf(past.x, past.y), 0.1, GROOTST)
	_nul = size * 0.5 - k.get_center() * _schaal
	_gaten = _op_vlak() * _gaten
	for rij: Variant in [_punt, _streek, _langs]: rij.clear()
	for nr in romp.size():
		var s := romp[nr]
		_punt.append_array(_op_vlak() * s)
		for i in s.size():
			_streek.append(nr)
			_langs.append((s[mini(i + 1, s.size() - 1)] - s[maxi(i - 1, 0)]).normalized())
	for rij: Variant in [_raak, _peil, _vers]: rij.resize(_punt.size())
	_maak_veld(Vector2i((size / PX).ceil()).maxi(1))
	_veeg()
	_sterren.weg()
	queue_redraw()

## Het vlak kreeg een andere maat, omdat het toestel draait: wat het kind al schreef groeit of krimpt mee. Alleen een lichtje dat er al lag moet opnieuw.
func _herleg() -> void:
	if _fase != "schrijft": return
	var van := _op_vlak().affine_inverse()
	var was := {"_lijnen": _lijnen.duplicate(true), "_raak": _raak.duplicate(), "_horen": _horen.duplicate()}
	for naam: String in ["_romp", "_romp_tot", "_vanaf", "_stil", "_stap", "_toon"]: was[naam] = get(naam)
	_leg()
	var mee := _op_vlak() * van
	for l: PackedVector2Array in was["_lijnen"]: _lijnen.append(mee * l)
	_horen = mee * (was["_horen"] as PackedVector2Array)
	_raak = was["_raak"]
	for i in _raak.size(): _peil[i] = float(_raak[i])
	for naam: String in ["_romp", "_romp_tot", "_vanaf", "_stil", "_stap", "_toon"]: set(naam, was[naam])
	if _romp: _lijnen.assign(_romp_lijnen())
	if hulp != "gleuf":
		_inkt.teken(_lijnen)
		if _romp: _zet(_inkt, {"rijp": 1.0})

## Van letterhonderdsten naar het vlak.
func _op_vlak() -> Transform2D: return Transform2D(0.0, Vector2(_schaal, _schaal), 0.0, _nul)

## De kaart van de letter, en alle knoppen van de shaders. `maat` = het vlak in kunstpixels.
func _maak_veld(maat: Vector2i) -> void:
	var p := PackedVector4Array()
	for i in _punt.size():
		var nieuw := i == 0 or _streek[i] != _streek[i - 1]
		if nieuw or i % 2 == 0 or i + 1 == _punt.size() or _streek[i + 1] != _streek[i]: p.append(Vector4(_punt[i].x / PX, _punt[i].y / PX, i, float(nieuw)))
	for i in _gaten.size(): p.append(Vector4(_gaten[i].x / PX, _gaten[i].y / PX, _punt.size() + i, 1.0))
	_veld.size = maat
	_veldvlak.size = maat
	_veld.render_target_update_mode = SubViewport.UPDATE_ONCE
	_zet(_veldvlak, {"maat": Vector2(maat), "aantal": p.size(), "punt": p})
	_stand = ImageTexture.create_from_image(Image.create_empty(256, 1, false, Image.FORMAT_RG8))
	_doek.size = maat
	_letter.size = maat
	_licht.size = Vector2(maat) * PX
	var c: Dictionary = KLEUR[stijl]
	_zet(_letter, {"maat": Vector2(maat), "stand": _stand, "straal": _dik / PX, "gat": _dik * TekenLicht.GAT / PX, "vanaf": float(_punt.size()), "stap": Schrijver.FIJN * _schaal / PX,
		"gleuf": float(hulp == "gleuf"), "schim": 0.0, "schijn": 1.0, "goud": -20.0, "midden": _midden() / PX, "bodem": c["bodem"], "schaduw": c["schaduw"], "lip": c["lip"]})
	_zet(_inkt, _inkt.begin(maat, roundi(_dik * 0.56 / PX)))
	_zet(_wenk, _wenk.begin(maat, roundi(_dik * 0.6 / PX)))

static func _zet(wat: CanvasItem, knoppen: Dictionary) -> void: for naam: String in knoppen: wat.material.set_shader_parameter(naam, knoppen[naam])

func _kader() -> Rect2: return Schrijver.kader([_punt, _gaten] if not _gaten.is_empty() else [_punt])
func _midden() -> Vector2: return _kader().get_center()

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
	if _pen:                                             # er lag al een hand: de vinger die erna komt schrijft, tenzij de eerste al echt bezig was
		if _liep if hulp == "gleuf" else Schrijver.lengte(_lijnen[-1]) > 14.0: return
		_lijnen.pop_back()
		if hulp != "gleuf": _inkt.teken(_lijnen)
	_pen = true
	_schoof = false
	_liep = false
	_vinger = vinger
	_stap = 0
	_lijnen.append(PackedVector2Array([p]))
	_wenk.leeg()
	_plek = p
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
	if _romp: _kijk_puntjes()
	elif hulp == "gleuf" and beurt().x < 0:
		if _geklad(): _mislukt()
		else: _romp_klaar(_gaten)
	elif hulp == "gleuf" and not _liep:                                   # dan doet het vuurvliegje meteen voor waar je begint
		_lijnen.pop_back()                                                  # en deze haal telt niet: wie eerst krabbelt mag hem daarna gewoon volmaken
		doe_voor()
		niets.emit()

## Licht uit de vinger. In de gleuf loopt het vanzelf waar het moet; zonder gleuf blijft het staan als een lijn.
func _giet(a: Vector2, b: Vector2) -> void:
	_sterren.spoor(a, b)
	if hulp == "gleuf": return
	_inkt.lijn(a / PX, b / PX, _lang / PX)
	_lang += a.distance_to(b)
	if _lang > TREE * (_toon + 1): _klim(-15.0)

func _klim(db: float) -> void:
	_toon += 1
	Geluid.toon("tinkel", TOON[mini(_toon, TOON.size() - 1)], db)

## Welke punten van de romp kwam de vinger langs? Daar loopt de gleuf vol, van de pijl af: wie achteraan begint of alleen tikt krijgt geen licht mee.
func _raken(a: Vector2, b: Vector2) -> void:
	var gleuf := hulp == "gleuf"
	var l := _lijnen[-1]
	if gleuf and not _schoof:
		if l[0].distance_to(b) < SCHUIF: return
		_schoof = true
		a = l[0]
	var k := l.size() - 1
	while k > 0 and l[k].distance_to(b) < 12.0: k -= 1
	var heen := (b - l[k]).normalized()                                  # nul bij een tik: dan telt alles wat eronder ligt
	var nieuw := false
	var verder := true
	while verder:                                                        # elk stukje licht maakt weer een stukje verder vrij
		verder = false
		var mag := _vrij_stuk() if gleuf else Vector2i(0, _punt.size() - 1)
		for i in range(mag.x, mag.y + 1):
			var mee := heen == Vector2.ZERO or absf(heen.dot(_langs[i])) > 0.45           # dwars eroverheen vult alleen wat er vlak onder ligt
			if gleuf and heen.dot(_langs[i]) < 0.0: continue                              # tegen de streek in loopt er geen licht mee: zo leert de hand de goede kant
			if _raak[i] == 1 or Geometry2D.get_closest_point_to_segment(_punt[i], a, b).distance_to(_punt[i]) > _dik * (RUIM if mee else DWARS): continue
			nieuw = true
			verder = gleuf
			_vul(i)
	if not nieuw: return
	if gleuf and not _liep: _lijnen[-1] = PackedVector2Array([a, b])      # wat de vinger deed voor er licht liep telt niet mee
	_liep = true
	if gleuf and _toon < roundi(_raak.count(1) * (TOON.size() - 1.0) / _punt.size()): _klim(-13.0)
	for nr in _streek[-1] + 1: if _open(nr).x < 0: for i in _punt.size(): if _streek[i] == nr and _raak[i] == 0: _vul(i)

## Het stuk van de streek die aan de beurt is waar nu licht bij mag: van zijn begin tot een eindje voorbij het licht.
func _vrij_stuk() -> Vector2i:
	var o := beurt()
	if o.x < 0: return Vector2i(0, -1)
	var van := _streek.find(_streek[o.x])
	return Vector2i(van, mini(van + _streek.count(_streek[o.x]) - 1, o.x + ceili(VOORUIT * _dik / (Schrijver.FIJN * _schaal))))

func _vul(i: int) -> void:
	_raak[i] = 1
	_vers[i] = 1.0
	_vloeit = true

## Het licht stroomt: elk geraakt punt loopt in een paar beelden vol. De shader krijgt per punt hoe ver het dichtste licht is, en hoe vers.
func _stroom(delta: float) -> void:
	if not _vloeit or hulp != "gleuf" and _fase != "goud": return
	_vloeit = false
	var n := _punt.size()
	var ver := PackedFloat32Array()
	ver.resize(n)
	for i in n:
		if _raak[i] == 1 and _peil[i] < 1.0: _peil[i] = 1.0 if Hoofd.rust else minf(1.0, _peil[i] + delta / 0.16)
		_vers[i] = maxf(0.0, _vers[i] - delta / 0.9)
		_vloeit = _vloeit or _vers[i] > 0.0
		ver[i] = 1.0 - _peil[i] if _peil[i] > 0.0 else 3.0                # in halve gleuven
	var stap := Schrijver.FIJN * _schaal / _dik
	for i in range(1, n): if _streek[i] == _streek[i - 1]: ver[i] = minf(ver[i], ver[i - 1] + stap)
	for i in range(n - 2, -1, -1): if _streek[i] == _streek[i + 1]: ver[i] = minf(ver[i], ver[i + 1] + stap)
	var rij := PackedByteArray()
	rij.resize(512)
	for i in n:
		for k: int in [i, i + 1]:                                         # ook in het vakje erna: de shader leest tussen twee punten in
			rij[k * 2] = int((1.0 - minf(ver[i], 3.0) / 3.0) * 255.0)
			rij[k * 2 + 1] = int(_vers[i] * 255.0)
	_stand.update(Image.create_from_data(256, 1, false, Image.FORMAT_RG8, rij))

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

## Het stuk van de romp dat nu aan de beurt is; (-1, -1) = de romp is vol.
func beurt() -> Vector2i:
	if not _romp and not _punt.is_empty(): for nr in _streek[-1] + 1: if _open(nr).x >= 0: return _open(nr)
	return Vector2i(-1, -1)

## Ging de vinger vooral naast de letter? Dan was het kliederen, ook als onderweg alles geraakt is. Een gleuf inkleuren mag.
func _geklad() -> bool:
	var punten := _korrels(_lijnen, 200)
	return Array(punten).filter(func(p: Vector2) -> bool: return p.distance_to(TekenLicht.dichtst(p, _punt)) > RUIM * _dik).size() > punten.size() / 2

# ------------------------------------------------------------------ kijken wat er staat

func _process(delta: float) -> void:
	if teken == "": return
	_t += delta
	_stroom(delta)
	_inkt.bij()
	_wenk.bij()
	_sterren.stap(delta)
	_schijn(delta)
	_beeld.emit(delta)
	if _fase != "schrijft" or _pen: return
	_stil += delta
	if _romp: _wacht_op_lichtjes()
	elif _lijnen.is_empty():
		if hulp == "hoofd" and _stil > PIJLEN_NA: _help()
	elif hulp == "gleuf": pass
	elif _stap == 2:
		if _stil > WENK_NA: _mislukt()
	elif _stil > [KIJK_NA, ZEG_NA][_stap]:
		_stap += 1
		if _stap == 1: _kijk()
		else: _zeg()

## Het kind houdt even op. Staat de romp er al?
func _kijk() -> void:
	var u := Schrijver.oordeel(teken, _lijnen, _op_vlak())
	if not u["romp"] and _vanaf > 0:                                      # of begon het naast wat er gloeide opnieuw?
		var v := Schrijver.oordeel(teken, _lijnen.slice(_vanaf), _op_vlak())
		if v["romp"]:
			_laat_oud()
			u = v
	if u["romp"]: _romp_klaar(u["horen"])

## Het is nog niet af, en het kind is klaar: een stuk dat mist gaat gloeien, een andere letter komt dag zeggen, en al het andere waait weg.
func _zeg() -> void:
	var u := Schrijver.oordeel(teken, _lijnen, _op_vlak())
	if u["soort"] == "anders" and _vanaf > 0:
		var v := Schrijver.oordeel(teken, _lijnen.slice(_vanaf), _op_vlak())
		if v["soort"] == "stuk":
			_laat_oud()
			u = v
	if u["soort"] == "leeg":                                  # heel klein geschreven: het waait weg, en het vuurvliegje laat zien hoe groot hij hoort te zijn
		_mislukt()
		doe_voor()
		return
	if u["soort"] == "ander": _andere_letter(u["letter"])
	elif u["soort"] == "stuk" and Rect2(Vector2.ZERO, size).grow(_dik).encloses(Schrijver.kader(u["mist"])):      # past het stuk er niet meer bij, dan liever opnieuw
		_vanaf = _lijnen.size()
		_wenk.teken(u["mist"])
		Geluid.speel("hint", -8.0)
	else: _mislukt()

## Wat er stond voor het stuk ging gloeien telt niet meer.
func _laat_oud() -> void:
	_sterren.waai(_korrels(_lijnen.slice(0, _vanaf), 50))
	_lijnen = _lijnen.slice(_vanaf)
	_vanaf = 0
	_inkt.teken(_lijnen)

# ------------------------------------------------------------------ de lichtjes

## De romp staat er. Zonder puntjes is de letter dan af. Zette het kind de puntjes er al, dan komen de lichtjes meteen.
func _romp_klaar(horen: PackedVector2Array) -> void:
	_stil = 0.0
	_romp = true
	_romp_tot = _lijnen.size()
	_horen = horen
	if hulp == "gleuf":                                                   # even wit van trots, en dan goudgeel
		_vers.fill(1.0)
		_vloeit = true
		var eind := _lijnen[-1][-1]
		if not _gaten.is_empty() and eind.distance_to(TekenLicht.dichtst(eind, _gaten)) < RUIM * _dik: _roep(TekenLicht.dichtst(eind, _gaten))      # in een adem door naar het puntje
	else:
		_schuif(_inkt, "rijp", 1.0, 0.5)
		_kijk_puntjes()
	if not _lichtjes.is_empty(): return
	if _gaten.is_empty(): _gelukt()
	else: romp_af.emit()

## De lijnen van de romp, zonder puntjes.
func _romp_lijnen() -> Array: return _lijnen.slice(0, _romp_tot) if hulp == "gleuf" else Schrijver.splits(teken, _lijnen, _schaal)["romp"]

## Er kwam iets bij: is het een puntje? Dan komt er een lichtje. In de gleuf is de goede kant van de letter al goed genoeg.
func _kijk_puntjes() -> void:
	if hulp != "gleuf":
		for p: Vector2 in Schrijver.splits(teken, _lijnen, _schaal)["puntjes"]:
			if not _bezet(p, Schrijver.SAMEN * _schaal): _roep(p)
		return
	var k := Schrijver.kader([_lijnen[-1]])
	var p := k.get_center()
	var vrij := PackedVector2Array(Array(_gaten).filter(func(g: Vector2) -> bool: return not _bezet(g, 1.0)))
	if vrij.is_empty() or k.size.length() > 5.0 * _dik: return
	var gat := TekenLicht.dichtst(p, vrij)
	var los := p.distance_to(TekenLicht.dichtst(p, _punt)) > 1.2 * _dik
	if p.distance_to(gat) < 1.8 * _dik or los and _boven(p) == _boven(gat): _roep(gat)
	elif los: _roep(p)

func _bezet(p: Vector2, ruim: float) -> bool: return _lichtjes.any(func(l: TekenLicht.Lichtje) -> bool: return l.naar.distance_to(p) < ruim)
func _boven(p: Vector2) -> bool: return Schrijver.is_boven(p, [_punt] if hulp == "gleuf" else _romp_lijnen())

## Een lichtje komt aanvliegen en landt op p.
func _roep(p: Vector2) -> void:
	var l := TekenLicht.Lichtje.new()
	l.straal = roundi(_dik * TekenLicht.GAT / PX)
	l.sterren = _sterren
	l.position = get_global_transform().affine_inverse() * vandaan if vandaan != Vector2.INF else Vector2(-20.0, -120.0)
	_groep.add_child(l)
	_lichtjes.append(l)
	Geluid.speel("lichtje_vlieg")
	l.vlieg(p, VLUCHT, _geland)

func _geland(l: TekenLicht.Lichtje) -> void:
	_stil = 0.0
	if hulp != "gleuf": _inkt.teken(_romp_lijnen())
	Geluid.toon("lichtje_land", TOON[mini(_lichtjes.find(l), TOON.size() - 1)], 0.0)
	lichtje_geland.emit(_lichtjes.find(l))

## Liggen de lichtjes die er zijn aan de goede kant, en zijn het er niet te veel?
func klopt() -> bool:
	var telt := func(l: Variant) -> int: return Array(l).filter(_boven).size()
	var ligt := _lichtjes.map(func(l: TekenLicht.Lichtje) -> Vector2: return l.naar)
	return telt.call(ligt) <= telt.call(_horen) and ligt.size() - telt.call(ligt) <= _horen.size() - telt.call(_horen)

func _alles_ligt() -> bool: return _lichtjes.all(func(l: TekenLicht.Lichtje) -> bool: return l.ligt())

## De romp staat er. Zijn er lichtjes, dan wachten we even of er nog een bij komt, en dan tellen we.
func _wacht_op_lichtjes() -> void:
	if _lichtjes.is_empty() or not _alles_ligt() or _stil < (LIGT_NA if hulp == "gleuf" else TEL_NA) and not (Hoofd.rust and _tel()["soort"] == "goed"): return
	if hulp == "gleuf" and _lichtjes.size() < _gaten.size() and _lichtjes.all(func(l: TekenLicht.Lichtje) -> bool: return l.naar in _gaten): return
	var u := _tel()
	if u["soort"] == "goed": _gelukt()
	elif u["soort"] == "ander": _andere_letter(u["letter"])
	else: _zoekt()

func _tel() -> Dictionary:
	if hulp != "gleuf": return Schrijver.oordeel(teken, _lijnen, _op_vlak())
	var boven := _lichtjes.filter(func(l: TekenLicht.Lichtje) -> bool: return _boven(l.naar)).size()
	var wie := Schrijver.letter_van(teken, boven, _lichtjes.size() - boven)
	return {"soort": "goed" if wie == Schrijver.letter(teken) else "ander" if wie != "" else "zoekt", "letter": wie}

## Zo'n letter bestaat niet: het lichtje zweeft weer op, en de romp blijft staan. De tweede keer hupt het zelf naar de goede plek.
func _zoekt() -> void:
	_zocht += 1
	if not _zeg_andere("zoekt", ""): return
	if _zocht == 1 or _gaten.is_empty():
		_laat_los()
		if _gaten.is_empty(): _gelukt()                                  # Alif en Raa hebben er geen: dan is het nu goed
		return
	_fase = "hupt"
	for l: TekenLicht.Lichtje in _lichtjes.slice(_horen.size()): _zweef(l)
	for i in _horen.size():
		if i < _lichtjes.size(): _lichtjes[i].vlieg(_horen[i], 0.5, _geland)
		else: _roep(_horen[i])
	while not _alles_ligt(): if not await _wacht(): return
	if not Hoofd.rust and not await _wacht(LIGT_NA): return
	_gelukt()

func _laat_los() -> void:
	_lijnen.assign(_romp_lijnen())
	_stil = 0.0
	Geluid.speel("blaadjes", -10.0)
	for l: TekenLicht.Lichtje in _lichtjes.duplicate(): _zweef(l)
	if hulp != "gleuf": _inkt.teken(_lijnen)

func _zweef(l: TekenLicht.Lichtje) -> void:
	_lichtjes.erase(l)
	l.ga_weg()

# ------------------------------------------------------------------ niet gelukt, of iemand anders

## Een andere letter: die komt dag zeggen, en het vlak is weer leeg voor een nieuwe poging. In de gleuf blijft de romp staan.
func _andere_letter(letter: String) -> void:
	if not _zeg_andere("bekend" if letter in kent else "later", letter): return
	if hulp == "gleuf":
		_keer += 1
		_laat_los()
	else: _mislukt()

## false = wie luisterde stelde meteen een nieuwe vraag.
func _zeg_andere(soort: String, letter: String) -> bool:
	var nr := _nr
	andere.emit(soort, letter)
	return nr == _nr

## De lijn laat los en waait weg, als pluisjes, en het kind mag meteen weer. Na twee keer komt er meer hulp.
func _mislukt() -> void:
	_keer += 1
	_mis += 1
	Geluid.speel("blaadjes", -6.0)
	_sterren.waai(_korrels(_lijnen, 80))
	for l: TekenLicht.Lichtje in _lichtjes.duplicate(): _zweef(l)
	_veeg()
	if _mis == 2: _help()

## De hulp komt een trede terug.
func _help() -> void:
	_mis = 0
	hulp = MINDER[hulp]
	if hulp == "gleuf": _schuif(_letter, "gleuf", 1.0, 0.5)

## Laat een knop van de shader zacht naar een andere stand gaan.
func _schuif(wat: Control, knop: String, naar: float, s: float) -> void:
	if Hoofd.rust: _zet(wat, {knop: naar})
	else: _beweeg().tween_property(wat.material, "shader_parameter/" + knop, naar, s)

func _beweeg() -> Tween:
	_bewegingen.append(create_tween())
	return _bewegingen[-1]

## Een beeld, of zoveel tellen. false = er kwam intussen een nieuwe vraag.
func _wacht(s := 0.0) -> bool:
	var nr := _nr
	s -= await _beeld
	while s > 0.0: s -= await _beeld
	return nr == _nr

## Ongeveer n punten, eerlijk verdeeld over de lijnen.
func _korrels(lijnen: Array, n: int) -> PackedVector2Array:
	var uit := PackedVector2Array()
	var totaal := 0.0
	for l: PackedVector2Array in lijnen: totaal += Schrijver.lengte(l)
	for l: PackedVector2Array in lijnen: uit.append_array(Schrijver.verdeel(l, maxi(2, roundi(n * Schrijver.lengte(l) / maxf(totaal, 1.0)))))
	return uit

# ------------------------------------------------------------------ gelukt

func _gelukt() -> void:
	_fase = "goud"
	var naar_letter := _op_vlak().affine_inverse()
	var lijnen := _romp_lijnen()
	var uit := {"letter": Schrijver.letter(teken), "vorm": Schrijver.vorm(teken), "hulp": hulp, "keer": _keer,      # lijnen: in letterhonderdsten; een puntje is een lijn van een punt
		"lijnen": (lijnen + _lichtjes.map(func(l: TekenLicht.Lichtje) -> PackedVector2Array: return PackedVector2Array([l.naar]))).map(func(l: PackedVector2Array) -> PackedVector2Array: return naar_letter * l)}
	raak.emit()
	if Hoofd.rust: _zet(_letter, {"goud": 1000.0})
	elif not await _word_goud(lijnen): return
	_inkt.leeg()
	_fase = "af"
	klaar.emit(uit)

## De eigen lijn valt uiteen in sterren, en die vliegen elk naar hun plek in de letter: zo wordt jouw letter de letter van het bord. Dan wordt hij goud, van
## de pijl af, en stuitert even.
func _word_goud(lijnen: Array) -> bool:
	if hulp != "gleuf":
		var van := _korrels(lijnen, 90)
		for i in van.size(): _sterren.vlieg(van[i], _punt[i * _punt.size() / van.size()], 0.1 + 0.4 * i / van.size(), 0.42)
		for i in _lichtjes.size(): _lichtjes[i].vlieg(_gaten[i], 0.5)
		for i in 5: get_tree().create_timer(i * 0.09).timeout.connect(Geluid.toon.bind("tinkel", TOON[i * 2], -10.0))
		_raak.fill(0)
		var nr := _nr
		var klok := 0.0
		while klok < 0.95:
			klok += await _beeld
			if nr != _nr: return false
			_zet(_inkt, {"helder": 1.0 - smoothstep(0.1, 0.65, klok)})
			for i in clampi(int((klok - 0.25) / 0.55 * _punt.size()), 0, _punt.size()): if _raak[i] == 0: _vul(i)
	Geluid.speel("glinster", -3.0)
	var m := _midden()
	for i in range(0, _punt.size(), maxi(1, _punt.size() / 40)): _sterren.spat(_punt[i], m)
	_zet(_letter, {"goud": 0.0, "midden": _punt[0] / PX})      # het goud loopt van de pijl af: zo zie je nog een keer welke kant je op schreef
	_schuif(_letter, "goud", size.length() * 1.05 / PX, 0.6)
	var veer := _beweeg()
	var was := 1.0
	for s: Array in [[1.12, 0.1], [0.96, 0.1], [1.03, 0.09], [1.0, 0.08]]:
		veer.tween_method(_rek.bind(m, m), was, s[0], s[1])
		was = s[0]
	return await _wacht(0.8)

## De letter s keer zo groot, met zijn midden m op p.
func _rek(s: float, m: Vector2, p: Vector2) -> void:
	_groep.scale = Vector2(s, s)
	_groep.position = p - m * s

## Waar de letter nu staat, op het scherm; en weg ermee, want er vliegt al een kleine vandoor.
func letter_vak() -> Rect2: return get_global_transform() * _kader().grow(_dik) if not _punt.is_empty() else get_global_rect()
func verberg_letter() -> void:
	_groep.hide()
	_inkt.leeg()

## De letter springt met een boog naar een vak op het scherm, en laat sterren vallen. Daarna is het vlak leeg.
func spring(vak: Rect2) -> void:
	if _punt.is_empty(): return
	var k := _kader().grow(_dik)
	var m := k.get_center()
	var klein := minf(vak.size.x / k.size.x, vak.size.y / k.size.y)
	var doel := get_global_transform().affine_inverse() * vak.get_center()
	_zet(_letter, {"gleuf": 0.0, "schijn": 0.0})
	Geluid.speel("zwiep")
	var nr := _nr
	var klok := 1.0 if Hoofd.rust else 0.0
	while klok < 1.0:
		klok = minf(1.0, klok + await _beeld / 0.6)
		if nr != _nr: return
		var s := lerpf(1.0, klein, klok * klok)
		var p := m.lerp(doel, smoothstep(0.0, 1.0, klok)) - Vector2(0, sin(klok * PI) * 40.0)
		_rek(s, m, p)
		for i in 2: _sterren.een(p + Vector2(randf_range(-20, 20), randf_range(-20, 20)) * s, Vector2(0, 14), randi_range(1, 3))
	for i in 18: _sterren.spat(doel + Vector2.from_angle(i / 18.0 * TAU) * 6.0, doel)
	Geluid.speel("plop")
	_groep.hide()

# ------------------------------------------------------------------ voordoen, en voor de proefspeler

## Er is op Stip getikt: de hulp die na een tijdje vanzelf komt, komt nu meteen.
## Zo lang doet het kind niets, s.
func stil() -> float: return _stil if _fase == "schrijft" and not _pen else 0.0

func doe_voor() -> void: _stil = GLOEI_NA[hulp] if _romp else LICHT_OP if hulp == "hoofd" else GIDS_NA[hulp]

## Waar het vuurvliegje nu is; INF = het rust even.
func _vliegje() -> Vector2:
	if Hoofd.rust or _fase != "schrijft" or _pen or _stil < GIDS_NA[hulp] or hulp != "gleuf" and not _lijnen.is_empty(): return Vector2.INF
	var o := beurt()
	if o.x < 0: return Vector2.INF
	var duur := maxf(0.8, (o.y - o.x) * Schrijver.FIJN * _schaal / 220.0)
	var nu := fmod(_stil - GIDS_NA[hulp], duur + 1.8)
	if nu > duur: return Vector2.INF
	var i := lerpf(o.x, o.y, nu / duur)
	return _punt[int(i)].lerp(_punt[mini(int(i) + 1, o.y)], fmod(i, 1.0))

## De volgende haal: {"sleep": ["pen_van", "pen_naar"]}, ook voor een puntje; {} = even wachten.
func zet() -> Dictionary: return {"sleep": ["pen_van", "pen_naar"]} if not vlakken().is_empty() else {}

## De vlakken bij zet(), in de coordinaten van `van` (het scherm eromheen).
func vlakken(van: Control = null) -> Dictionary:
	if _fase != "schrijft" or _pen: return {}
	var o := beurt()
	var a := Vector2.INF
	var b := Vector2.INF
	if o.x >= 0:
		a = _punt[o.x]
		if o.x > 0 and _streek[o.x - 1] == _streek[o.x] and _lijnen[-1][-1].distance_to(a) < (0.6 if hulp == "gleuf" else 2.0 * RUIM) * _dik: a = _lijnen[-1][-1]      # verder waar de vorige haal ophield
		var tot := o.x
		while tot < o.y and a.distance_to(_punt[tot]) < 2.2 * SCHUIF: tot += 1      # lang genoeg om schrijven te zijn
		while tot < o.y and range(o.x, tot + 1).all(func(i: int) -> bool: return Geometry2D.get_closest_point_to_segment(_punt[i], a, _punt[tot + 1]).distance_to(_punt[i]) < 6.0): tot += 1      # zo ver als een rechte haal nog langs de letter gaat
		b = _punt[tot]
	elif _romp and _lichtjes.size() < _gaten.size():
		a = _gaten[_lichtjes.size()]
		b = a + Vector2(3, 0)
	else: return {}
	var schuif := (global_position - van.global_position if van != null else Vector2.ZERO) - Vector2(12, 12)
	return {"pen_van": Rect2(a + schuif, Vector2(24, 24)), "pen_naar": Rect2(b + schuif, Vector2(24, 24))}

func stand() -> Dictionary:
	return {"letter": Schrijver.letter(teken), "vorm": Schrijver.vorm(teken), "hulp": hulp, "fase": _fase, "romp": _romp, "lichtjes": _lichtjes.size(), "lijnen": _lijnen.size(), "keer": _keer}

# ------------------------------------------------------------------ tekenen

func _draw() -> void:
	if not vlak: return
	var ci := get_canvas_item()
	var c: Dictionary = KLEUR[stijl]
	var b := Rect2(Vector2.ZERO, size)
	PixelVak._vorm(ci, b, Stijl.RAND, 5)
	PixelVak._vorm(ci, b.grow(-PX * 2), c["rand"], 4)
	PixelVak._vorm(ci, b.grow(-PX * 6), c["schaduw"], 3)
	b = b.grow(-PX * 7)
	PixelVak._vorm(ci, b, c["vlak"], 2)
	var lot := RandomNumberGenerator.new()
	lot.seed = 3
	for i in int(b.size.y / 9.0):                      # nerven in drie planken, of sterren in de verte
		var p := ((b.position + Vector2(lot.randf() * b.size.x * (0.94 if stijl == "nacht" else 0.8), 6.0 + i * 9.0)) / PX).round() * PX
		var lang := 1.0 if stijl == "nacht" else roundf(lot.randf_range(12, b.size.x * 0.2) / PX)
		draw_rect(Rect2(p, Vector2(lang, 1) * PX), c["nerf"])
		if stijl == "nacht" and i % 5 == 0: for q: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]: draw_rect(Rect2(p + q * PX, Vector2(PX, PX)), c["bodem"].lerp(c["nerf"], 0.7))
	for i in [1, 2]: draw_rect(Rect2(b.position.x, roundf((b.position.y + b.size.y * i / 3.0) / PX) * PX, b.size.x, PX), c["naad"])
	var h := roundf(_nul.y / PX) * PX                  # de regel waar je op schrijft
	if teken != "" and h > MARGE and h < size.y - MARGE * 0.5: for x in range(int(MARGE), int(size.x - MARGE), 12): draw_rect(Rect2(x, h, 6.0, PX), c["regel"])

## Elk beeld: de knoppen van de shaders, en alles wat opnieuw getekend moet.
func _schijn(delta: float) -> void:
	if _pen:
		_vaart = lerpf(_vaart, minf(1.0, _plek.distance_to(_lijnen[-1][-1]) / maxf(delta, 0.001) / 300.0), minf(1.0, delta * 12.0))
		_plek = _lijnen[-1][-1]
	var licht_op := hulp == "hoofd" and _lijnen.is_empty() and _stil > LICHT_OP and _stil < LICHT_OP + 1.3
	_warm = move_toward(_warm, float(_pen), 1.0 if Hoofd.rust else delta * 4.0)
	_schim = move_toward(_schim, float(licht_op), 1.0 if Hoofd.rust else delta * 4.0)
	var tijd := 0.0 if Hoofd.rust else _t
	_zet(_letter, {"tijd": tijd, "heet": _warm, "vinger": _plek / PX, "schim": _schim})
	if _inkt.visible: _zet(_inkt, {"tijd": tijd, "heet": _warm, "vinger": _plek / PX + Vector2.ONE * _inkt.rand})
	if _wenk.visible: _zet(_wenk, {"tijd": tijd, "helder": 0.3 + 0.12 * sin(tijd * 4.0)})
	if _vliegje() != Vector2.INF and randf() < 0.6: _sterren.een(_vliegje(), Vector2(0, 8), randi_range(1, 2))
	_druppel.visible = _pen
	for n: Node2D in [_druppel, _gloed, _wijzer]: n.queue_redraw()

## De groene pijl waar je begint, en het vuurvliegje. In de gleuf blijft de pijl staan tot er licht loopt.
func _teken_wijzer() -> void:
	if _fase != "schrijft" or _pen and (_liep or hulp != "gleuf") or _romp: return
	if hulp != "hoofd": for nr in _streek[-1] + 1:
		var o := _open(nr)
		if o.x < 0 or hulp == "pijlen" and _lijnen.size() > nr: continue
		var kant := (_punt[mini(o.x + ceili(26.0 / (Schrijver.FIJN * _schaal)), o.y)] - _punt[o.x]).normalized()
		TekenLicht.plak(_wijzer, TekenLicht.pijl(kant.angle()), _punt[o.x] + kant * (8.0 + (0.0 if Hoofd.rust else 3.0 * sin(_t * 4.5))))
		if hulp == "gleuf": break
	if _vliegje() != Vector2.INF: TekenLicht.plak(_wijzer, TekenLicht.bolletje(4), _vliegje())

## Wat gloeit telt op bij wat eronder ligt: de lichtjes, de plek waar een vergeten lichtje hoort, het vuurvliegje, en de vinger.
func _teken_gloed() -> void:
	for l in _groep.get_children(): if l is TekenLicht.Lichtje: _vlek(l.position, l.gloed() * l.straal * PX, 0.55 * l.modulate.a)
	if _pen: _vlek(_plek, _dik * 3.4, 0.6)
	if _vliegje() != Vector2.INF: _vlek(_vliegje(), _dik * 1.8, 0.6)
	if _fase != "schrijft" or _pen or not _romp or _lichtjes.size() >= _horen.size(): return
	var a := smoothstep(GLOEI_NA[hulp], GLOEI_NA[hulp] + 1.0, _stil) * (0.8 if Hoofd.rust else 0.75 + 0.25 * sin(_t * 3.5))
	for g in _horen: if not _bezet(g, 1.0): for r: float in [2.8, 1.3]: _vlek(g, _dik * r, a)

func _vlek(p: Vector2, r: float, a: float) -> void: _gloed.draw_texture_rect(TekenLicht.gloed(), Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(GLOED, a))

## De druppel warm licht onder de vinger, met een staart langs de lijn. Eerst alle randen, dan alle buiken: zo is het een druppel en geen rij kralen.
func _teken_druppel() -> void:
	if not _pen: return
	for laag in 4: for i in range(6, -1, -1):
		var r := roundi((_dik * 0.72 - i * 1.8) * [1.0, 0.84, 0.64, 0.36][laag] / PX)
		if r > 0: TekenLicht.plak(_druppel, TekenLicht.schijf(r, TekenLicht.LICHT[laag]), _terug(_lijnen[-1], i * 6.0 * _vaart))

## Het punt dat zo ver voor het eind van de lijn ligt.
static func _terug(l: PackedVector2Array, ver: float) -> Vector2:
	for i in range(l.size() - 1, 0, -1):
		var d := l[i].distance_to(l[i - 1])
		if d >= ver: return l[i].move_toward(l[i - 1], ver)
		ver -= d
	return l[0]
