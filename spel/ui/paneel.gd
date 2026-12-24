# SPDX-License-Identifier: GPL-3.0-or-later
class_name Paneel
extends Control
## Wat er onder de plek staat: het hoofd van wie praat met een ballon, en daaronder de tas: de speldjes van de letters die thuis zijn, en wat je bij je hebt.
##   p.zeg("stip", "blij", "Hoi! Ik ben Stip.")     p.zeg_klank("baab")     de ballon in de kleur van de hokjes: zo zeg je het
##   p.leg()                                        zet de tas zoals Staat hem kent
##   await p.vang(plaat, van, "verf")               iets vliegt met een boog naar de tas      await p.werp(plaat, naar, "pet")   en eruit
##   p.nodig(360.0)                                 zo hoog moet de balk zijn. Past niet alles naast elkaar, dan komen de spullen op een rij boven de speldjes
##   await p.speld("baa", van)                      een letter wordt een speldje

signal getikt(wat: String)             ## "ballon", "oor", "deur" of "speldje:<letter>"
signal andere_hoogte()                 ## er kwam een rij bij, of er ging er een weg

const HOOG := 160.0                    ## minstens zo hoog: ballon en tas
const HOOG_RUIM := 182.0               ## ... op een tablet
const RIJ := 56.0                      ## de tas
const RIJ_ERBIJ := 46.0                ## de spullen, als ze niet meer naast de speldjes passen
const HOOFD := Vector2(88, 88)
const VAK := 46.0                      ## zo passen er vijf naast de twee knoppen; waar je op tikt is wat ruimer
const TUSSEN := 2.0
const KRAP := 30.0                     ## zo dicht mogen de spullen op elkaar: ze liggen dan een klein stukje over elkaar. Een speldje heeft altijd zijn hele vak
const NOG_EENS := 3.0                  ## s: zo lang telt een tweede tik op de weg terug

var hoofd := PratendPortret.new()
var _ballon := Ballon.new()
var _tekst := Label.new()
var _rij := Control.new()              ## de speldjes en de spullen, elk in een Vakje; (0, 0) is waar het eerste speldje ligt
var _twee := false                     ## de spullen liggen op een eigen rij
var _krap := VAK + TUSSEN              ## zoveel ligt het ene ding naast het andere
var _onderweg := 0                     ## zoveel spullen vliegen er nu naar de tas: daar is al plaats voor
var _oor := Knopje.maak("oor", "oor")
var _deur := Knopje.maak("deur", "terug")
var _maat := 22
var _luister := 0.0                    ## 0 tot 1: hoe open het oor staat
var _gezegd := []                      ## wie, gevoel, tekst: wat er het laatst in de ballon stond
var _weg_s := 0.0                      ## s: zo lang nog wacht de weg terug op een tweede tik
var luistert := false:
	set(w):
		luistert = w
		hoofd.luistert = w

## Een knop met een plaatje uit beeld/spul.
class Knopje extends Button:
	var _naam := ""
	static func maak(naam_: String, plaat: String) -> Knopje:
		var k := Knopje.new()
		k.name = naam_
		k.theme_type_variation = "Rond"
		k.custom_minimum_size = Vector2(48, 48)
		k.size = Vector2(48, 48)
		k.focus_mode = Control.FOCUS_NONE
		k.zet(plaat)
		return k
	func zet(plaat: String) -> void:
		if plaat == _naam: return
		_naam = plaat
		queue_redraw()
	func _draw() -> void:
		if not Platen.heeft("spul", "knop/" + _naam): return
		var q := Platen.plaat("spul", "knop/" + _naam)
		var m := q.maat() * PixelVak.PX
		draw_texture_rect(q.tex, Rect2(((size - m) * 0.5 - Vector2(0, 2)).round() + Vector2(0, 2.0 if button_pressed else 0.0), m), false)

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hoofd.zet("stip")
	_ballon.links = true
	_ballon.punt = 0.45
	_ballon.add_theme_stylebox_override("panel", PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2(12, 4), 2))
	_ballon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tekst.theme_type_variation = "Dier"
	_tekst.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tekst.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tekst.add_theme_constant_override("line_spacing", -7)            # Andika is ruim: twee regels moeten naast het hoofd passen
	_tekst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ballon.add_child(_tekst)
	_rij.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for n: Control in [hoofd, _ballon, _rij, _oor, _deur]: add_child(n)
	_oor.pressed.connect(func() -> void: getikt.emit("oor"))
	_deur.pressed.connect(func() -> void: getikt.emit("deur"))
	_ballon.hide()

func _ready() -> void:
	resized.connect(_leg_uit)
	Staat.veranderd.connect(leg)
	Oor.toestand.connect(func(_n: String) -> void: _zet_oor())
	leg()
	_zet_oor()
	_leg_uit()

