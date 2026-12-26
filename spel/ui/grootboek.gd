# SPDX-License-Identifier: GPL-3.0-or-later
class_name GrootBoek
extends Control
## Het grote boek, open, met een bladzijde tegelijk (ui/boekblad.gd). Een versleten plakboek met een gevlekte kaft en briefjes die eruit steken; de rug zit rechts, want zo gaat een
## Arabisch boek. De regie zegt wat er op elke bladzijde staat (kern/regie/boek.gd); omslaan, met een veeg of een tik op het hoekje, doet het boek zelf.
##   var g := GrootBoek.new()          over het hele scherm: naast het boek is het wat donkerder
##   g.leg(Rect2(8, 4, 344, 420))      hier ligt het boek, in eenheden
##   g.toon({"woord": "baab"})         deze bladzijde (BoekBlad.maak)      await g.sla_om({...}, 1)      naar de volgende; -1 = naar de vorige
##   g.vrij = true      g.vraag = f    het kind mag bladeren: f(1) of f(-1) geeft wat daar staat; {} = daar slaapt de rest

signal omgeslagen(kant: int)           ## het kind sloeg om: er ligt een andere bladzijde
signal slaapt_nog(kant: int)           ## daar is niets meer: de bladzijde viel weer terug
signal getikt(waar: String)            ## "blad" (naast het bord), "klaar" (het vinkje, of naast het boek)

const PX := PixelVak.PX
const OM_S := 0.5                      ## s: zo lang slaat een bladzijde om
const VEEG := 14.0                     ## eenheden: verder dan dit, en het is een veeg en geen tik
const GENOEG := 0.2                    ## zo ver opgetild gaat hij vanzelf verder om
const VAART := 420.0                   ## eenheden per tel: een vlugge veeg telt ook als hij kort is
const TIL := 0.34                      ## zo ver komt een bladzijde omhoog als daar de rest nog slaapt
const SNURK_S := 2.6                   ## s: zo lang duurt een snurk, in en uit
const LOKT_S := 4.0                    ## s: mag het kind bladeren, dan wipt het hoekje af en toe
## Dezelfde kleuren als het boek op de tafel in de leeszaal: pakpapier met vlekken, een rode linnen rug, en briefjes.
const KAFT := {"om": Color("4d3428"), "vol": Color("b59166"), "licht": Color("cdad7a"), "diep": Color("987658"), "rug": Color("a84d42"), "rug_diep": Color("7f3344"), "draad": Color("f5e8d5"),
	"blad": Color("e6d5af"), "blad_diep": Color("b99d70")}
const BRIEFJES := [[0.13, Color("ffdb66")], [0.27, Color("f082b4")], [0.62, Color("9fd0f0")], [0.77, Color("8cc07a")]]      ## zo ver van boven steken ze links uit
const DOEK := Color("191d42")          ## naast het boek
const MARGE := [7.0, 5.0, 11.0, 8.0]   ## kunstpixels kaft om de bladzijde: links, boven, rechts (de rug) en onder

var vrij := false:
	set(w):
		vrij = w
		_vinkje.visible = w
var vraag := Callable()
var wappert := false                   ## er ligt iemand op te snurken: de bladzijde gaat mee op en neer
var schaal := 1.0                      ## zo klein staat het hele boek als er weinig plaats is; zet dit voor leg()
var _vak := Rect2()                    ## de bladzijde, op dit doek
var _open := 1.0:                      ## 0 = nog bij het ding op de plek, 1 = open voor je neus
	set(w):
		_open = w
		_zet_open()
var balk := INF                        ## hieronder ligt de balk: daar houdt het boek geen vinger tegen
var _van := Vector2.INF                ## daar komt het vandaan
var _alles := Node2D.new()
var _kaft := Node2D.new()
var _schaduw := Node2D.new()
var _hoek := Control.new()             ## waar je tikt om om te slaan; voor de proefspeler
var _vinkje := Paneel.Knopje.maak("toeter_klaar", "sluit")
var _spil: Node2D                      ## de bladzijde die nu open ligt, hangt aan haar rechterkant
var _draait: Node2D                    ## en deze slaat net om (dat kan dezelfde zijn)
var _onder: Node2D                     ## wat eronder tevoorschijn komt
var _d := 0.0                          ## hoe ver, 0 tot 1
var _kant := 0                         ## 1 = verder, -1 = terug, 0 = er slaat niets om
var _niets := false                    ## daar slaapt de rest: hij valt weer terug
var _pen := -1                         ## deze vinger ligt op het boek ...
var _begin := Vector2.ZERO
var _nu := Vector2.ZERO
var _veegt := false                    ## ... en hij veegt
var _vlug := 0.0
var _t := 0.0
var _beweegt: Tween

