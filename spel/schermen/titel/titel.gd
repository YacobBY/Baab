# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het beginscherm: een dichte deur met بَاب erop, en ervoor jij en Stip. Een tik op de deur, en het begint. Tot die tik is het stil: een browser geeft
## daarvoor geen geluid. De eerste keer vraagt Stip om een groot mens en om de microfoon. Later staan er vijf raampjes boven de deur, een per hoofdstukje.

const HOOG := 600.0                    ## kunstpixels
const HOOFDSTUKKEN := 5
const ANTWOORD_S := 8.0

var _f := 1.0                          ## eenheden per kunstpixel
var _y := 0.0                          ## waar de bovenkant van het plaatje komt
var _open := false
var _bezig := false
var _zinnen := {}
var _bord := Opschrift.maak("baab", {"midden": [135, 180], "breed": 70, "hoog": 30, "helling": 0.0})
var _jij := Stipje.maak("konijn", 2)
var _stip := Stipje.maak("muis", 0)
var _deur := Button.new()
var _mic := TextureButton.new()
var _ballon := Ballon.maak("", 0.3, false)
var _beurt := 0
var _t := 0.0

func begin(_g: Dictionary) -> void:
	_zinnen = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/zinnen.json"))["zinnen"]
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_deur.name = "deur"
	_deur.flat = true
	_deur.focus_mode = Control.FOCUS_NONE
	for w: String in ["normal", "hover", "pressed", "focus", "disabled"]: _deur.add_theme_stylebox_override(w, StyleBoxEmpty.new())
	_deur.pressed.connect(_op_deur)
	_mic.name = "mic"
	_mic.ignore_texture_size = true
	_mic.stretch_mode = TextureButton.STRETCH_SCALE
	_mic.hide()
	_ballon.hide()
	_bord.goud = 1.0
	_jij.hupt = false
	for n: Node in [_bord, _jij, _stip, _deur, _mic, _ballon]: add_child(n)
	if not Staat.gegevens["klaar"].is_empty(): _zet_raampjes()
	var groot := Paneel.Knopje.maak("groot", "groot")
	groot.pressed.connect(func() -> void:
		if _bezig: return
		Geluid.speel("tik")
		Hoofd.nu.leg_op("ouder"))
	add_child(groot)
	resized.connect(_leg)
	_leg()

func _vlak(naam: String, anders: Rect2) -> Rect2:
	var v: Array = Platen._json("res://beeld/titel.json").get("vlak", {}).get(naam, [anders.position.x, anders.position.y, anders.size.x, anders.size.y])
	return Rect2(v[0] * _f, _y + v[1] * _f, v[2] * _f, v[3] * _f)

func _leg() -> void:
	_f = size.x / 270.0
	_y = roundf((size.y - HOOG * _f) * 0.5)
	var d := _vlak("deur", Rect2(75, 210, 120, 190))
	var b := _vlak("bord", Rect2(95, 160, 80, 36))
	_deur.position = Vector2(minf(d.position.x, b.position.x), b.position.y)
	_deur.size = Vector2(maxf(d.end.x, b.end.x), d.end.y) - _deur.position
	_bord.position = b.get_center()
	_bord.scale = Vector2(_f, _f)
	_bord.gegevens = {"midden": [0, 0], "breed": b.size.x / _f, "hoog": b.size.y / _f, "helling": 0.0}
	_bord.queue_redraw()
	var s := _vlak("stoep", Rect2(40, 405, 190, 40))
	_jij.position = Vector2(s.position.x + s.size.x * 0.68, s.get_center().y).round()
	_stip.position = Vector2(s.position.x + s.size.x * 0.3, s.end.y - 6.0).round()
	for i in HOOFDSTUKKEN:
		var k := get_node_or_null("raam%d" % (i + 1)) as Control
		if k == null: continue
		var r := _vlak("raam%d" % (i + 1), Rect2(43 + i * 38, 124, 32, 36))
		var g := Vector2(maxf(48.0, r.size.x), maxf(48.0, r.size.y))
		k.position = r.get_center() - g * 0.5
		k.size = g
	var m := Vector2(minf(size.x - 40.0, 300.0), 0.0)
	m.y = m.x * 0.73
	_mic.size = m
	_mic.position = Vector2((size.x - m.x) * 0.5, maxf(veilig().position.y + 12.0, _deur.position.y))
	var h: Control = get_node_or_null("groot")
	if h != null: h.position = Vector2(veilig().end.x - 56.0, veilig().end.y - 56.0)
	queue_redraw()

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("232a52"))
	var naam := "open" if _open else "dicht"
	if Platen.heeft("titel", naam): draw_texture_rect(Platen.plaat("titel", naam).tex, Rect2(0.0, _y, size.x, HOOG * _f), false)
	else:
		draw_rect(_vlak("deur", Rect2(75, 210, 120, 190)), Color("f6e6b8") if _open else Color("3f6f9a"))
		draw_rect(_vlak("bord", Rect2(95, 160, 80, 36)), Color("6b4a33"))
	if _bezig or Hoofd.rust: return
	var b := _vlak("bord", Rect2(95, 160, 80, 36)).get_center()                # het bord gloeit: tik hier
	for i in 4: draw_circle(b, (34.0 + i * 13.0 + 3.0 * sin(_t * 2.2)) * _f * 0.75, Color(1.0, 0.86, 0.5, 0.05))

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
		var f := get_parent_control().size.x / 270.0
		if Platen.heeft("titel", naam):
			var q := Platen.plaat("titel", naam)
			draw_texture_rect(q.tex, Rect2((size - q.maat() * f) * 0.5, q.maat() * f), false)
		else: draw_rect(Rect2(size * 0.5 - Vector2(14, 17), Vector2(28, 34)), Color("ffe08a") if af else Color("3a4377"))
	static func is_er(nr_: int) -> bool: return ResourceLoader.exists("res://verhaal/hoofdstuk%d.gd" % nr_)

