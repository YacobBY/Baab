# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## "Voor grote mensen": hoe de ondertitel eruitziet, de microfoon, geluid, opnieuw beginnen, en wat het spel onthield. Alles blijft op dit toestel.

const ONDER := 74.0                    ## hier staat de knop terug
var _lijst := VBoxContainer.new()
var _kon := false                      ## of de microfoon mocht toen de bladzijde gevuld werd
var _zeker := 0                        ## wanneer er gevraagd is of het echt zo moet, in ms; 0 = nog niet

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
	var strook := Panel.new()                            # altijd in beeld, hoe lang de bladzijde ook is
	strook.add_theme_stylebox_override("panel", PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2.ZERO, 0))
	add_child(strook)
	strook.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	strook.offset_top = -ONDER - Hoofd.randen[3]
	strook.offset_bottom = 12.0
	strook.offset_left = -12.0
	strook.offset_right = 12.0
	var terug_ := _maak_knop("terug", "Terug naar de deur", func() -> void: klaar.emit({}), true)
	terug_.icon = Platen.plaat("spul", "knop/terug").tex                                       # wie niet leest ziet het pijltje
	terug_.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	terug_.add_theme_constant_override("icon_max_width", 30)
	add_child(terug_)
	terug_.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	terug_.offset_left = m + Hoofd.randen[0]
	terug_.offset_right = -m - Hoofd.randen[2]
	terug_.offset_top = -ONDER + 8.0 - Hoofd.randen[3]
	terug_.offset_bottom = -8.0 - Hoofd.randen[3]
	Oor.toestand.connect(func(_n: String) -> void: if is_inside_tree() and Oor.kan() != _kon: _vul())
	_vul()

## Zit het tweede verhaal in deze uitgave? Anders gaat deze bladzijde alleen over het eerste. En zo ook het derde.
static func _twee() -> bool: return Hoofd.is_er(Hoofd.eerste_van(2))
static func _drie() -> bool: return Hoofd.is_er(Hoofd.eerste_van(3))