static func hoog(breed: float) -> float: return HOOG_RUIM if breed >= Scherm.TABLET else HOOG

func nodig(breed: float) -> float: return hoog(breed) + (RIJ_ERBIJ if _twee else 0.0)

func _leg_uit() -> void:
	var r := Hoofd.randen
	var b := Rect2(r[0], 0.0, size.x - r[0] - r[2], size.y - r[3])
	var boven := b.size.y - RIJ - 4.0 - (RIJ_ERBIJ if _twee else 0.0)
	hoofd.size = HOOFD
	hoofd.position = Vector2(b.position.x + 2.0, maxf(2.0, (boven - HOOFD.y) * 0.5 + 2.0)).round()
	var x := hoofd.position.x + HOOFD.x + 6.0
	var ruim := size.x >= Scherm.TABLET
	_maat = 25 if ruim else 22
	var h := 106.0 if ruim else 94.0                                # altijd plaats voor twee regels: dan verspringt hij niet
	_ballon.custom_minimum_size = Vector2(minf(b.end.x - x - 10.0, 470.0), h)
	_ballon.size = _ballon.custom_minimum_size
	_ballon.position = Vector2(x, maxf(7.0, (boven - h) * 0.5)).round()
	if not _tekst.has_theme_color_override("font_color"): _tekst.add_theme_font_size_override("font_size", _maat)
	_rij.position = Vector2(b.position.x + 8.0, b.end.y - RIJ + 2.0)
	_rij.size = Vector2(b.size.x - 120.0, VAK)
	_oor.position = Vector2(b.end.x - 110.0, b.end.y - RIJ + 2.0)
	_deur.position = Vector2(b.end.x - 54.0, b.end.y - RIJ + 2.0)
	_deel_in()
	queue_redraw()

# ------------------------------------------------------------------ praten

func zeg(wie: String, gevoel: String, tekst: String) -> void:
	_gezegd = [wie, gevoel, tekst]
	hoofd.zet(wie, gevoel)
	_tekst.text = tekst
	_tekst.remove_theme_color_override("font_color")
	_tekst.add_theme_font_size_override("font_size", _maat)
	_tekst.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_ballon.show()

## Een Arabisch woord in gewone letters, terwijl het klinkt.
func zeg_klank(latijn: String) -> void:
	_tekst.text = latijn
	_tekst.add_theme_color_override("font_color", Bord.KLANK)
	_tekst.add_theme_font_size_override("font_size", 38)
	_tekst.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ballon.show()

## Weer wat er stond voor er even een letter klonk.
func zeg_weer() -> void:
	if _gezegd.is_empty(): _ballon.hide()
	else: zeg(_gezegd[0], _gezegd[1], _gezegd[2])

## De ballon gaat weg, en komt ook niet terug met zeg_weer(). In de balk zit weer Stip: op haar tikt een kind om hulp.
func stil() -> void:
	_gezegd = []
	_ballon.hide()
	hoofd.zet("stip")

## Staat er nog een klank van net ("naa"), dan gaat die weg. Wat Stip zei blijft staan.
func klank_weg() -> void: if _tekst.has_theme_color_override("font_color"): stil()

## Zoveel ruimte is er boven de ballon.
func leeg_boven() -> float: return _ballon.position.y

func toon_weg(ja: bool) -> void: _deur.visible = ja
func toon_oor(ja: bool) -> void: _oor.visible = ja

## Het pijltje terug: de eerste tik laat het wiebelen, pas de tweede gaat echt terug. Een kind dat overal op tikt raakt anders zijn plek kwijt.
func vraag_weg(terug: Callable) -> void:
	Geluid.speel("tik")
	if _weg_s > 0.0 or Hoofd.rust:
		terug.call()
		return
	_weg_s = NOG_EENS
	_deur.pivot_offset = _deur.size * 0.5
	var t := create_tween()
	for h: float in [-0.22, 0.2, -0.14, 0.1, 0.0]: t.tween_property(_deur, "rotation", h, 0.07)
func tekst() -> String: return _tekst.text if _ballon.visible else ""

func _gui_input(e: InputEvent) -> void:
	if not Scherm.is_tik(e): return
	accept_event()
	if Rect2(hoofd.position, Vector2(size.x, HOOFD.y)).has_point(e.position):
		getikt.emit("ballon")
		return
	var raak := _rij.get_children().filter(func(k: Control) -> bool: return Rect2(_rij.position + k.position, k.size).grow(1.0).has_point(e.position))
	if raak.is_empty(): return
	raak.sort_custom(func(a: Control, b: Control) -> bool: return _ver(a, e.position) < _ver(b, e.position))      # liggen ze over elkaar, dan het dichtstbijzijnde
	var k: Control = raak[0]
	if k.has_meta("letter"): getikt.emit("speldje:" + str(k.get_meta("letter")))
	else:                                                    # iets uit de tas: een hupje, meer niet
		Geluid.speel("plop")
		hup(str(k.get_meta("wat")))

