# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## "Voor grote mensen": hoe de ondertitel eruitziet, de microfoon, geluid, opnieuw beginnen, en wat het spel onthield. Alles blijft op dit toestel.

const ONDER := 74.0                    ## hier staat de knop terug
var _lijst := VBoxContainer.new()
var _kon := false                      ## of de microfoon mocht toen de bladzijde gevuld werd
var _zeker := 0                        ## wanneer er gevraagd is of het echt zo moet, in ms; 0 = nog niet
var _zeker_weg := 0                    ## hetzelfde, voor "Haal deze speler weg"
var _over_bestand := ""                ## wat er net met een bestand gebeurde, om te laten lezen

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
	Brug.bericht.connect(_op_bericht)
	_vul()

## Zit het tweede verhaal in deze uitgave? Anders gaat deze bladzijde alleen over het eerste. En zo ook de verhalen erna.
static func _twee() -> bool: return Hoofd.is_er(Hoofd.eerste_van(2))
static func _drie() -> bool: return Hoofd.is_er(Hoofd.eerste_van(3))
static func _vier() -> bool: return Hoofd.is_er(Hoofd.eerste_van(4))
static func _vijf() -> bool: return Hoofd.is_er(Hoofd.eerste_van(5))
static func _zes() -> bool: return Hoofd.is_er(Hoofd.eerste_van(6))
static func _zeven() -> bool: return Hoofd.is_er(Hoofd.eerste_van(7))

