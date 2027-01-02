# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het beginscherm: een dichte deur met بَاب erop, en ervoor jij en Stip. Een tik op de deur, en het begint. Tot die tik is het stil: een browser geeft
## daarvoor geen geluid. De eerste keer vraagt Stip om een groot mens en om de microfoon; het toestel stelt zijn vraag pas na een tik op het plaatje.
## Later staan er vijf raampjes boven de deur, een per hoofdstukje. De deur gaat naar waar het kind was; een raampje naar dat hoofdstukje, ook als het al uit is.
## Elk verhaal heeft zijn eigen woord op de deur, en zijn eigen vijf raampjes. Is het eerste verhaal uit, dan hangt onder de lamp een klein bordje met het woord van het andere:
## een tik, en ze ruilen van plaats. Zijn het er drie, dan staat op het bordje steeds het volgende: na drie tikken is het weer rond.

const HOOG := 600.0                    ## kunstpixels
const HOOFDSTUKKEN := Staat.PER_VERHAAL
const WOORD := {1: "baab", 2: "toet", 3: "kitaab", 4: "sjams", 5: "choebz", 6: "bahr", 7: "boerdj", 8: "al_baaboe", 11: "chalfa_l_baabi", 14: "fataha_l_baaba", 17: "kaatib", 20: "man_fataha_l_baab"}      ## wat er op de deur staat, per verhaal
const BORDJE := Rect2(5, 257, 56, 46)  ## hier hangt het kleine bordje, in kunstpixels: onder de lamp
const ANTWOORD_S := 8.0
const STEM_VAN := "Arabische stem: elevenlabs.io\nBuilt with Fish Audio"      ## de tweede regel precies zo, in het Engels: dat vraagt de licentie van de stem van verhaal 4

var _f := 1.0                          ## eenheden per kunstpixel
var _x := 0.0                          ## waar het plaatje begint
var _y := 0.0
var _open := false
var _bezig := false
var _bord := Bord.new()
var _verhaal := 1                      ## dit verhaal staat er nu op de deur ...
var _bordje: Bordje                    ## ... en dit is het bordje van het andere; null = er is er nog maar een
var _ander := Button.new()
var _kier := -1                        ## de deur gaat open: 0 tot 2, dan is hij open
var _jij := Stipje.maak("konijn", 2)
var _stip := Stipje.maak(Stipje.PLAAT, 0)
var _deur := Button.new()
var _mic := TextureButton.new()
var _mic_vak := Panel.new()
var _muisdeur := Button.new()          ## een grapje: wie er klopt
var _ballon := Ballon.maak("", 0.75, false)
var _stem := Label.new()               ## wie de Arabische stem maakte. Dat moet in de titel staan zolang er geluid van het gratis abonnement in het spel zit (stem/ar/HERKOMST.md)
var _beurt := 0
var _t := 0.0