func _init() -> void:
	name = "boek"
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_alles)
	_alles.add_child(_kaft)
	_kaft.draw.connect(_teken_kaft)
	_schaduw.draw.connect(_teken_schaduw)
	_hoek.name = "boek_hoekje"
	_hoek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hoek.add_to_group("tikbaar")
	add_child(_hoek)
	_vinkje.pressed.connect(func() -> void:
		Geluid.speel("tik")
		getikt.emit("klaar"))
	_vinkje.hide()
	add_child(_vinkje)
	resized.connect(queue_redraw)

# ------------------------------------------------------------------ waar het ligt

func leg(r: Rect2) -> void:
	var links := (r.position / PX).ceil() * PX
	var maat := (r.size / PX).floor()
	_vak = Rect2(links + Vector2(MARGE[0], MARGE[1]) * PX, (maat - Vector2(MARGE[0] + MARGE[2], MARGE[1] + MARGE[3])) * PX)
	for s: Variant in [_spil, _draait, _onder]: if is_instance_valid(s): _leg_blad(s)
	_hoek.size = Vector2(60, 60)
	_hoek.position = Vector2(_vak.position.x, _vak.end.y - 60.0)
	_vinkje.position = Vector2(r.position.x - 2.0, r.position.y - 2.0).round()
	_zet_open()
	_kaft.queue_redraw()
	queue_redraw()

func _leg_blad(s: Node2D) -> void:
	var b: BoekBlad = s.get_child(0)
	b.size = _vak.size
	b.position = Vector2(-_vak.size.x, 0.0)
	_zet_draai(s, _d if s == _draait else 0.0)

func _zet_open() -> void:
	var d := smoothstep(0.0, 1.0, _open)
	var m := _vak.get_center()
	var hier := Vector2(m.x, _vak.position.y + _vak.size.y * 0.5 * schaal)
	var s := lerpf(0.25, 1.0, d) * schaal
	var waar := (_van if _van != Vector2.INF else hier + Vector2(0.0, 60.0)).lerp(hier, d)
	_alles.transform = Transform2D(0.0, Vector2(s, s), 0.0, waar - m * s)
	_alles.modulate.a = minf(1.0, _open * 3.0)
	queue_redraw()