func _vul() -> void:
	for k in _lijst.get_children():
		_lijst.remove_child(k)
		k.queue_free()
	_kop("Voor grote mensen")
	_tekst("Je kind leert hier de Arabische letters: schrijven met de vinger, hardop zeggen, en korte woorden lezen. Een hoofdstukje duurt ongeveer vijf minuten; na elk kun je stoppen. Speel de eerste keer even samen.")
	if not Spelletje.ken().is_empty(): _letters()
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
	_kopje("Spelletjes")
	_tekst("Achter het broodje op het beginscherm zitten spelletjes met een tijd. Je kind speelt tegen zijn eigen beste keer. Kies je zonder haast, dan is er geen tijd, en wacht ook de oven van de bakker in verhaal 5. Bij Mijn letters schrijft het letters wakker die lang niet langskwamen; daar is nooit een tijd.")
	_keus("haast", true, [[true, "Met haast"], [false, "Zonder haast"]])
	_tekst("Een spelletje gaat open als je kind er genoeg letters voor kent. Of zet ze hier allemaal open.")
	_keus("spelletjes_open", false, [[false, "Een voor een open"], [true, "Allemaal open"]])
	if not Staat.gegevens.get("eigen_naam", {}).get("lijnen", []).is_empty():
		_kopje("De eigen naam van je kind")
		_tekst("Aan het eind van verhaal 7 schreef je kind zijn eigen naam op een bord. Het spel leest die niet, en hij blijft op dit toestel. Hier kun je hem weghalen. Een tik op het lege bord, in de werkplaats, en je kind kan hem opnieuw schrijven.")
		_knop("naam_weg", "Haal de naam van het bord", func() -> void:
			Staat.gegevens.erase("eigen_naam")
			Staat.bewaar()
			_vul())
	_kopje("Bewaren")
	_tekst(bewaartekst("thuis" if kan_thuis.call() or _over_thuis != "" else _browser()))      # met de knop hoeft de uitleg er niet bij
	if _over_thuis != "": _tekst(_over_thuis)
	elif kan_thuis.call(): _knop("thuis", "Zet het op je beginscherm", func() -> void: JavaScriptBridge.eval("BaabThuis.vraag()"))
	_kopje("Profielen")
	_tekst("Elk kind zijn eigen spel: tik op het beginscherm rechtsboven op het dier. Nu speelt %s." % Staat.naam_van(Staat.speler))
	_knop("bewaar_bestand", "Bewaar dit spel als bestand", func() -> void:
		var naam := _bestandsnaam()
		if Brug.aan(): Brug.stuur("bewaar_bestand", {"naam": naam, "tekst": Staat.als_bestand()})
		else:
			var f := FileAccess.open(Staat.map + naam, FileAccess.WRITE)
			if f != null: f.store_string(Staat.als_bestand())
		_over_bestand = "Bewaard als %s, bij je downloads." % naam
		_vul())
	_knop("open_bestand", "Open een bestand", func() -> void:
		if Staat.spelers().size() >= Staat.MEESTE:
			_over_bestand = "Er zijn al %d profielen. Haal er eerst een weg." % Staat.MEESTE
			_vul()
		elif Brug.aan(): Brug.stuur("open_bestand"))
	if _over_bestand != "": _tekst(_over_bestand)
	else: _tekst("Een bestand dat je opent komt erbij als profiel.")
	if Staat.speler > 1: _knop("speler_weg", "Zeker weten? Tik nog eens" if _zeker_weg > 0 else "Haal dit profiel weg", func() -> void:
		if _zeker_weg == 0:
			_zeker_weg = maxi(1, Time.get_ticks_msec())
			_vul()
			return
		if not Hoofd.rust and Time.get_ticks_msec() - _zeker_weg < 1200: return
		if Staat.speler_weg(Staat.speler): _ander_kind())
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
	_tekst("In het eerste verhaal zijn het er vier: Baa, Alif, Noen en Raa. In het tweede komen Taa, Waaw, Daal en Jaa erbij%s." % (", in het derde Kaaf, Laam, Miem en Sien, in het vierde Sjien, Thaa, Zaaj en Haa, in het vijfde Chaa, Djiem, Dhaal en Faa, in het zesde de diepe Haa, Qaaf, Ajn en Ghajn, en in het zevende Saad, de dikke Taa, Zaa en Daad. Dan zijn het ze alle achtentwintig" if _zeven() else ", in het derde Kaaf, Laam, Miem en Sien, in het vierde Sjien, Thaa, Zaaj en Haa, in het vijfde Chaa, Djiem, Dhaal en Faa, en in het zesde de diepe Haa, Qaaf, Ajn en Ghajn" if _zes() else ", in het derde Kaaf, Laam, Miem en Sien, in het vierde Sjien, Thaa, Zaaj en Haa, en in het vijfde Chaa, Djiem, Dhaal en Faa" if _vijf() else ", in het derde Kaaf, Laam, Miem en Sien, en in het vierde Sjien, Thaa, Zaaj en Haa" if _vier() else ", en in het derde Kaaf, Laam, Miem en Sien" if _drie() else "") if _twee() else "In dit eerste verhaal zijn het er vier: Baa, Alif, Noen en Raa.")
	_tekst("Dit is klassiek Arabisch, zoals je het op school en in boeken leert. Thuis klinkt een woord soms anders; allebei is goed.")
	_tekst("Het streepje boven een letter heet fatha en is een korte a. Staat er een Alif achter, dan wordt hij lang: aa. Die aa klinkt in het Arabisch vaak lichter dan in het Nederlands, een beetje naar de è. Dat hoort zo.")
	if _twee():
		_tekst("Het krulletje boven een letter heet damma en is een korte oe. Staat er een Waaw achter, dan wordt hij lang. Een streepje onder een letter heet kasra en is een korte i; met Jaa erachter wordt dat een lange ie.")
	if _drie():
		_tekst("Een rondje boven een letter heet soekoen: daar hoor je alleen de letter zelf, zonder klinker erachter. Het vogeltje op Alif heet hamza: zo begint een woord met een a, een i of een oe.")
	if _vier():
		_tekst("Een klein bakje met twee kuiltjes boven een letter heet sjadda: die letter zeg je twee keer, of eigenlijk houd je hem langer vast. Het spel noemt het het dubbel-teken. Thaa zeg je met het puntje van je tong tussen je tanden, zoals in het Engelse thing. Zegt je kind nog taa, saa of faa, dan telt dat ook.")
	if _vijf():
		_tekst("Een rondje met twee lichtjes aan het eind van een woord heet taa marboeta. Als het woord los staat hoor je hem niet: het spel zegt dat hij slaapt. Komt er in een zin nog iets achteraan, dan wordt hij wakker, en hoor je een t. Het heel kleine Alifje boven een letter heet alif chandjarijja: het maakt de a net zo lang als een gewone Alif.")
		_tekst("Chaa klinkt als de ch in ach, Djiem als dj in het Engelse jam, en Dhaal als th in het Engelse this: met je tong tussen je tanden, en een zoem erbij. Zegt je kind nog gaa of haa, zjiem of jiem, daal of zaal, dan telt dat ook. In oude boeken uit Marokko staat het puntje van Faa eronder.")
	if _zes():
		_tekst("Twee streepjes boven elkaar heten tanwien: je zegt an. Er staat dan vaak nog een Alif achter, en die hoor je niet. Het vogeltje dat los op de regel staat is dezelfde hamza als op Alif: een hikje, de klank stopt even. In het hokje staat daar een dun haakje.")
		_tekst("De letters van dit verhaal klinken achter in de mond en in de keel, en in het Nederlands bestaan ze niet. De diepe Haa is een h met een smalle keel, alsof je op een ruit ademt. In boeken schrijven ze dat met een puntje onder de h; in dit spel is zijn hokje dik. Qaaf is een k, maar dan zo ver mogelijk naar achteren. Bij Ajn knijp je je keel even dicht; zijn haakje is dik. En Ghajn klinkt als gorgelen, een beetje als de Franse r. Zegt je kind nog een gewone h, k of g, of helemaal niets op de plek van Ajn, dan telt dat ook.")
	if _zeven():
		_tekst("De vier letters van dit verhaal heten in de Arabische les dik (moefachcham); hun broers Sien, Taa, Dhaal en Daal heten dun (moeraqqaq). Je tong staat op dezelfde plek, maar je mond is van binnen hol en groot, en de a ernaast klinkt donkerder. In het spel staat een dik hokje. Je kind hoeft dik nog niet te kunnen zeggen: het moet het gehoord hebben, en weten dat het een andere letter is. Zegt het gewoon sien, taa, dhaal of daal, dan telt dat ook.")
		_tekst("Zaa zeg je met je tong tussen je tanden, als een dikke Dhaal: zo is het klassiek, en zo staat het ook in de hokjes (dh). Veel mensen zeggen nu een dikke z. Jaa zonder lichtjes achteraan heet alif maqsoera: hij ziet eruit als Jaa, en klinkt als een lange a.")
	_tekst("Dit is een probeerversie. Alle stemmen komen uit de computer, en er heeft nog geen moedertaalspreker naar het Arabisch geluisterd. Er kan dus een fout in zitten.")
	var g: Dictionary = Staat.gegevens["geteld"]
	if not g.is_empty():
		_kopje("Geteld op dit toestel")
		var regels: PackedStringArray = []
		for n in range(1, Staat.BEGIN.size() + 1): if int(g.get("keer_%d" % n, 0)) > 0: regels.append("%s: %d keer gespeeld, de laatste keer in %s." % [_hoofdstukje(n), int(g["keer_%d" % n]), _duur(int(g.get("duur_%d" % n, 0)))])
		for l: String in Staat.BEGIN[Staat.BEGIN.size()]["thuis"] + Staat.TEKENS:
			if not Staat.gegevens["geschreven"].get(l, {}).values().all(func(n: float) -> bool: return n == 0): regels.append(over_letter(l))
		if not regels.is_empty(): _tekst("\n".join(regels))
		var anders := 0                                      # ook wie op de deur van Baba het puntje eerst boven zette
		for soort: String in ["zoekt", "later", "bekend", "puntje"]: anders += int(g.get("andere_" + soort, 0))
		_tekst("Een andere letter dan bedoeld: %d. Geroepen en meteen gehoord: %d, een stem: %d, stil: %d." % [anders, int(g.get("oor_goed", 0)), int(g.get("oor_stem", 0)), int(g.get("oor_stil", 0))])
		_tekst("Dit is geen cijfer. Het spel is met opzet vergevend: het rekent ook wel eens iets heel anders goed.")
	_kopje("Wie er meedeed")
	_tekst("Baab is vrije software (GPL-3.0) en leent veel van Leesspel. Gemaakt met Godot (MIT). Letters: Scheherazade New en Andika (SIL) en Nunito, alle drie OFL.")
	_tekst("De stemmen van Stip, Baba, Rana%s: VoxCPM2 (OpenBMB, Apache-2.0). De Arabische stem: ElevenLabs (elevenlabs.io), en een deel SILMA TTS (Apache-2.0)%s%s. Allemaal uit de computer. Wat ElevenLabs maakte is alleen voor niet-commercieel gebruik. Dat, en wat Fish Audio maakte, valt niet onder de GPL, en er mag geen AI mee getraind worden. Het luisteren: tinyasr (GPL-3.0) en Silero VAD (MIT)." % [", Nabil, Noera, Yara, de tuinman, de leeuw, de haan, de beer, de wasbeer, de bakker, de goudsmid, de ooievaar en de wachter" if _zeven() else ", Nabil, Noera, Yara, de tuinman, de leeuw, de haan, de beer, de wasbeer, de bakker, de goudsmid en de ooievaar" if _zes() else ", Nabil, Noera, Yara, de tuinman, de leeuw, de haan, de beer, de wasbeer, de bakker en de goudsmid" if _vijf() else ", Nabil, Noera, Yara, de tuinman, de leeuw, de haan, de beer en de wasbeer" if _vier() else ", Nabil, Noera, Yara, de tuinman, de leeuw en de haan" if _drie() else ", Nabil, Noera, Yara en de tuinman" if _twee() else " en Nabil", "; de groeten zijn van SILMA, behalve die van Baba" if _drie() else "", "; vanaf verhaal 4 is het Fish Audio Drama 3 (Built with Fish Audio)" if _vier() else ""])
	_tekst("Luisterprogramma's hebben de uitspraak van het Arabisch nagekeken, naast opnames van Rima Bitar, Omnia Ali en AlNatiq (CC0) en Nhaily Mustapha (Shtooka Project). Die opnames zelf zitten niet in het spel.")
	_tekst("De broncode, alle licenties, en een plek om een fout te melden: github.com/YacobBY/Baab")