func begin(g: Dictionary) -> void:                       # "zin": wat Stip zegt als het kind hier terugkomt
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_deur.name = "deur"
	for k: Button in [_deur, _muisdeur, _ander]:
		k.flat = true
		k.focus_mode = Control.FOCUS_NONE
		for w: String in ["normal", "hover", "pressed", "focus", "disabled"]: k.add_theme_stylebox_override(w, StyleBoxEmpty.new())
	_deur.pressed.connect(_op_deur)
	_mic.name = "mic"
	_mic.ignore_texture_size = true
	_mic.stretch_mode = TextureButton.STRETCH_SCALE
	_mic.pressed.connect(func() -> void:
		if _keus != "": return
		Geluid.speel("tik")
		_keus = "plaatje")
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
	_verhaal = Hoofd.verhaal_nu()
	_ander.name = "ander_verhaal"
	_ander.pressed.connect(_ruil)
	_ander.hide()
	for n: Node in [_bord, _jij, _stip, _muisdeur, _deur, _ander, _mic]: add_child(n)
	if _open_verhalen().size() > 1: _hang_bordje()
	if Staat.gegevens["klaar"].any(func(nr: Variant) -> bool: return Staat.in_deur(int(nr))): _zet_raampjes()
	var groot := Paneel.Knopje.maak("groot", "groot")
	groot.pressed.connect(func() -> void:
		if _bezig: return
		Geluid.speel("tik")
		Hoofd.nu.leg_op("ouder"))
	add_child(groot)
	var profiel := Spelerplaatje.maak(Staat.dier_van(Staat.speler), "profiel")      # wie er speelt. Een tik: de profielen (schermen/profielen)
	profiel.pressed.connect(func() -> void:
		if _bezig: return
		Geluid.speel("tik")
		Hoofd.nu.leg_op("profielen"))
	add_child(profiel)
	if Spelletje.iets_open():                                # het broodje: hier zijn de spelletjes (schermen/spelletjes)
		var brood := Broodje.new()
		brood.pressed.connect(func() -> void:
			if _bezig: return
			Geluid.speel("tik")
			Hoofd.nu.ga("spelletjes"))
		add_child(brood)
		Hoofd.nu.lees_vast(["res://ui/spelbeeld.gd", "res://schermen/spelletjes/spelletjes.tscn", "res://schermen/spel/spel.tscn"], 0.8)
	if Straat.meer_dan_een():                                # de straat met de andere deuren (schermen/straat)
		var deuren := Deurtjes.new()
		deuren.pressed.connect(func() -> void:
			if _bezig: return
			Geluid.speel("tik")
			Staat.vlag("zag_deuren")
			Hoofd.nu.ga("straat"))
		add_child(deuren)
	for na: float in [0.3, 1.0, 2.5]: get_tree().create_timer(na).timeout.connect(func() -> void: if is_inside_tree(): _leg())      # de pagina zet haar knop pas neer als ze weet dat dit het beginscherm is
	_stem.name = "stem_van"
	_stem.text = STEM_VAN
	_stem.add_theme_font_override("font", Stijl.LEES)
	_stem.add_theme_font_size_override("font_size", 13)
	_stem.add_theme_constant_override("line_spacing", -7)
	_stem.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_stem.add_theme_color_override("font_color", Stijl.INKT)
	_stem.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stem.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_stem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stem)
	add_child(_ballon)                                      # boven alles
	_ballon.mouse_filter = Control.MOUSE_FILTER_IGNORE         # een tik op de ballon is voor wat eronder staat
	resized.connect(_leg)
	_leg()
	if g.has("zin"): _zeg([g["zin"]])
	elif Spelletje.iets_open() and Staat.nu > 0 and not Staat.heeft("zag_broodje"): _wijs_het_broodje()
	elif Straat.meer_dan_een() and Staat.nu > 0 and not Staat.heeft("zag_deuren") and Staat.gegevens["klaar"].size() >= Staat.PER_VERHAAL: _wijs_de_deuren()

## De eerste keer dat het broodje er ligt, en het kind net gespeeld heeft (dan mag er geluid zijn): Stip zegt dat je erop kunt tikken, en het broodje springt.
func _wijs_het_broodje() -> void:
	await _even(1.0)
	if _bezig: return
	Staat.vlag("zag_broodje")
	(get_node("spelletjes") as Broodje).springt = 6.0
	_zeg(["kijk_een_broodje"])