func _vul() -> void:
	for k in _lijst.get_children():
		_lijst.remove_child(k)
		k.queue_free()
	_kop("Voor grote mensen")
	_tekst("Je kind leert hier de Arabische letters: schrijven met de vinger, hardop zeggen, en korte woorden lezen. " + (
		"In het eerste verhaal zijn het er vier: Baa, Alif, Noen en Raa. In het tweede komen Taa, Waaw, Daal en Jaa erbij%s. Elk verhaal heeft vijf hoofdstukjes van ongeveer vijf minuten; na elk kun je stoppen." % (", en in het derde Kaaf, Laam, Miem en Sien" if _drie() else "") if _twee() else
		"In dit eerste verhaal zijn het er vier: Baa, Alif, Noen en Raa. Het heeft vijf hoofdstukjes van ongeveer vijf minuten; na elk kun je stoppen.") + " Speel de eerste keer even samen.")
	_kopje("Onder het Arabisch")
	_keus("ondertitel", "hokjes", [["hokjes", "Hokjes die meegroeien"], ["regel", "Gewone regel"]])
	_tekst("Hokjes hangen onder de letters en lees je met het Arabisch mee, van de groene pijl af. Kent je kind een letter, dan wordt zijn hokje kleiner.")
	_kopje("Microfoon")
	_kon = Oor.kan()
	if _kon: _tekst("Stip hoort je. Wat je zegt blijft op dit toestel. Vraagt de browser het elke keer opnieuw? Zet de microfoon dan vast op \"toestaan\", bij het slotje of aA naast het adres.")
	else:
		_tekst("Stip hoort nu niets. Dat geeft niet: dan schrijft je kind wat meer.")
		if Oor.waarom == "geen microfoon": _tekst("Er is op dit toestel geen microfoon gevonden.")
		elif Oor.waarom == "geweigerd": _tekst("De browser houdt de microfoon tegen. Tik op het slotje of op aA naast het adres, zet de microfoon daar aan, en probeer het nog eens.")
		_knop("mic", "Vraag de microfoon", func() -> void:
			await Oor.vraag_microfoon()
			if is_inside_tree(): _vul())
	_kopje("Geluid op de achtergrond")
	_keus("achtergrond", true, [[true, "Aan"], [false, "Uit"]])
	if _drie():
		_kopje("Jij in het Arabisch")
		_tekst("In het Arabisch is het woord 'jij' voor een jongen anders (anta) dan voor een meisje (anti). In het derde verhaal zet je kind zelf het streepje dat het verschil maakt, of niet. Hier kun je veranderen wat het spel zegt. Het blijft op dit toestel.")
		for k: Array in [["anta", "Anta, tegen een jongen"], ["anti", "Anti, tegen een meisje"]]: _knop("jij_" + str(k[0]), str(k[1]), func() -> void:
			Staat.kies_jij(k[0])
			_vul(), Staat.jij() == k[0])
		_tekst("Anta zeg je ook als je niet weet wie er staat. Dat zegt het spel dus zolang er niets gekozen is.")
	_kopje("Bewaren")
	_tekst("Het spel onthoudt op dit toestel waar je kind was. Zet het op het beginscherm van je telefoon of tablet, dan blijft dat ook zo als je een tijd niet speelt. Op een iPhone of iPad kan Safari het anders na een week wissen.")
	_kopje("Opnieuw beginnen")
	_knop("opnieuw", "Zeker weten? Tik nog eens" if _zeker > 0 else "Begin helemaal opnieuw", func() -> void:
		if _zeker == 0:
			_zeker = maxi(1, Time.get_ticks_msec())
			_vul()
			return
		if not Hoofd.rust and Time.get_ticks_msec() - _zeker < 1200: return      # twee gauwe tikken is niet zeker weten
		Staat.begin_opnieuw()
		klaar.emit({})
		Hoofd.nu.ga("titel"))
	_kopje("Goed om te weten")
	_tekst("Dit is klassiek Arabisch, zoals je het op school en in boeken leert. Thuis klinkt een woord soms anders; allebei is goed.")
	_tekst("Het streepje boven een letter heet fatha en is een korte a. Staat er een Alif achter, dan wordt hij lang: aa. Die aa klinkt in het Arabisch vaak lichter dan in het Nederlands, een beetje naar de è. Dat hoort zo.")
	if _twee():
		_tekst("Het krulletje boven een letter heet damma en is een korte oe. Staat er een Waaw achter, dan wordt hij lang. Een streepje onder een letter heet kasra en is een korte i; met Jaa erachter wordt dat een lange ie.")
	if _drie():
		_tekst("Een rondje boven een letter heet soekoen: daar hoor je alleen de letter zelf, zonder klinker erachter. Het vogeltje op Alif heet hamza: zo begint een woord met een a, een i of een oe.")
	_tekst("Dit is een probeerversie. Alle stemmen komen uit de computer, en er heeft nog geen moedertaalspreker naar het Arabisch geluisterd. Er kan dus een fout in zitten.")
	var g: Dictionary = Staat.gegevens["geteld"]
	if not g.is_empty():
		_kopje("Geteld op dit toestel")
		var regels: PackedStringArray = []
		for n in range(1, Staat.BEGIN.size() + 1): if int(g.get("keer_%d" % n, 0)) > 0: regels.append("%s: %d keer gespeeld, de laatste keer in %s." % [_hoofdstukje(n), int(g["keer_%d" % n]), _duur(int(g.get("duur_%d" % n, 0)))])
		for l: String in Staat.BEGIN[Staat.BEGIN.size()]["thuis"] + Staat.TEKENS:
			var q: Dictionary = Staat.gegevens["geschreven"].get(l, {})
			var hoofd_ := int(q.get("hoofd", 0))
			var keer := int(q.get("gleuf", 0)) + int(q.get("pijlen", 0)) + hoofd_
			if keer > 0: regels.append("%s: %d keer geschreven%s." % [TEKEN.get(l, l.capitalize()), keer, ", waarvan %d uit het hoofd" % hoofd_ if hoofd_ > 0 else ""])
		if not regels.is_empty(): _tekst("\n".join(regels))
		var anders := 0                                      # ook wie op de deur van Baba het puntje eerst boven zette
		for soort: String in ["zoekt", "later", "bekend", "puntje"]: anders += int(g.get("andere_" + soort, 0))
		_tekst("Een andere letter dan bedoeld: %d. Geroepen en meteen gehoord: %d, een stem: %d, stil: %d." % [anders, int(g.get("oor_goed", 0)), int(g.get("oor_stem", 0)), int(g.get("oor_stil", 0))])
		_tekst("Dit is geen cijfer. Het spel is met opzet vergevend: het rekent ook wel eens iets heel anders goed.")
	_kopje("Wie er meedeed")
	_tekst("Baab is vrije software (GPL-3.0) en leent veel van Leesspel. Gemaakt met Godot (MIT). Letters: Scheherazade New en Andika (SIL) en Nunito, alle drie OFL.")
	_tekst("De stemmen van Stip, Baba, Rana%s: VoxCPM2 (OpenBMB, Apache-2.0). De Arabische stem: ElevenLabs (elevenlabs.io), en een deel SILMA TTS (Apache-2.0)%s. Allemaal uit de computer. Wat ElevenLabs maakte is alleen voor niet-commercieel gebruik, en valt niet onder de GPL. Het luisteren: tinyasr (GPL-3.0) en Silero VAD (MIT)." % [", Nabil, Noera, Yara, de tuinman, de leeuw en de haan" if _drie() else ", Nabil, Noera, Yara en de tuinman" if _twee() else " en Nabil", "; de woorden, klanken en stukjes die in verhaal 3 nieuw zijn, en alle groeten behalve die van Baba, zijn van SILMA" if _drie() else ""])
	_tekst("Luisterprogramma's hebben de uitspraak van het Arabisch nagekeken, naast opnames van Rima Bitar, Omnia Ali en AlNatiq (CC0) en Nhaily Mustapha (Shtooka Project). Die opnames zelf zitten niet in het spel.")
	_tekst("De broncode, alle licenties, en een plek om een fout te melden: github.com/YacobBY/Baab")