## Het boek komt van dit punt op het scherm naar je toe, of het gaat daarheen terug.
func komt(van: Vector2) -> void:
	_van = van
	if Hoofd.rust: return
	_open = 0.0
	create_tween().tween_property(self, "_open", 1.0, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func gaat() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vinkje.hide()
	if Hoofd.rust: return queue_free()
	var t := create_tween()
	t.tween_property(self, "_open", 0.0, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(queue_free)

# ------------------------------------------------------------------ bladzijden

func blad() -> BoekBlad: return _spil.get_child(0) if is_instance_valid(_spil) else null
func slaat_om() -> bool: return _kant != 0

func _hang(g: Dictionary) -> Node2D:
	var s := Node2D.new()
	s.add_child(BoekBlad.maak(g))
	_alles.add_child(s)
	_leg_blad(s)
	return s

## Zonder omslaan.
func toon(g: Dictionary) -> void:
	_klaar_met_draaien()
	if is_instance_valid(_spil): _spil.queue_free()
	_spil = _hang(g)

## Deze bladzijde komt straks: ze ligt een beeld lang onderop, dan zijn haar letters uitgerekend, en blijft het omslaan er niet op hangen.
func leg_klaar(g: Dictionary) -> void:
	if Hoofd.rust or g.is_empty() or slaat_om(): return
	var s := _hang(g)
	_alles.move_child(s, 1)
	for i in 2: await get_tree().process_frame
	if is_instance_valid(s): s.queue_free()

## Van de ene bladzijde naar de andere. Vooruit gaat de bladzijde die open ligt om, van links naar rechts, en ligt de nieuwe eronder; terug komt de vorige er weer overheen.
func sla_om(g: Dictionary, kant := 1, s := OM_S) -> void:
	_begin_draai(g, kant)
	await _draai_af(true, s)

func _begin_draai(g: Dictionary, kant: int) -> void:
	_klaar_met_draaien()
	_kant = kant
	_niets = g.is_empty()
	_d = 0.0 if kant > 0 else 1.0
	if kant > 0:
		_onder = _hang(g)
		_alles.move_child(_onder, _spil.get_index())
		if _niets: _onder.modulate = Color(0.8, 0.77, 0.8)
		_draait = _spil
	else:
		_draait = _hang(g) if not _niets else null
		_onder = _spil
	if _schaduw.get_parent() == null: _alles.add_child(_schaduw)
	_alles.move_child(_schaduw, _onder.get_index() + 1)
	_zet_d(_d)

## Zo ver is hij om: 0 = hij ligt plat, 1 = hij staat rechtop aan de rug, en dan is hij uit beeld.
func _zet_d(d: float) -> void:
	_d = d
	if is_instance_valid(_draait): _zet_draai(_draait, d)
	_schaduw.queue_redraw()

func _zet_draai(s: Node2D, d: float) -> void:
	var h := d * PI * 0.5
	s.transform = Transform2D(Vector2(maxf(0.03, cos(h)), sin(h) * 0.16), Vector2(0.0, 1.0), Vector2(_vak.end.x, _vak.position.y))
	if s == _draait or s == _spil and _kant == 0: s.modulate = Color.WHITE.lerp(Color(0.74, 0.68, 0.64), sin(h))
	s.visible = d < 0.995

func _draai_af(om: bool, s := OM_S) -> void:
	var naar := 1.0 if (_kant > 0) == om else 0.0
	if not Hoofd.rust:
		if om: Geluid.speel("bladzijde")
		_beweegt = create_tween()
		_beweegt.tween_method(_zet_d, _d, naar, maxf(0.08, absf(naar - _d) * s)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		var t := _beweegt
		while is_instance_valid(t) and t.is_running() and t == _beweegt: await get_tree().process_frame
		if t != _beweegt: return                             # er begon intussen iets anders
	_zet_d(naar)
	_klaar_met_draaien(om)

## Er slaat niets meer om. `om` = de nieuwe bladzijde ligt nu open.
func _klaar_met_draaien(om := true) -> void:
	if _kant == 0: return
	if _beweegt != null: _beweegt.kill()
	_beweegt = null
	var nieuw := _onder if _kant > 0 else _draait
	var oud := _draait if _kant > 0 else _onder
	var blijft := nieuw if om and not _niets else oud
	for s: Variant in [nieuw, oud]: if is_instance_valid(s) and s != blijft: s.queue_free()
	_spil = blijft
	_kant = 0
	_niets = false
	_draait = null
	_onder = null
	_d = 0.0
	_zet_draai(_spil, 0.0)
	_schaduw.queue_redraw()

# ------------------------------------------------------------------ vegen en tikken

## Het boek ligt over de hele plek, en een tik ernaast is klaar. Maar op de balk moet het kind gewoon bij zijn tas, het oortje en het pijltje terug kunnen, ook als het boek open ligt.
func _has_point(p: Vector2) -> bool: return Rect2(Vector2.ZERO, size).has_point(p) and p.y < balk

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch and e.pressed: _neer(e.position, e.index)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed: _neer(e.position, 0)
	else: return
	accept_event()

func _input(e: InputEvent) -> void:
	if _pen < 0 or e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenDrag and e.index == _pen or e is InputEventMouseMotion and _pen == 0: _sleep(make_input_local(e).position)
	elif e is InputEventScreenTouch and not e.pressed and e.index == _pen or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed: _op()

func _neer(p: Vector2, vinger: int) -> void:
	if _pen >= 0 or slaat_om(): return
	_pen = vinger
	_begin = p
	_nu = p
	_veegt = false
	_vlug = 0.0
	_t = 0.0

## De bladzijde gaat met de vinger mee.
func _sleep(p: Vector2) -> void:
	_vlug = lerpf(_vlug, (p.x - _nu.x) / maxf(get_process_delta_time(), 0.008), 0.5)
	_nu = p
	var ver := p.x - _begin.x
	if not _veegt:
		if not vrij or not vraag.is_valid() or slaat_om() or absf(ver) < VEEG or absf(ver) < absf(p.y - _begin.y) or not _vak.grow(20.0).has_point(_begin): return
		_veegt = true
		_begin.x += VEEG * signf(ver)
		_begin_draai(vraag.call(1 if ver > 0.0 else -1), 1 if ver > 0.0 else -1)
	if _kant == 0: return
	var d := clampf((p.x - _begin.x) * _kant / (_vak.size.x * 0.8), 0.0, 1.0)
	if _niets: d = TIL * (1.0 - exp(-d * 2.4))
	_zet_d(d if _kant > 0 else 1.0 - d)

func _op() -> void:
	var p := _nu
	_pen = -1
	if _veegt:
		_veegt = false
		var ver := _d if _kant > 0 else 1.0 - _d
		_laat_vallen(ver > GENOEG or _vlug * _kant > VAART)
	elif p.distance_to(_begin) < VEEG * 2.0: _tik(p)

func _laat_vallen(om: bool) -> void:
	var kant := _kant
	if kant == 0: return
	if _niets:
		slaapt_nog.emit(kant)
		await _draai_af(false)
	else:
		await _draai_af(om)
		if om and is_inside_tree(): omgeslagen.emit(kant)

func _tik(p: Vector2) -> void:
	if not _vak.grow(MARGE[2] * PX).has_point(p):
		getikt.emit("klaar")
		return
	if vrij and Rect2(_hoek.position, _hoek.size).has_point(p):
		blader(1)
		return
	var b := blad()
	if b == null: return
	if b.bord != null and b.bord.get_global_rect().has_point(get_global_transform() * p):
		for neer: bool in [true, false]:
			var e := InputEventScreenTouch.new()
			e.pressed = neer
			e.position = b.bord.get_global_transform().affine_inverse() * get_global_transform() * p
			b.bord._gui_input(e)
		return
	getikt.emit("blad")

## Het hoekje: naar de volgende, of naar de vorige. Is daar niets meer, dan komt hij half omhoog en valt hij terug.
func blader(kant: int) -> void:
	if not vrij or not vraag.is_valid() or slaat_om(): return
	_begin_draai(vraag.call(kant), kant)
	if _niets and not Hoofd.rust and kant > 0:
		Geluid.speel("bladzijde", -6.0)
		_beweegt = create_tween()
		_beweegt.tween_method(_zet_d, 0.0, TIL * 0.8, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		var t := _beweegt
		while is_instance_valid(t) and t.is_running() and t == _beweegt: await get_tree().process_frame
		if t != _beweegt: return
	_laat_vallen(true)

func _process(delta: float) -> void:
	_t += delta
	if vrij and _pen < 0 and not Hoofd.rust and _kant == 0 and is_instance_valid(_spil):      # het hoekje wipt: hier kan iets
		var hoe_lang := 0.7 if not wappert else 1.3
		var x := fmod(_t, LOKT_S if not wappert else SNURK_S) - (LOKT_S if not wappert else SNURK_S) + hoe_lang
		_zet_draai(_spil, (0.075 if not wappert else 0.13 + 0.02 * sin(_t * 34.0)) * sin(x / hoe_lang * PI) if x > 0.0 else 0.0)

# ------------------------------------------------------------------ tekenen

func _draw() -> void: draw_rect(Rect2(Vector2.ZERO, size), Color(DOEK, 0.5 * clampf(_open, 0.0, 1.0)))

const BUITEN := 7.0                    ## kunstpixels: zo ver steken de briefjes en de schaduw buiten de kaft
static var _kaften := {}               ## maat van de bladzijde -> plaatje. Een keer uitgerekend, en alleen de laatste blijven
func _teken_kaft() -> void:
	var maat := (_vak.size / PX).round()
	if maat.x < 40.0: return
	if not _kaften.has(maat):
		if _kaften.size() > 2: _kaften.clear()
		_kaften[maat] = ImageTexture.create_from_image(_maak_kaft(maat))
	var t: ImageTexture = _kaften[maat]
	_kaft.draw_texture_rect(t, Rect2(_vak.position - Vector2(MARGE[0] + BUITEN, MARGE[1] + BUITEN) * PX, t.get_size() * PX), false)

static func _maak_kaft(maat: Vector2) -> Image:
	var b := Rect2(Vector2(MARGE[0] + BUITEN, MARGE[1] + BUITEN), maat)
	var k := b.grow_individual(MARGE[0], MARGE[1], MARGE[2], MARGE[3])
	var beeld := Image.create_empty(int(k.end.x + BUITEN), int(k.end.y + BUITEN), false, Image.FORMAT_RGBA8)
	beeld.fill(Color(KAFT["om"], 0.0))
	var vak := func(r: Rect2, kleur: Color, hoek := 0) -> void: BoekBlad.vul(beeld, r, kleur, hoek)
	vak.call(Rect2(k.position + Vector2(2, 3), k.size), Color(0.05, 0.05, 0.15, 0.35), 4)
	for q: Array in BRIEFJES:                                # die steken eruit
		var y := roundf(b.position.y + b.size.y * q[0])
		vak.call(Rect2(k.position.x - 5.0, y, 14, 15), (q[1] as Color).darkened(0.35), 1)
		vak.call(Rect2(k.position.x - 4.0, y + 1.0, 14, 12), q[1], 1)
	vak.call(k, KAFT["om"], 4)
	vak.call(k.grow(-1.0), KAFT["vol"], 3)
	var lot := RandomNumberGenerator.new()
	lot.seed = 11
	for i in int((k.size.x + k.size.y) * 0.9):               # gevlekt, zoals een ouderwets schrift. Alleen de rand is te zien
		var langs := lot.randf() * 2.0 * (k.size.x + k.size.y)
		var p := Vector2(langs, lot.randf_range(1.0, 7.0)) if langs < k.size.x else Vector2(langs - k.size.x, k.size.y - lot.randf_range(3.0, 8.0)) if langs < 2.0 * k.size.x else Vector2(lot.randf_range(1.0, 7.0), langs - 2.0 * k.size.x)
		if p.y > k.size.y - 4.0 or p.x > k.size.x - 6.0 or p.x < 1.0 or p.y < 2.0: continue
		beeld.fill_rect(Rect2i(Vector2i(k.position + p), Vector2i(lot.randi_range(1, 4), lot.randi_range(1, 2))), KAFT["licht" if lot.randf() < 0.5 else "diep"])
	vak.call(Rect2(k.end.x - 9.0, k.position.y + 1.0, 8, k.size.y - 2.0), KAFT["rug"], 1)      # de rug: linnen, met een draad
	vak.call(Rect2(k.end.x - 9.0, k.position.y + 2.0, 1, k.size.y - 4.0), KAFT["rug_diep"])
	vak.call(Rect2(k.end.x - 3.0, k.position.y + 3.0, 1, k.size.y - 6.0), KAFT["rug_diep"])
	for y in range(int(k.position.y) + 8, int(k.end.y) - 8, 9): vak.call(Rect2(k.end.x - 6.0, y, 1, 5), KAFT["draad"])
	for i in 4:                                              # de bladzijden die nog komen, niet even lang
		vak.call(Rect2(b.position.x - 4.0 + i, b.position.y + 1.0 + i % 2, b.size.x, b.size.y + 4.0 - i), KAFT["blad_diep"], 1)
		vak.call(Rect2(b.position.x - 3.0 + i, b.position.y + 1.0 + i % 2, b.size.x, b.size.y + 3.0 - i), KAFT["blad"], 1)
	return beeld

## Wat er omslaat geeft schaduw op de bladzijde eronder.
func _teken_schaduw() -> void:
	if _kant == 0 or not is_instance_valid(_draait): return
	var vrij_ := _vak.size.x * (1.0 - cos(_d * PI * 0.5))      # zo breed is de nieuwe al te zien
	for i in 5: _schaduw.draw_rect(Rect2(_vak.position.x + maxf(0.0, vrij_ - 10.0 * (i + 1) * PX), _vak.position.y + PX, minf(vrij_, 10.0 * (i + 1) * PX), _vak.size.y - 3.0 * PX), Color(0.2, 0.12, 0.1, 0.05))