## De eerste keer dat er meer deuren zijn, en het kind al een verhaal uit heeft: Stip zegt het, en de deurtjes springen.
func _wijs_de_deuren() -> void:
	await _even(1.0)
	if _bezig: return
	Staat.vlag("zag_deuren")
	(get_node("deuren") as Deurtjes).springt = 6.0
	_zeg(["kijk_nog_meer_deuren"])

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
	_schrijf_op(_bord, _verhaal)
	if _bordje != null:
		_bordje.position = Vector2(_x, _y) + BORDJE.get_center() * _f
		_bordje.scale = Vector2.ONE * _f
		_bordje.woord = WOORD[_ander_verhaal()]
		_ander.position = Vector2(_x, _y) + BORDJE.position * _f
		_ander.size = BORDJE.size * _f
	_deur.position = Vector2(b.position.x, b.position.y)
	_deur.size = Vector2(b.size.x, d.end.y - b.position.y)
	var s := _vlak("stoep")
	_jij.position = Vector2(s.position.x + s.size.x * 0.14, s.end.y + 2.0).round()
	_stip.position = Vector2(s.position.x + s.size.x * 0.84, s.end.y - 2.0).round()
	for i in HOOFDSTUKKEN:
		var k := get_node_or_null("raam%d" % (Hoofd.eerste_van(_verhaal) + i)) as Control
		if k == null: continue
		var r := _vlak("raampjes", i)
		var g := Vector2(maxf(48.0, r.size.x), maxf(48.0, r.size.y))
		k.position = r.get_center() - g * 0.5
		k.size = g
	var m := Vector2(minf(size.x - 48.0, 300.0), 0.0)
	m.y = m.x * 110.0 / 150.0
	_mic.size = m
	_mic.pivot_offset = m * 0.5
	_mic.position = Vector2((size.x - m.x) * 0.5, maxf(veilig().position.y + 26.0, b.get_center().y - m.y * 0.5)).round()      # midden over het bord: Stip en haar ballon blijven vrij
	_mic_vak.size = m + Vector2(20, 20)
	var muis := Rect2(_x + 231.0 * _f, _y + 415.0 * _f, 22.0 * _f, 34.0 * _f)
	_muisdeur.position = muis.get_center() - Vector2(26, 28)
	var pr := get_node_or_null("profiel") as Control         # rechtsboven. Op een telefoon zit daar al de knop van het hele scherm (web/shell.html): dan ernaast
	if pr != null: pr.position = Vector2(veilig().end.x - 8.0 - Spelerplaatje.MAAT - (NAAST_VOL if _vol_knop() else 0.0), veilig().position.y + 8.0)
	var brood := get_node_or_null("spelletjes") as Control   # linksboven, tegenover het profiel
	if brood != null: brood.position = veilig().position + Vector2(8, 14)
	var deuren := get_node_or_null("deuren") as Control        # onder het broodje
	if deuren != null: deuren.position = veilig().position + Vector2(8, 14 + (66 if brood != null else 0))
	var h: Control = get_node_or_null("groot")
	if h != null: h.position = Vector2(veilig().position.x + 10.0, veilig().end.y - 58.0)
	_stem.size = Vector2(190.0, 49.0)                                        # onderaan in het midden: tussen jou en Stip door, en naast het knopje voor grote mensen
	_stem.position = Vector2(veilig().get_center().x - _stem.size.x * 0.5, veilig().end.y - 51.0).round()
	queue_redraw()

## Elk beeld. Wie hierop wacht houdt vanzelf op als het kind al ergens anders is; op een beeld of een timer van de boom wachten geeft dan een fout.
signal _beeld()
func _even(s: float) -> void:
	var t := 0.0
	while t < s:
		await _beeld
		t += get_process_delta_time()

func _process(delta: float) -> void:
	_t += delta
	_beeld.emit()
	queue_redraw()

## Achter een andere deur is alles een tint anders: zo zie je dat je ergens anders bent. Het woord op de deur zegt waar.
const TINT := {2: Color(1.0, 0.9, 0.86), 3: Color(0.93, 0.89, 1.0), 4: Color(1.0, 0.96, 0.82), 5: Color(0.9, 1.0, 0.9), 6: Color(0.88, 0.92, 1.0)}
func _draw() -> void:
	_plaat("open" if _open else "dicht", 1.0, TINT.get(Staat.deur, Color.WHITE))
	if _open: return
	if lamp_brandt(): _lamp_van_de_toren()
	if _kier >= 0: _plaat("kier#%d" % _kier)
	elif not Hoofd.rust: _plaat("gloed", 0.5 + 0.5 * sin(_t * 1.7))              # achter de deur is licht, en het ademt: tik hier