func _ver(k: Control, p: Vector2) -> float: return absf(_rij.position.x + k.position.x + k.size.x * 0.5 - p.x)

# ------------------------------------------------------------------ de tas

## Eerst de letters, van rechts naar links zoals overal; dan de spullen.
func leg() -> void:
	var letters: Array = Staat.gegevens["thuis"].map(func(l: String) -> String: return "speld/" + l)
	letters.reverse()
	var wil: Array = letters + Staat.tas.map(func(d: String) -> String: return "tas/" + d)
	var is_: Array = _rij.get_children().map(func(k: Node) -> String: return str(k.get_meta("wat")))
	if wil != is_:
		for k in _rij.get_children():
			_rij.remove_child(k)
			k.queue_free()
		for w: String in wil: _rij.add_child(_vakje(w))
	_deel_in()

## Wie ligt waar. Vijf naast elkaar past altijd; daarna schuiven de spullen wat op elkaar, en past dat ook niet, dan krijgen ze een eigen rij.
func _deel_in() -> void:
	if size.x < 100.0: return
	var letters: int = Staat.gegevens["thuis"].size()
	var spullen: int = Staat.tas.size() + _onderweg
	var naast := func(breed: float) -> float: return minf(VAK + TUSSEN, (breed - VAK) / (spullen - 1.0) if spullen > 1 else INF if breed >= VAK else 0.0)
	_krap = naast.call(_rij.size.x - letters * (VAK + TUSSEN))
	var twee := spullen > 0 and _krap < KRAP
	if twee: _krap = naast.call(_rij.size.x + 104.0)         # daar staan geen knoppen naast
	for i in _rij.get_child_count(): (_rij.get_child(i) as Control).position = _vakplek(i, letters, twee)
	if twee == _twee: return
	_twee = twee
	_leg_uit()
	andere_hoogte.emit()

func _vakplek(i: int, letters: int, twee: bool) -> Vector2:
	if i < letters: return Vector2(i * (VAK + TUSSEN), 0.0)
	return Vector2(roundf((0.0 if twee else letters * (VAK + TUSSEN)) + (i - letters) * _krap), -RIJ_ERBIJ if twee else 0.0)

func _vakje(wat: String) -> Control:
	var v := Vakje.new()
	v.set_meta("wat", wat)
	v.wat = wat
	if wat.begins_with("speld/"): v.set_meta("letter", wat.get_slice("/", 1))
	v.size = Vector2(VAK, VAK)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v

## Een plek in de tas: een ding, of een speldje.
class Vakje extends Control:
	var wat := ""
	var groei := 1.0:
		set(w):
			groei = w
			queue_redraw()
	func _draw() -> void:
		var m := size * 0.5
		draw_set_transform(m - m * groei, 0.0, Vector2(groei, groei))
		if wat.begins_with("speld/"):
			var l := wat.get_slice("/", 1)
			PixelVak._vorm(get_canvas_item(), Rect2(m - Vector2(21, 21), Vector2(42, 42)), Stijl.RAND, 5)
			PixelVak._vorm(get_canvas_item(), Rect2(m - Vector2(21, 21), Vector2(42, 42)).grow(-2.0 * PixelVak.PX), Color("3a4377"), 4)
			var t := TekenVlak.plaat(l + "_los", 14.0 if l == "alif" else 17.0)
			var b := t.get_size() * PixelVak.PX
			draw_texture_rect(t, Rect2((m - b * 0.5).round(), b), false)
		elif Platen.heeft("spul", wat):
			var q := Platen.plaat("spul", wat)
			var b := q.maat() * PixelVak.PX
			draw_texture_rect(q.tex, Rect2((m - b * 0.5).round(), b), false)

func vakje(wat: String) -> Control:
	for k: Control in _rij.get_children(): if k.get_meta("wat") == wat: return k
	return null

## Waar het ding komt dat nu onderweg is, op het scherm.
func _volgend() -> Vector2: return _rij.global_position + _vakplek(Staat.gegevens["thuis"].size() + Staat.tas.size() + maxi(0, _onderweg - 1), Staat.gegevens["thuis"].size(), _twee) + Vector2(VAK, VAK) * 0.5

