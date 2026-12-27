# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## De profielen: wie speelt er? Het knopje rechtsboven op het beginscherm opent dit blad. Elk profiel heeft zijn eigen spel (kern/staat.gd), een dier en een naam.
## Een tik op een ander profiel: dat kind speelt nu, en het blad gaat dicht. "Nieuw profiel" maakt er een bij, en dan kies je hier zijn dier en zijn naam.
## Het dier en de naam doen niets in het spel: ze zijn er om je eigen spel te herkennen. Het spel dat er al was is profiel 1.

const ONDER := 74.0                    ## hier staat de knop terug
var _lijst := VBoxContainer.new()
var _anders := false                   ## er is gewisseld, of er kwam iets bij: dan hoort het beginscherm opnieuw

func begin(_g: Dictionary) -> void:
	var fond := ColorRect.new()
	fond.color = Stijl.ROOM
	add_child(fond)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var rol := ScrollContainer.new()
	rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(rol)
	rol.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rol.offset_bottom = -ONDER - Hoofd.randen[3]
	var marge := MarginContainer.new()
	marge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var m := maxf(18.0, (size.x - 460.0) * 0.5)
	for q: Array in [["left", m + Hoofd.randen[0]], ["right", m + Hoofd.randen[2]], ["top", 16.0 + Hoofd.randen[1]], ["bottom", 20.0]]: marge.add_theme_constant_override("margin_" + str(q[0]), int(q[1]))
	rol.add_child(marge)
	marge.add_child(_lijst)
	_lijst.add_theme_constant_override("separation", 10)
	var strook := Panel.new()
	strook.add_theme_stylebox_override("panel", PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2.ZERO, 0))
	add_child(strook)
	strook.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	strook.offset_top = -ONDER - Hoofd.randen[3]
	strook.offset_bottom = 12.0
	strook.offset_left = -12.0
	strook.offset_right = 12.0
	var terug_ := _maak_knop("terug", "Terug naar de deur", _dicht, true)
	terug_.icon = Platen.plaat("spul", "knop/terug").tex
	terug_.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	terug_.add_theme_constant_override("icon_max_width", 30)
	add_child(terug_)
	terug_.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	terug_.offset_left = m + Hoofd.randen[0]
	terug_.offset_right = -m - Hoofd.randen[2]
	terug_.offset_top = -ONDER + 8.0 - Hoofd.randen[3]
	terug_.offset_bottom = -8.0 - Hoofd.randen[3]
	Brug.bericht.connect(_op_bericht)
	_vul()

## Een naam kan letters hebben waar de knopletter geen teken voor heeft (Arabisch): dan springt de bordletter bij.
static func naamletter() -> Font:
	var f := FontVariation.new()
	f.base_font = Stijl.KNOP
	f.fallbacks = [Hoofd.ARABISCH]
	return f

func _vul() -> void:
	for k in _lijst.get_children():
		_lijst.remove_child(k)
		k.queue_free()
	var kop := Label.new()
	kop.text = "Wie speelt er?"
	kop.theme_type_variation = "Kop"
	_lijst.add_child(kop)
	for nr: int in Staat.spelers():
		var k := _maak_knop("profiel_%d" % nr, Staat.naam_van(nr), _kies.bind(nr), nr == Staat.speler)
		k.icon = Spelerplaatje.plaat(Staat.dier_van(nr))
		k.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		k.add_theme_constant_override("icon_max_width", 44)
		k.add_theme_font_override("font", naamletter())
		k.custom_minimum_size.y = 60.0
		k.clip_text = true
		_lijst.add_child(k)
	if Staat.spelers().size() < Staat.MEESTE and Staat.bewaart: _lijst.add_child(_maak_knop("profiel_nieuw", "Nieuw profiel", func() -> void:
		if Staat.speler_erbij() > 0:
			_anders = true
			_vul()))
	var k2 := Label.new()
	k2.text = "Dier en naam van %s" % Staat.naam_van(Staat.speler)
	k2.add_theme_font_override("font", naamletter())
	k2.add_theme_font_size_override("font_size", 20)
	k2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lijst.add_child(k2)
	var rij := HFlowContainer.new()
	rij.name = "dieren"
	rij.add_theme_constant_override("h_separation", 8)
	rij.add_theme_constant_override("v_separation", 8)
	for d: String in Staat.DIEREN:
		var p := Spelerplaatje.maak(d)
		p.custom_minimum_size = Vector2(64, 64)
		p.aan = d == Staat.dier_van(Staat.speler)
		p.pressed.connect(func() -> void:
			Geluid.speel("tik")
			zet_dier(d))
		rij.add_child(p)
	_lijst.add_child(rij)
	_lijst.add_child(_maak_knop("naam", "Verander de naam", func() -> void:
		if Brug.aan(): Brug.stuur("vraag_naam", {"nu": Staat.naam_van(Staat.speler)})))

## Een ander kind speelt nu: terug naar de deur, die van dat kind is. Wie al speelt blijft hier, bij zijn dier en zijn naam.
func _kies(nr: int) -> void:
	if nr == Staat.speler: return
	if Staat.wissel(nr):
		_anders = true
		_dicht()

func zet_dier(d: String) -> void:
	Staat.noem(Staat.speler, null, d)
	_anders = true
	_vul()

## De naam die iemand intikte (in de browser vraagt de pagina erom: web/brug.js).
func zet_naam(naam: String) -> void:
	Staat.noem(Staat.speler, naam)
	_anders = true
	_vul()

func _op_bericht(soort: String, g: Dictionary) -> void:
	if soort == "naam" and is_inside_tree(): zet_naam(str(g.get("tekst", "")))

func _dicht() -> void:
	klaar.emit({})
	if _anders: Hoofd.nu.ga("titel")

func _maak_knop(naam: String, tekst: String, doe: Callable, aan := false) -> Button:
	var b := Button.new()
	b.name = naam
	b.text = tekst
	b.theme_type_variation = "Gekozen" if aan else "Zacht"
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.custom_minimum_size.y = 48.0
	b.pressed.connect(func() -> void: Geluid.speel("tik"))
	b.pressed.connect(doe)
	return b

func terug() -> bool:
	_dicht()
	return true