## Is het laatste hoofdstukje een keer uit (35, docs/VERHAAL-7.md), dan staat hier voortaan de toren, klein boven het dak, en zijn lamp draait. Op een brede tablet valt de lucht buiten beeld: daar zie je alleen
## dat de lantaarn aan de muur warmer schijnt. [x, y, breed, hoog, kleur] in kunstpixels.
const TOREN := [[114, 70, 12, 16, "F4EADB"], [114, 73, 12, 4, "D9705C"], [114, 81, 12, 4, "D9705C"], [123, 70, 3, 16, "7A628855"], [112, 68, 16, 2, "5B4A6E"], [116, 61, 8, 7, "FFF3B0"], [116, 61, 1, 7, "5B4A6E"], [123, 61, 1, 7, "5B4A6E"], [115, 59, 10, 2, "5B4A6E"], [118, 57, 4, 2, "5B4A6E"]]
const LAMP := Vector2(120, 64)
const LANTAARN := Vector2(34, 231)
const BAAN_LANG := 58.0
static func lamp_brandt() -> bool: return Hoofd.eerste_van(7) + HOOFDSTUKKEN - 1 in Staat.gegevens["klaar"]
func _lamp_van_de_toren() -> void:
	var vak := func(x: float, y: float, b: float, h: float, k: Color) -> void: draw_rect(Rect2(Vector2(_x, _y) + Vector2(x, y) * _f, Vector2(b, h) * _f), k)
	for q: Array in TOREN: vak.call(q[0], q[1], q[2], q[3], Color(q[4]))
	var opzij := cos(_t * 0.7) if not Hoofd.rust else 1.0
	for kant: float in [-1.0, 1.0]:                          # twee banen, tegenover elkaar: ze worden korter als ze naar ons toe draaien
		var x := 6.0
		while x < BAAN_LANG * absf(opzij):
			var half := roundf(1.0 + x * 0.12)
			vak.call(LAMP.x + kant * x - (2.0 if kant < 0.0 else 0.0), LAMP.y - half, 2.0, half * 2.0, Color(1.0, 0.95, 0.55, 0.75 * (1.0 - x / BAAN_LANG)))
			x += 2.0
	for g: float in [9.0, 6.0]: vak.call(LAMP.x - g, LAMP.y - g * 0.7, g * 2.0, g * 1.4, Color(1.0, 0.94, 0.6, 0.22 + 0.2 * absf(sin(_t * 0.7))))
	for g: float in [22.0, 13.0]: vak.call(LANTAARN.x - g, LANTAARN.y - g * 0.8, g * 2.0, g * 1.6, Color(1.0, 0.93, 0.6, 0.12 + 0.05 * sin(_t * 1.7)))

func _plaat(naam: String, a := 1.0, tint := Color.WHITE) -> void:
	var q := Platen.plaat("titel", naam)
	draw_texture_rect(q.tex, Rect2(Vector2(_x, _y) + q.schuif * _f, q.maat() * _f), false, Color(tint, a))

# ------------------------------------------------------------------ de raampjes

func _zet_raampjes() -> void:
	for i in HOOFDSTUKKEN:
		var k := Raam.new()
		k.nr = Hoofd.eerste_van(_verhaal) + i
		k.name = "raam%d" % k.nr
		k.pressed.connect(_op_raam.bind(k.nr))
		add_child(k)
		move_child(k, _mic.get_index())                  # achter het plaatje van de microfoon (sommige browsers vergeten een ja, dan vraagt Stip het nog eens), en ook na het ruilen achter de ballon