## Iets vliegt met een boog van `van` (op het scherm) naar de tas, en zit er dan in.
func vang(plaat: Platen.Plaat, van: Vector2, id: String) -> void:
	if not Hoofd.rust and plaat != null and not id in Staat.tas:
		_onderweg += 1                                       # nu al opschuiven: dan landt het waar het blijft liggen
		_deel_in()
		var s := _los(plaat)
		await _vlieg(s, van, _volgend())
		s.queue_free()
		_onderweg -= 1
	Staat.pak(id)
	leg()
	hup("tas/" + id)
	Geluid.speel("tas_in")

## Iets vliegt met een boog uit de tas naar `naar` (op het scherm), en is er dan niet meer.
func werp(plaat: Platen.Plaat, naar: Vector2, id: String) -> void:
	var k := vakje("tas/" + id)
	if not Hoofd.rust and plaat != null and k != null:
		Geluid.speel("zwiep")
		k.modulate.a = 0.0                                   # zijn plaats blijft nog even leeg
		var s := _los(plaat)
		await _vlieg(s, k.get_global_rect().get_center(), naar)
		s.queue_free()
		Geluid.speel("plop")
	Staat.geef(id)
	leg()

func _los(plaat: Platen.Plaat) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = plaat.tex
	s.scale = Vector2.ONE * PixelVak.PX
	s.z_index = 50
	add_child(s)
	return s

## Een letter die net thuiskwam krimpt en wordt een speldje. `van` = waar hij nu staat, op het scherm.
func speld(letter: String, van: Rect2) -> void:
	if not Staat.is_thuis(letter):
		if not Hoofd.rust:
			var s := Sprite2D.new()
			s.texture = TekenVlak.plaat(letter + "_los", 110.0)
			var groot := maxf(van.size.y, 60.0) / s.texture.get_height()
			s.scale = Vector2.ONE * groot
			s.z_index = 50
			add_child(s)
			await _vlieg(s, van.get_center(), _rij.global_position + Vector2(VAK, VAK) * 0.5, 30.0 / s.texture.get_height() / groot)      # vooraan; wie er al zat schuift op
			s.queue_free()
		Staat.thuis(letter)
		leg()
	hup("speld/" + letter)
	Geluid.speel("ster")

func hup(wat: String) -> void:
	var k := vakje(wat)
	if k == null or Hoofd.rust: return
	var t := create_tween()
	t.tween_property(k, "groei", 1.35, 0.09)
	t.tween_property(k, "groei", 0.92, 0.1)
	t.tween_property(k, "groei", 1.0, 0.1)

func _vlieg(s: Node2D, van: Vector2, naar: Vector2, klein := 1.0) -> void:
	var m := s.scale
	var hoog := Vector2((van.x + naar.x) * 0.5, minf(van.y, naar.y) - 90.0)
	var t := create_tween()
	t.tween_method(func(d: float) -> void:
		s.global_position = van.lerp(hoog, d).lerp(hoog.lerp(naar, d), d)
		s.scale = m * lerpf(1.0, klein, d), 0.0, 1.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished

# ------------------------------------------------------------------ het oor

func _zet_oor() -> void: _oor.zet("oor" if Oor.kan() else "oor_uit")

func _process(delta: float) -> void:
	var was := _luister
	_weg_s = maxf(0.0, _weg_s - delta)
	_luister = move_toward(_luister, 1.0 if luistert else 0.0, delta * 6.0)
	if _luister > 0.0 or was > 0.0: queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Stijl.PAPIER)
	draw_rect(Rect2(0, 0, size.x, 2.0 * PixelVak.PX), Stijl.RAND)
	draw_rect(Rect2(0, size.y - RIJ - Hoofd.randen[3] - 2.0 - (RIJ_ERBIJ if _twee else 0.0), size.x, PixelVak.PX), Color(Stijl.RAND, 0.25))
	if _luister <= 0.0: return
	# het oor staat open: boven haar oren komen boogjes tevoorschijn, en hoe harder je stem, hoe meer
	var n := PixelVak.PX
	for kant: float in [-1.0, 1.0]:
		var m := ((hoofd.position + Vector2(HOOFD.x * (0.5 + 0.27 * kant), HOOFD.y * 0.3)) / n).round()
		for i in 3:
			var golf := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 230.0 - i * 1.1) if not Hoofd.rust else 1.0
			var aan := _luister * clampf(golf * 0.55 + Oor.sterkte * 3.0 - i * 0.35 + 0.25, 0.0, 1.0)
			var r := 12.0 + i * 5.0
			for k in range(-6, 7):
				var h := -PI * 0.5 + kant * 0.5 + k * 0.11
				draw_rect(Rect2((m + Vector2.from_angle(h) * r).round() * n, Vector2(2, 2) * n), Color(Bord.KLANK, aan))