## Alle letters, en hoe het ermee gaat. De regel eronder zegt eerst wat de kleuren zijn, en na een tik iets over die letter.
var _over_letter: Label
func _letters() -> void:
	_kopje("Zo ver is je kind")
	var rij: Control = preload("res://schermen/ouder/letters.gd").new()
	rij.name = "letters"
	_lijst.add_child(rij)
	var kent := Spelletje.ken()
	var soorten: Array = rij.ALFABET.map(func(l: String) -> String: return rij.hoe(l, kent))
	var uitleg := "%d van de 28 letters. Tik erop, en je hoort hoe hij heet." % kent.size()
	if "goed" in soorten: uitleg += " Goud gaat goed."
	if "lastig" in soorten: uitleg += " Oranje komt in de spelletjes vaker terug."
	_tekst(uitleg)
	_over_letter = _lijst.get_child(-1)
	rij.gekozen.connect(func(l: String) -> void: _over_letter.text = over_letter(l))
	if Brug.aan(): _knop("oefenblad", "Print oefenbladen met deze letters", func() -> void: Brug.stuur("oefenblad", oefenblad(kent)))
	if Brug.aan() and range(1, Staat.PER_VERHAAL + 1).all(func(n: int) -> bool: return n in Staat.gegevens["klaar"]):      # heel verhaal 1 is uit
		_knop("diploma", "Print een diploma", func() -> void: Brug.stuur("oefenblad", oefenblad(kent).merged(diploma())))