class Raam extends Button:
	var nr := 1
	func _init() -> void:
		focus_mode = Control.FOCUS_NONE
		flat = true
		for w: String in ["normal", "hover", "pressed", "focus"]: add_theme_stylebox_override(w, StyleBoxEmpty.new())
	## open = uitgespeeld · nu = dit is aan de beurt · dicht = komt nog
	func hoe() -> String: return "open" if nr in Staat.gegevens["klaar"] else "nu" if nr == Staat.aan_de_beurt() and Hoofd.is_er(nr) else "dicht"
	func _draw() -> void:
		var f: float = get_parent()._f
		var q := Platen.plaat("titel", "raam#" + hoe())
		draw_texture_rect(q.tex, Rect2(size * 0.5 - Vector2(12, 14) * f + q.schuif * f, q.maat() * f), false)

# ------------------------------------------------------------------ het andere verhaal

## De verhalen waar het kind in mag: het eerste, en elk volgend als dat ervoor uit is, en het er in deze uitgave ook is.
static func _open_verhalen() -> Array:
	var eerste := Staat.verhaal(int(Staat.DEUREN[Staat.deur - 1][0]))      # alleen de verhalen achter deze deur (docs/REEKS.md)
	return WOORD.keys().filter(func(v: int) -> bool: return Staat.in_deur(Hoofd.eerste_van(v)) and (v == eerste or Staat.aan_de_beurt() >= Hoofd.eerste_van(v) and Hoofd.is_er(Hoofd.eerste_van(v))))
func _ander_verhaal() -> int:
	var l := _open_verhalen()
	return l[(l.find(_verhaal) + 1) % l.size()]

func _schrijf_op(b: Bord, v: int) -> void: b.zet(WOORD[v], Woorden.woord(WOORD[v])["letters"].map(func(_l: Dictionary) -> String: return "goud"))

func _hang_bordje() -> void:
	_bordje = Bordje.new()
	add_child(_bordje)
	move_child(_bordje, _bord.get_index())
	_ander.show()

## Een klein bordje van hetzelfde hout, op de kunstpixels van het plaatje: zo klein kan het grote bord niet.
class Bordje extends Node2D:
	var woord := "":
		set(w):
			if w == woord: return
			woord = w
			for k in get_children(): k.free()
			var o := Opschrift.maak(w, {"midden": [0, 0], "breed": BORDJE.size.x - 12.0, "hoog": BORDJE.size.y - 12.0, "helling": 0.0})
			o.z_index = 0
			o.wakker(true)
			add_child(o)
	func _draw() -> void:
		var h := Bord.HOUT
		var vak := func(erin: float, kleur: String, bij := Rect2()) -> void: draw_rect(Rect2(-BORDJE.size * 0.5, BORDJE.size).grow(-erin) if not bij.has_area() else Rect2(bij.position - BORDJE.size * 0.5, bij.size), h[kleur])
		var b := BORDJE.size
		draw_rect(Rect2(-b * 0.5 + Vector2(2, 3), b), h["schaduw"])
		vak.call(0, "om")
		vak.call(1, "lijst")
		vak.call(0, "lijst_licht", Rect2(1, 1, b.x - 2, 1))
		vak.call(0, "lijst_donker", Rect2(1, b.y - 2, b.x - 2, 1))
		vak.call(4, "om")
		vak.call(5, "vlak")
		for y: float in [17.0, 30.0]: vak.call(0, "naad", Rect2(5, y, b.x - 10, 1))
		for q: Array in [[9, 10, 11], [31, 13, 9], [20, 23, 14], [40, 26, 8], [8, 36, 9], [33, 38, 13]]: vak.call(0, "nerf", Rect2(q[0], q[1], q[2], 1))
		for x: float in [2.0, b.x - 4.0]: vak.call(0, "beslag", Rect2(x, 2, 2, 2))      # twee spijkertjes

