# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het beginscherm: een dichte deur met بَاب erop, en ervoor jij en Stip. Een tik op de deur, en het begint. Tot die tik is het stil: een browser geeft
## daarvoor geen geluid. De eerste keer vraagt Stip om een groot mens en om de microfoon. Later staan er vijf raampjes boven de deur, een per hoofdstukje.

const HOOG := 600.0                    ## kunstpixels
const HOOFDSTUKKEN := 5
const ANTWOORD_S := 8.0

var _f := 1.0                          ## eenheden per kunstpixel
var _x := 0.0                          ## waar het plaatje begint
var _y := 0.0
var _open := false
var _bezig := false
var _zinnen := {}
var _bord := Bord.new()
var _kier := -1                        ## de deur gaat open: 0 tot 2, dan is hij open
var _jij := Stipje.maak("konijn", 2)
var _stip := Stipje.maak("muis", 0)
var _deur := Button.new()
var _mic := TextureButton.new()
var _mic_vak := Panel.new()
var _muisdeur := Button.new()          ## een grapje: wie er klopt
var _ballon := Ballon.maak("", 0.75, false)
var _beurt := 0
var _t := 0.0

func begin(_g: Dictionary) -> void:
	_zinnen = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/zinnen.json"))["zinnen"]
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_deur.name = "deur"
	for k: Button in [_deur, _muisdeur]:
		k.flat = true
		k.focus_mode = Control.FOCUS_NONE
		for w: String in ["normal", "hover", "pressed", "focus", "disabled"]: k.add_theme_stylebox_override(w, StyleBoxEmpty.new())
	_deur.pressed.connect(_op_deur)
	_mic.name = "mic"
	_mic.ignore_texture_size = true
	_mic.stretch_mode = TextureButton.STRETCH_SCALE
	_mic.hide()
	_mic_vak.position = Vector2(-10, -10)
	_mic_vak.show_behind_parent = true
	_mic_vak.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mic.add_child(_mic_vak)
	_muisdeur.name = "muisdeur"
	_muisdeur.size = Vector2(52, 56)
	_muisdeur.pressed.connect(func() -> void:
		if _bezig: return
		Geluid.speel("klop")
		_stip.hup_naar(_muisdeur.position.x - 6.0)
		_stip.doe("blij", 0.9))
	_ballon.hide()
	_bord.ondertitel = "geen"
	_bord.tikbaar = false
	_bord.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_jij.hupt = false
	for n: Node in [_bord, _jij, _stip, _muisdeur, _deur, _mic]: add_child(n)
	_bord.zet("baab", ["goud", "goud", "goud"])
	if not Staat.gegevens["klaar"].is_empty(): _zet_raampjes()
	var groot := Paneel.Knopje.maak("groot", "groot")
	groot.pressed.connect(func() -> void:
		if _bezig: return
		Geluid.speel("tik")
		Hoofd.nu.leg_op("ouder"))
	add_child(groot)
	add_child(_ballon)                                      # boven alles
	resized.connect(_leg)
	_leg()

## Een vlak uit titel.json, op het scherm.
func _vlak(naam: String, nr := -1) -> Rect2:
	var v: Array = Platen._json("res://beeld/titel.json")["vlak"][naam]
	if nr >= 0: v = v[nr]
	return Rect2(_x + v[0] * _f, _y + v[1] * _f, v[2] * _f, v[3] * _f)