## Wat er op de oefenbladen komt: elke letter die het kind kent, met zijn streken en zijn puntjes zoals het tekenvlak ze heeft (web/oefenblad.js).
static func oefenblad(kent: Array) -> Dictionary:
	var uit: Array = []
	for l: String in kent:
		var streken: Array = []
		for lijn: PackedVector2Array in Schrijver.romp(l + "_los"):
			var s: Array = []
			for p: Vector2 in lijn: s.append_array([snappedf(p.x, 0.1), snappedf(p.y, 0.1)])
			streken.append(s)
		uit.append({"naam": TEKEN.get(l, l.capitalize()), "streken": streken, "puntjes": Array(Schrijver.puntjes(l + "_los")).map(func(p: Vector2) -> Array: return [snappedf(p.x, 0.1), snappedf(p.y, 0.1)])})
	return {"letters": uit, "adres": "yacobby.github.io/Baab"}

## Wat er op het diploma bij komt: de naam van dit profiel, als een groot mens die invulde (anders staat er een lijn), en Stip. Het blijft op dit toestel.
static func diploma() -> Dictionary:
	var stip := ""
	if Platen.heeft("portretten", "stip/blij/0"):
		var t := Platen.plaat("portretten", "stip/blij/0").tex
		var beeld := t.atlas.get_image()
		if beeld.is_compressed(): beeld.decompress()
		stip = "data:image/png;base64," + Marshalls.raw_to_base64(beeld.get_region(Rect2i(t.region)).save_png_to_buffer())
	return {"diploma": true, "naam": Staat.eigen_naam_van(Staat.speler), "stip": stip}

static func over_letter(l: String) -> String:
	var q: Dictionary = Staat.gegevens["geschreven"].get(l, {})
	var hoofd_ := int(q.get("hoofd", 0))
	var keer := int(q.get("gleuf", 0)) + int(q.get("pijlen", 0)) + hoofd_
	var uit: String = TEKEN.get(l, l.capitalize())
	if keer == 0: return uit + "."
	return "%s: %d keer geschreven%s." % [uit, keer, ", waarvan %d uit het hoofd" % hoofd_ if hoofd_ > 0 else ""]