const TEKEN := {"streepje": "Het streepje", "krul": "Het krulletje", "istreepje": "Het streepje eronder", "rondje": "Het rondje", "vogeltje": "Het vogeltje"}
static func _hoofdstukje(nr: int) -> String: return "Hoofdstukje %d" % nr if nr <= Staat.PER_VERHAAL else "Verhaal %d, hoofdstukje %d" % [Staat.verhaal(nr), (nr - 1) % Staat.PER_VERHAAL + 1]
func _duur(s: int) -> String: return "%d %s en %d tellen" % [s / 60, "minuut" if s / 60 == 1 else "minuten", s % 60] if s > 0 else "nog geen keer helemaal"

func _label(tekst: String, soort: String) -> void:
	var l := Label.new()
	l.text = tekst
	l.theme_type_variation = soort
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_constant_override("line_spacing", -7)            # Andika is ruim
	_lijst.add_child(l)
func _kop(t: String) -> void: _label(t, "Kop")
func _tekst(t: String, soort := "Klein") -> void: _label(t, soort)
func _kopje(t: String) -> void:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", Stijl.LEES_VET)
	l.add_theme_font_size_override("font_size", 20)
	_lijst.add_child(l)

func _knop(naam: String, tekst: String, doe: Callable, aan := false) -> void: _lijst.add_child(_maak_knop(naam, tekst, doe, aan))
func _maak_knop(naam: String, tekst: String, doe: Callable, aan := false) -> Button:
	var b := Button.new()
	b.name = naam
	b.text = tekst
	b.theme_type_variation = "Gekozen" if aan else "Zacht"
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_PASS           # de knoppen zijn zo breed als de bladzijde: wie erop begint te vegen rolt hem ook
	b.custom_minimum_size.y = 48.0
	b.pressed.connect(func() -> void: Geluid.speel("tik"))
	b.pressed.connect(doe)
	return b

func _keus(naam: String, anders: Variant, keuzes: Array) -> void:
	var nu: Variant = Staat.instelling(naam, anders)
	for k: Array in keuzes:
		_knop("%s_%s" % [naam, k[0]], str(k[1]), func() -> void:
			Staat.stel_in(naam, k[0])
			_vul(), k[0] == nu)

func terug() -> bool:
	klaar.emit({})
	return true