## Het plaatje vult het scherm: zo breed als het scherm, of hoger als dat nodig is. Het midden ervan is altijd in beeld.
func _leg() -> void:
	_f = maxf(size.x / 270.0, size.y / HOOG)
	_x = roundf((size.x - 270.0 * _f) * 0.5)
	_y = roundf((size.y - HOOG * _f) * 0.5)
	var d := _vlak("deur")
	var b := _vlak("bord")
	_bord.position = b.position.round()
	_bord.size = b.size.round()
	_bord.zet("baab", ["goud", "goud", "goud"])
	_deur.position = Vector2(b.position.x, b.position.y)
	_deur.size = Vector2(b.size.x, d.end.y - b.position.y)
	var s := _vlak("stoep")
	_jij.position = Vector2(s.position.x + s.size.x * 0.14, s.end.y + 2.0).round()
	_stip.position = Vector2(s.position.x + s.size.x * 0.84, s.end.y - 2.0).round()
	for i in HOOFDSTUKKEN:
		var k := get_node_or_null("raam%d" % (i + 1)) as Control
		if k == null: continue
		var r := _vlak("raampjes", i)
		var g := Vector2(maxf(48.0, r.size.x), maxf(48.0, r.size.y))
		k.position = r.get_center() - g * 0.5
		k.size = g
	var m := Vector2(minf(size.x - 48.0, 300.0), 0.0)
	m.y = m.x * 110.0 / 150.0
	_mic.size = m
	_mic.position = Vector2((size.x - m.x) * 0.5, maxf(veilig().position.y + 26.0, b.get_center().y - m.y * 0.5)).round()      # midden over het bord: Stip en haar ballon blijven vrij
	_mic_vak.size = m + Vector2(20, 20)
	var muis := Rect2(_x + 231.0 * _f, _y + 415.0 * _f, 22.0 * _f, 34.0 * _f)
	_muisdeur.position = muis.get_center() - Vector2(26, 28)
	var h: Control = get_node_or_null("groot")
	if h != null: h.position = Vector2(veilig().position.x + 10.0, veilig().end.y - 58.0)
	queue_redraw()

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void:
	_plaat("open" if _open else "dicht")
	if _open: return
	if _kier >= 0: _plaat("kier#%d" % _kier)
	elif not Hoofd.rust: _plaat("gloed", 0.5 + 0.5 * sin(_t * 1.7))              # achter de deur is licht, en het ademt: tik hier

func _plaat(naam: String, a := 1.0) -> void:
	var q := Platen.plaat("titel", naam)
	draw_texture_rect(q.tex, Rect2(Vector2(_x, _y) + q.schuif * _f, q.maat() * _f), false, Color(1, 1, 1, a))

# ------------------------------------------------------------------ de raampjes

func _zet_raampjes() -> void:
	for i in HOOFDSTUKKEN:
		var k := Raam.new()
		k.name = "raam%d" % (i + 1)
		k.nr = i + 1
		k.pressed.connect(_op_raam.bind(i + 1))
		add_child(k)

class Raam extends Button:
	var nr := 1
	func _init() -> void:
		focus_mode = Control.FOCUS_NONE
		flat = true
		for w: String in ["normal", "hover", "pressed", "focus"]: add_theme_stylebox_override(w, StyleBoxEmpty.new())
	func _draw() -> void:
		var af: bool = nr in Staat.gegevens["klaar"]
		var naam := "raam#open" if af else "raam#nu" if is_er(nr) else "raam#dicht"
		var f: float = get_parent()._f
		var q := Platen.plaat("titel", naam)
		draw_texture_rect(q.tex, Rect2(size * 0.5 - Vector2(12, 14) * f + q.schuif * f, q.maat() * f), false)
	static func is_er(nr_: int) -> bool: return ResourceLoader.exists("res://verhaal/hoofdstuk%d.gd" % nr_)

func _op_raam(nr: int) -> void:
	if _bezig: return
	Geluid.speel("tik")
	if Raam.is_er(nr):
		if not Oor.kan(): Oor.vraag_microfoon()          # bij elk hoofdstukje nog eens: mocht hij al, dan merkt niemand er iets van
		_naar_binnen(nr)
	else: _zeg(["die_komt_later"])

# ------------------------------------------------------------------ de deur

func _op_deur() -> void:
	if _bezig: return
	_bezig = true
	Geluid.speel("tik")
	_stip.doe("blij", 0.8)
	if not Staat.heeft("kent_stip"): await _kennismaken()
	elif not Oor.kan(): Oor.vraag_microfoon()                # mocht hij al eens, dan gaat dit vanzelf
	if not is_inside_tree(): return
	var nr := int(Staat.gegevens["hoofdstuk"])
	_naar_binnen(nr if Raam.is_er(nr) else 1)