func _op_raam(nr: int) -> void:
	if _bezig: return
	Geluid.speel("tik")
	if Raam.is_er(nr): _naar_binnen(nr)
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
	if Platen.heeft("spul", "mic"): _mic.texture_normal = Platen.plaat("spul", "mic").tex
	_mic.show()
	await _zeg(["haal_een_groot_mens", "die_leest_de_vraag"])
	var mag: bool = await Oor.vraag_microfoon()
	if not is_inside_tree(): return
	_mic.hide()
	Staat.vlag("kent_stip")
	if not mag: return
	await _zeg(["zeg_eens_hoi"])
	_stip.doe("kijk", ANTWOORD_S)
	var u: Dictionary = await Oor.beurt(PackedStringArray(), ANTWOORD_S)
	if not is_inside_tree(): return
	if u["soort"] in ["goed", "stem"]:
		_stip.doe("juich", 1.2)
		await _zeg(["ik_hoor_je"])

func _naar_binnen(nr: int) -> void:
	_bezig = true
	Geluid.speel("deur_titel")
	_open = true
	_ballon.hide()
	if not Hoofd.rust:
		_stip.hup_naar(size.x * 0.5 - 26.0)
		await get_tree().create_timer(0.35).timeout
		_jij.hup_naar(size.x * 0.5 + 22.0)
		await get_tree().create_timer(0.6).timeout
	if is_inside_tree(): Hoofd.nu.speel(nr)

## Stip zegt iets; de ballon staat boven haar.
func _zeg(ids: Array) -> void:
	_beurt += 1
	var b := _beurt
	for id: String in ids:
		_ballon.zeg(str(_zinnen[id]["tekst"]))
		_ballon.custom_minimum_size.x = minf(size.x - 32.0, 250.0)
		_ballon.show()
		_ballon.reset_size()
		_ballon.position = Vector2(clampf(_stip.position.x - _ballon.size.x * 0.3, 14.0, size.x - _ballon.size.x - 14.0), _stip.position.y - 74.0 - _ballon.size.y)
		_stip.houding = "praat"
		_stip._even = 0.0
		var klaar := [false]
		Geluid.stem_klaar.connect(func(_i: String) -> void: klaar[0] = true, CONNECT_ONE_SHOT)
		Geluid.stem("nl/" + id)
		var t := 0.0
		while not klaar[0] and t < 9.0:
			await get_tree().process_frame
			if not is_inside_tree() or b != _beurt: return
			t += get_process_delta_time()
		_stip.houding = "rust"
		if not Hoofd.rust: await get_tree().create_timer(0.2).timeout
		if not is_inside_tree() or b != _beurt: return
	if not _bezig: _ballon.hide()

func stand() -> Dictionary: return {"titel": {"open": _open, "bezig": _bezig}}