## De bordjes ruilen van plaats, en de raampjes horen nu bij het andere verhaal. De Arabische stem zegt wat er op de deur staat.
func _ruil() -> void:
	if _bezig: return
	_verhaal = _ander_verhaal()
	Geluid.speel("tik")
	Geluid.stem("ar/woord_" + WOORD[_verhaal])
	for i in range(get_child_count() - 1, -1, -1):
		var k := get_child(i)
		if k is Raam:
			remove_child(k)
			k.queue_free()
	_zet_raampjes()
	_leg()
	if Hoofd.rust: return
	_bord.pivot_offset = _bord.size * 0.5
	for b: CanvasItem in [_bord, _bordje]:
		var groot: Vector2 = b.get("scale") if b != _bord else Vector2.ONE
		b.create_tween().tween_property(b, "scale", groot, 0.28).from(groot * 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _op_raam(nr: int) -> void:
	if _bezig: return
	Geluid.speel("tik")
	if Hoofd.is_er(nr):
		_bezig = true
		await _kennismaken()
		if is_inside_tree(): _naar_binnen(nr)
	else: _zeg(["die_komt_later"])

## Een warm broodje met een Baa erin: een tik, en je kiest een spelletje. Af en toe hupt het even, dan ziet een kind dat je erop kunt tikken.
## Twee kleine deuren naast elkaar: daar is de straat met de andere deuren.
class Deurtjes extends Button:
	var springt := 0.0
	var _t := 0.0
	func _init() -> void:
		name = "deuren"
		flat = true
		focus_mode = Control.FOCUS_NONE
		size = Vector2(72, 60)
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		for w: String in ["normal", "hover", "pressed", "focus", "disabled"]: add_theme_stylebox_override(w, StyleBoxEmpty.new())
	func _process(delta: float) -> void:
		_t += delta
		springt = maxf(0.0, springt - delta)
		queue_redraw()
	func _draw() -> void:
		var hup := absf(sin(_t * 7.0)) * 8.0 * minf(1.0, springt) if springt > 0.0 and not Hoofd.rust else 0.0
		draw_texture_rect(TekenLicht.gloed(), Rect2(size * 0.5 - Vector2(44, 38), Vector2(88, 76)), false, Color(1.0, 0.86, 0.5, 0.4))
		for i in 2:
			var v := Rect2(12.0 + i * 26.0, 10.0 - hup * (1.0 if i == 0 else 0.6), 22.0, 40.0)
			var hout := Color(str(Straat.DEUR[Staat.deur % Straat.DEUR.size() if i == 1 else Staat.deur - 1]["kleur"]))
			for laag: Array in [[2.0, Color("5a3a22")], [0.0, hout]]:
				var r: float = laag[0]
				draw_rect(Rect2(v.position.x + 4.0 - r, v.position.y - r, v.size.x - 8.0 + 2.0 * r, 4.0 + r), laag[1])
				draw_rect(Rect2(v.position.x + 2.0 - r, v.position.y + 2.0 - r, v.size.x - 4.0 + 2.0 * r, 4.0 + r), laag[1])
				draw_rect(Rect2(v.position.x - r, v.position.y + 5.0 - r, v.size.x + 2.0 * r, v.size.y - 5.0 + 2.0 * r), laag[1])
			draw_rect(Rect2(v.position.x + 3.0, v.position.y + 22.0, 3, 3), Color("ffd35a"))

class Broodje extends Button:
	var springt := 0.0                 ## s: zo lang springt het achter elkaar, want Stip heeft het erover
	var _t := 0.0
	func _init() -> void:
		name = "spelletjes"
		flat = true
		focus_mode = Control.FOCUS_NONE
		size = Vector2(72, 60)
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		for w: String in ["normal", "hover", "pressed", "focus", "disabled"]: add_theme_stylebox_override(w, StyleBoxEmpty.new())
	func _process(delta: float) -> void:
		_t += delta
		springt = maxf(0.0, springt - delta)
		queue_redraw()
	func _draw() -> void:
		var hup := absf(sin(_t * 7.0)) * (9.0 * minf(1.0, springt) if springt > 0.0 else 6.0 * maxf(0.0, 1.0 - fmod(_t, 5.0))) if not Hoofd.rust else 0.0
		var b := SpelBeeld.broodje()
		var g := Vector2(b.get_size()) * 1.7
		var m := size * 0.5 + Vector2(0, 2.0)
		draw_texture_rect(TekenLicht.gloed(), Rect2(m - Vector2(46, 40), Vector2(92, 80)), false, Color(1.0, 0.86, 0.5, 0.55))
		draw_texture_rect(b, Rect2((m - g * 0.5 - Vector2(0, hup)).round(), g), false)
		for k in 3: for i in 5:                              # het dampt
			var e := fmod(_t * 0.45 + k * 0.33 + i * 0.03, 1.0)
			draw_rect(Rect2((m + Vector2(-14 + k * 14 + 3.0 * sin(e * 8.0 + k + i * 0.4), -20.0 - e * 14.0 - i * 2.0)).round(), Vector2(3, 3)), Color(1, 1, 1, 0.5 * (1.0 - e)))

## Staat de knop van het hele scherm er, rechtsboven op de pagina? Die is van de pagina zelf, niet van het spel.
const NAAST_VOL := 56.0
static func _vol_knop() -> bool: return OS.has_feature("web") and bool(JavaScriptBridge.eval("(() => { const v = document.getElementById('vol'); return !!v && !v.hidden && getComputedStyle(v).display !== 'none'; })()", true))

# ------------------------------------------------------------------ de deur

func _op_deur() -> void:
	if _keus == "": _keus = "verder"                         # wie niet op een groot mens wil wachten gaat gewoon naar binnen
	elif _keus == "plaatje": Oor.laat_maar()
	if _bezig: return
	_bezig = true
	Geluid.speel("tik")
	_stip.doe("blij", 0.8)
	await _kennismaken()
	if not is_inside_tree(): return
	_naar_binnen(Hoofd.achter_de_deur(_verhaal))

## De eerste keer stelt Stip zich voor. Mag de microfoon nog niet, dan vraagt ze om een groot mens. Sommige browsers vergeten een ja: dan vraagt ze het bij het
## volgende bezoek weer. Zei iemand nee, of ging het kind al een paar keer liever meteen verder, dan niet meer: het oortje in de hoek vraagt het later.
func _kennismaken() -> void:
	var nieuw := not Staat.heeft("kent_stip")
	if nieuw:
		await _zeg(["hoi_ik_ben_stip"])
		Staat.vlag("kent_stip")
	if Oor.nu == "geen" or Oor.kan() or Staat.heeft("zonder_mic") or int(Staat.gegevens["geteld"].get("mic_later", 0)) >= LATER: return      # er is niets te vragen
	if nieuw: await _zeg(["mag_ik_luisteren"])
	if not await _vraag_de_microfoon():
		if is_inside_tree() and Oor.nu == "geen": await _zeg(["geeft_niks"])
		return
	if not nieuw: return
	await _zeg(["zeg_eens_hoi"])
	_stip.luister(true)
	var u: Dictionary = await Oor.beurt(PackedStringArray(), ANTWOORD_S)
	if not is_inside_tree(): return
	_stip.luister(false)
	if u["soort"] in ["goed", "stem"]:
		_stip.doe("juich", 1.2)
		await _zeg(["ik_hoor_je"])

const NOG_EENS_S := 20.0
const LATER := 3                       ## zo vaak vraagt Stip het nog, als het kind steeds liever meteen naar binnen gaat
var _keus := "-"                       ## "" = het plaatje staat er en er is nog niets gekozen; "plaatje" = het toestel vraagt het nu; "verder" = zonder; "-" = er is geen vraag
## Het toestel stelt zijn vraag pas na een tik op het plaatje: zo heeft het kind alle tijd om iemand te halen. Een tik op de deur of op Stip, en het gaat zonder.
func _vraag_de_microfoon() -> bool:
	_mic.texture_normal = Platen.plaat("spul", "mic").tex
	_mic.show()
	if _bordje != null: for n: CanvasItem in [_bordje, _ander]: n.hide()      # het plaatje komt er half overheen; hierna gaat het kind naar binnen
	_keus = "" if not Hoofd.rust else "plaatje"
	_zeg(["haal_een_groot_mens", "die_leest_de_vraag", "tik_op_het_plaatje"])
	var stil := 0.0
	while _keus == "":
		await _beeld
		if not is_inside_tree(): return false
		stil = 0.0 if Geluid.praat() else stil + get_process_delta_time()
		_mic.scale = Vector2.ONE * (1.0 + 0.012 * sin(_t * 4.0) * minf(1.0, stil))      # het ademt: tik hier
		if stil > NOG_EENS_S:
			stil = 0.0
			_zeg(["tik_op_het_plaatje"])
	_beurt += 1                                              # Stip is stil: iemand leest nu de vraag voor
	Geluid.zwijg()
	_ballon.hide()
	var mag: bool = _keus == "plaatje" and await Oor.vraag_microfoon()
	if not mag and Oor.nu == "geen": Staat.vlag("zonder_mic")
	elif not mag: Staat.tel("mic_later")
	_keus = "-"
	if is_inside_tree(): _mic.hide()
	return mag

## Een tik op het konijn of op Stip: die hupst en giechelt. Terwijl Stip op een antwoord wacht gaat het verhaal dan ook gewoon door, zonder microfoon.
func _gui_input(e: InputEvent) -> void:
	if not is_tik(e): return
	for n: Stipje in [_stip, _jij]: if n.vlak().has_point(e.position):
		n.giechel()
		if not Geluid.praat() and Oor.nu != "luistert": Geluid.speel("giechel", -4.0)      # het oor zou dat voor een kind aanzien
		if n == _stip:
			if _keus == "": _keus = "verder"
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
			await _even(0.13)
			if not is_inside_tree(): return
	_open = true
	if not Hoofd.rust:
		var m := _vlak("deur").get_center().x
		_stip.hup_naar(m + 20.0)
		await _even(0.4)
		_jij.hup_naar(m - 24.0)
		await _even(0.75)
	if is_inside_tree(): Hoofd.nu.speel(nr)

## Stip zegt iets; de ballon staat boven haar.
func _zeg(ids: Array) -> void:
	_beurt += 1
	var b := _beurt
	for id: String in ids:
		_ballon.show()
		_ballon.pas(Zinnen.tekst(id), minf(size.x - 60.0, 230.0))
		_ballon.position = Vector2(clampf(_stip.position.x - _ballon.size.x * 0.75, 14.0, size.x - _ballon.size.x - 14.0), _stip.position.y - 74.0 - _ballon.size.y)
		_stip.houding = "praat"
		_stip._even = 0.0
		var klaar := [false]
		var af := func(uit: String) -> void: if uit == "nl/" + id: klaar[0] = true
		Geluid.stem_klaar.connect(af)
		Geluid.stem("nl/" + id)
		var t := 0.0
		while not klaar[0] and t < 9.0:
			await _beeld
			if not is_inside_tree() or b != _beurt: break
			t += get_process_delta_time()
		Geluid.stem_klaar.disconnect(af)
		if not is_inside_tree() or b != _beurt: return
		_stip.houding = "rust"
		if not Hoofd.rust: await _even(0.2)
		if not is_inside_tree() or b != _beurt: return
	if not _bezig: _ballon.hide()

func stand() -> Dictionary: return {"titel": {"open": _open, "bezig": _bezig, "verhaal": _verhaal}}