## De eerste keer: Stip stelt zich voor en vraagt om een groot mens, die de vraag van het toestel voorleest.
func _kennismaken() -> void:
	await _zeg(["hoi_ik_ben_stip"])
	if Oor.nu == "geen" or Oor.kan():                        # er is niets te vragen
		Staat.vlag("kent_stip")
		return
	await _zeg(["mag_ik_luisteren"])
	_mic.texture_normal = Platen.plaat("spul", "mic").tex
	_mic.show()
	await _zeg(["haal_een_groot_mens", "die_leest_de_vraag"])
	var mag: bool = await Oor.vraag_microfoon()
	if not is_inside_tree(): return
	_mic.hide()
	Staat.vlag("kent_stip")
	if not mag:                                              # een keer, en dan gaat het verhaal gewoon door; het oortje in de hoek vraagt het later weer
		await _zeg(["ik_hoor_je_niet", "vraag_een_groot_mens"])
		return
	await _zeg(["zeg_eens_hoi"])
	_stip.doe("kijk", ANTWOORD_S)
	var u: Dictionary = await Oor.beurt(PackedStringArray(), ANTWOORD_S)
	if not is_inside_tree(): return
	if u["soort"] in ["goed", "stem"]:
		_stip.doe("juich", 1.2)
		await _zeg(["ik_hoor_je"])

## Een tik op het konijn of op Stip: die hupst en giechelt. Terwijl Stip op een antwoord wacht gaat het verhaal dan ook gewoon door, zonder microfoon.
func _gui_input(e: InputEvent) -> void:
	if not is_tik(e): return
	for n: Stipje in [_stip, _jij]: if Rect2(n.position - Vector2(34, 60), Vector2(68, 72)).has_point(e.position):
		n.hup()
		n.doe("blij", 0.6)
		if not Geluid.praat() and Oor.nu != "luistert": Geluid.speel("giechel", -4.0)      # het oor zou dat voor een kind aanzien
		if n == _stip:
			Oor.laat_maar()
			Oor.stop()
		return

func _naar_binnen(nr: int) -> void:
	_bezig = true
	Geluid.speel("deur_titel")
	_ballon.hide()
	if not Hoofd.rust:
		for k in 3:
			_kier = k
			await get_tree().create_timer(0.13).timeout
			if not is_inside_tree(): return
	_open = true
	if not Hoofd.rust:
		var m := _vlak("deur").get_center().x
		_stip.hup_naar(m + 20.0)
		await get_tree().create_timer(0.4).timeout
		_jij.hup_naar(m - 24.0)
		await get_tree().create_timer(0.75).timeout
	if is_inside_tree(): Hoofd.nu.speel(nr)

## Stip zegt iets; de ballon staat boven haar.
func _zeg(ids: Array) -> void:
	_beurt += 1
	var b := _beurt
	for id: String in ids:
		_ballon.show()
		_ballon.pas(str(_zinnen[id]["tekst"]), minf(size.x - 60.0, 230.0))
		_ballon.position = Vector2(clampf(_stip.position.x - _ballon.size.x * 0.75, 14.0, size.x - _ballon.size.x - 14.0), _stip.position.y - 74.0 - _ballon.size.y)
		_stip.houding = "praat"
		_stip._even = 0.0
		var klaar := [false]
		var af := func(uit: String) -> void: if uit == "nl/" + id: klaar[0] = true
		Geluid.stem_klaar.connect(af)
		Geluid.stem("nl/" + id)
		var t := 0.0
		while not klaar[0] and t < 9.0:
			await get_tree().process_frame
			if not is_inside_tree() or b != _beurt: break
			t += get_process_delta_time()
		Geluid.stem_klaar.disconnect(af)
		if not is_inside_tree() or b != _beurt: return
		_stip.houding = "rust"
		if not Hoofd.rust: await get_tree().create_timer(0.2).timeout
		if not is_inside_tree() or b != _beurt: return
	if not _bezig: _ballon.hide()

func stand() -> Dictionary: return {"titel": {"open": _open, "bezig": _bezig}}