const TEKEN := {"streepje": "Het streepje", "krul": "Het krulletje", "istreepje": "Het streepje eronder", "rondje": "Het rondje", "vogeltje": "Het vogeltje", "dubbel": "Het dubbel-teken", "marboeta": "De opgerolde Taa", "anstreepjes": "De twee streepjes", "oenkrullen": "De twee krullen", "hamza": "Het vogeltje alleen", "haa_dik": "De diepe Haa", "taa_dik": "De dikke Taa", "dhaa_dik": "Zaa", "jaa_kaal": "Jaa zonder lichtjes"}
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

## Kan de browser het spel nu op het beginscherm zetten (web/toestel.js)? Alleen Chrome en zijn familie. Een proef zet hier zijn eigen antwoord neer.
var kan_thuis := func() -> bool: return OS.has_feature("web") and bool(JavaScriptBridge.eval("!!window.BaabThuis?.kan()"))
var _over_thuis := ""                  ## wat er na die vraag gebeurde

## In welke browser draait het spel? "thuis" = het staat al op het beginscherm; "ios" "firefox" "chromium"; "" = iets anders, of geen browser.
## Alleen Chromium (Chrome, Edge, Samsung) vraagt zelf of het spel op het beginscherm mag. In Firefox en Safari moet een groot mens dat zelf doen: daarom zegt de tekst hoe.
static func _browser() -> String:
	if not OS.has_feature("web"): return ""
	return str(JavaScriptBridge.eval("(() => { const u = navigator.userAgent; if (matchMedia('(display-mode: standalone)').matches || matchMedia('(display-mode: fullscreen)').matches || navigator.standalone) return 'thuis'; if (/iPhone|iPad|iPod/.test(u) || (/Macintosh/.test(u) && navigator.maxTouchPoints > 1)) return 'ios'; if (/Firefox\\//.test(u)) return /Android/.test(u) ? 'firefox' : ''; if ('onbeforeinstallprompt' in window) return 'chromium'; return ''; })()", true))

static func bewaartekst(browser: String) -> String:
	var hoe: String = {
		"thuis": "",
		"ios": " Zet het op je beginscherm: tik op het deel-knopje en kies \"Zet op beginscherm\". Anders kan het na een week gewist zijn.",
		"firefox": " Zet het op je beginscherm: open het menu met de drie puntjes en kies \"Installeren\" of \"Toevoegen aan startscherm\".",
		"chromium": " Zet het op je beginscherm: je browser vraagt het vanzelf, of kies \"App installeren\" in het menu.",
	}.get(browser, " Zet het op je beginscherm: anders kan een iPhone of iPad het na een week wissen.")
	return "Het spel onthoudt op dit toestel waar je kind was." + hoe

## Hoe het bestand van dit profiel heet: baab-sara.json, of baab-profiel-2.json als de naam geen gewone letters heeft.
func _bestandsnaam() -> String:
	var n := ""
	for t: String in Staat.naam_van(Staat.speler).to_lower():
		if (t >= "a" and t <= "z") or (t >= "0" and t <= "9"): n += t
		elif t == " " and n != "" and not n.ends_with("-"): n += "-"
	n = n.trim_suffix("-")
	return "baab-%s.json" % (n if n != "" else "profiel-%d" % Staat.speler)

## Een ander kind is aan de beurt: terug naar de deur, die nu van dat kind is.
func _ander_kind() -> void:
	klaar.emit({})
	Hoofd.nu.ga("titel")

## De pagina las het bestand dat een groot mens koos (web/brug.js).
func _op_bericht(soort: String, g: Dictionary) -> void:
	if not is_inside_tree(): return
	match soort:
		"bestand": open_bestand(str(g.get("tekst", "")))
		"beginscherm":
			_over_thuis = "Het staat op je beginscherm." if g.get("ja", false) else "Het staat er nog niet. Je kunt het later in het menu van de browser alsnog kiezen."
			_vul()

## De tekst van een bestand wordt een kind erbij. Is het geen spel van Baab, of is er geen plaats, dan verandert er niets.
func open_bestand(tekst: String) -> void:
	var spel := Staat.uit_bestand(tekst)
	if spel.is_empty(): _over_bestand = "Dat is geen spel van Baab."
	elif Staat.speler_erbij(spel, Staat.wie_uit_bestand(tekst)["naam"], Staat.wie_uit_bestand(tekst)["dier"]) > 0:
		_ander_kind()
		return
	else: _over_bestand = "Er is geen plaats meer."
	_vul()

func terug() -> bool:
	klaar.emit({})
	return true
