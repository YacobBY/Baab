# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## "Voor grote mensen": wat het spel onthield staat er per hoofdstukje en per letter, en alles past in de breedte.

func _teksten(k: Node) -> PackedStringArray:
	var uit: PackedStringArray = []
	for c in k.get_children():
		if c is Label: uit.append(c.text)
		uit.append_array(_teksten(c))
	return uit

func test_wat_er_geteld_is() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(540, 720)]:
		var h := await hoofd(maat)
		Staat.gegevens["geteld"] = {"keer_1": 2.0, "duur_1": 185.0, "keer_3": 1.0, "duur_3": 330.0, "oor_goed": 4.0, "andere_bekend": 1.0, "andere_puntje": 2.0}
		Staat.gegevens["geschreven"] = {"baa": {"gleuf": 1.0, "pijlen": 2.0, "hoofd": 1.0}, "alif": {"gleuf": 1.0, "pijlen": 0.0, "hoofd": 0.0}}
		var s: Scherm = await h.ga("ouder")
		await beelden(3)
		var t := "\n".join(_teksten(s))
		for q: String in ["Hoofdstukje 1: 2 keer gespeeld, de laatste keer in 3 minuten en 5 tellen.", "Hoofdstukje 3: 1 keer gespeeld", "Baa: 4 keer geschreven, waarvan 1 uit het hoofd.", "Alif: 1 keer geschreven.", "Een andere letter dan bedoeld: 3.", "meteen gehoord: 4"]: waar(q in t, q)
		waar(not "Hoofdstukje 2:" in t and not "Noen:" in t, "wat er nog niet gebeurde staat er niet")
		for k in s._lijst.get_children(): waar((k as Control).size.x <= maat.x, "past in de breedte: %s" % k)
		ruim_op()

## De letters op een rij: goud, oranje, gewoon of grijs, en een tik zegt hoe hij heet.
func test_zo_ver_is_je_kind() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(540, 720)]:
		var h := await hoofd(maat)
		var s: Scherm = await h.ga("ouder")
		await beelden(3)
		waar(s._lijst.get_node_or_null("letters") == null, "wie nog geen letter kent heeft geen rij")
		Staat.gegevens["klaar"] = range(1, 11)
		Staat.gegevens["thuis"] = Staat.BEGIN[11]["thuis"].duplicate()
		Staat.gegevens["geschreven"] = {"baa": {"gleuf": 1.0, "pijlen": 2.0, "hoofd": 1.0}}
		for i in 8:
			Spelletje.oefende("baa", true)
			Spelletje.oefende("noen", false)
		s = await h.ga("ouder")
		await beelden(4)
		var rij: Control = s._lijst.get_node("letters")
		var kent := Spelletje.ken()
		gelijk(["baa", "noen", "alif", "sien"].map(func(l: String) -> String: return rij.hoe(l, kent)), ["goed", "lastig", "geleerd", "later"], "elke letter zijn kleur")
		gelijk(rij.ALFABET.size(), 28, "alle letters")
		var t := "\n".join(_teksten(s))
		waar("8 van de 28 letters" in t and "Goud gaat goed." in t and "Oranje komt" in t, "en wat de kleuren zijn")
		for i in 28:
			waar(Rect2(Vector2.ZERO, rij.size).grow(1.0).encloses(rij.vak(i)), "%s: vakje %d past" % [maat, i])
			for j in i: waar(not rij.vak(i).intersects(rij.vak(j)), "vakje %d en %d staan los" % [i, j])
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = rij.vak(rij.ALFABET.find("baa")).get_center()
		rij._gui_input(e)
		waar("Baa: 4 keer geschreven, waarvan 1 uit het hoofd." == s._over_letter.text, "een tik zegt iets over die letter: %s" % s._over_letter.text)
		ruim_op()

## Wat er naar de oefenbladen gaat: elke letter die het kind kent, met zijn streken en al zijn puntjes, en niets over het kind zelf.
func test_wat_er_op_het_oefenblad_komt() -> void:
	var h := await hoofd()
	Staat.gegevens["klaar"] = range(1, 36)
	Staat.gegevens["thuis"] = Staat.BEGIN[35]["thuis"].duplicate()
	var g: Dictionary = load("res://schermen/ouder/ouder.gd").oefenblad(Spelletje.ken())
	gelijk([g["letters"].size(), g.keys()], [28, ["letters", "adres"]], "alle letters, en verder alleen het adres van het spel")
	for i in 28:
		var l: String = Spelletje.ken()[i]
		var q: Dictionary = g["letters"][i]
		gelijk([q["streken"].size(), q["puntjes"].size()], [Schrijver.romp(l + "_los").size(), int(Woorden.letter(l)["puntjes"])], "%s: zijn streken en zijn puntjes" % l)
		waar(q["streken"].all(func(s: Array) -> bool: return s.size() >= 4 and s.size() % 2 == 0), "%s: elke streek is een lijn" % l)
	var d: Dictionary = load("res://schermen/ouder/ouder.gd").diploma()
	gelijk([d["diploma"], d["naam"]], [true, ""], "zonder naam staat er een lijn om zelf iets op te schrijven, en geen Profiel 1")
	waar(d["stip"].begins_with("data:image/png;base64,") and d["stip"].length() > 500, "en Stip staat erop")
	waar(h.scherm != null, "")
	ruim_op()

## Kan de browser het spel op het beginscherm zetten, dan staat er een knop; en daarna wat er gebeurde. Kan het niet, dan staat er niets.
func test_op_het_beginscherm() -> void:
	var h := await hoofd()
	var s: Scherm = await h.ga("ouder")
	await beelden(3)
	waar(s._lijst.get_node_or_null("thuis") == null, "hier kan het niet: geen knop")
	s.kan_thuis = func() -> bool: return true
	s._vul()
	waar(s._lijst.get_node_or_null("thuis") is Button, "kan het wel, dan is er een knop")
	for q: Array in [[true, "Het staat op je beginscherm."], [false, "Het staat er nog niet."]]:
		s._op_bericht("beginscherm", {"ja": q[0]})
		waar(q[1] in "\n".join(_teksten(s)) and s._lijst.get_node_or_null("thuis") == null, q[1])
	ruim_op()

## Zit het tweede verhaal erin, dan staat er ook wat dat leert, met de namen van de twee nieuwe klinkertekens. Zit het er niet in, dan noemt de bladzijde het niet.
func test_het_tweede_verhaal() -> void:
	for er: bool in [true, false]:
		Hoofd.boek = {6: "res://tests/nep/hoofdstuk6.gd" if er else "res://tests/nep/nog_niet.gd", 11: "res://tests/nep/nog_niet.gd", 16: "res://tests/nep/nog_niet.gd", 21: "res://tests/nep/nog_niet.gd", 26: "res://tests/nep/nog_niet.gd", 31: "res://tests/nep/nog_niet.gd"}      # de latere zijn er nog niet
		var h := await hoofd()
		if er:
			Staat.gegevens["geteld"] = {"keer_5": 1.0, "duur_5": 60.0, "keer_6": 2.0, "duur_6": 185.0}
			Staat.gegevens["geschreven"] = {"waaw": {"gleuf": 1.0}, "krul": {"gleuf": 1.0, "hoofd": 1.0}, "istreepje": {"pijlen": 1.0}}
		var s: Scherm = await h.ga("ouder")
		await beelden(3)
		var t := "\n".join(_teksten(s))
		for q: String in ["Taa, Waaw, Daal en Jaa", "damma", "kasra", "Rana, Nabil, Noera, Yara en de tuinman: VoxCPM2", "Hoofdstukje 5: 1 keer", "Verhaal 2, hoofdstukje 1: 2 keer gespeeld, de laatste keer in 3 minuten", "Waaw: 1 keer geschreven.", "Het krulletje: 2 keer geschreven, waarvan 1 uit het hoofd.", "Het streepje eronder: 1 keer geschreven."]:
			gelijk(q in t, er, "tweede verhaal %s: %s" % ["erin" if er else "nog niet", q])
		waar("fatha" in t and ("Baba, Rana en Nabil:" in t) != er, "en wat er over het eerste staat blijft")
		for k in s._lijst.get_children(): waar((k as Control).size.x <= 360, "past in de breedte: %s" % k)
		ruim_op()
	Hoofd.boek = {}

## En zo ook het derde: vier letters, twee tekens die een naam krijgen, en twee stemmen erbij.
func test_het_derde_verhaal() -> void:
	for er: bool in [true, false]:
		Hoofd.boek = {11: "res://tests/nep/hoofdstuk2.gd" if er else "res://tests/nep/nog_niet.gd", 16: "res://tests/nep/nog_niet.gd", 21: "res://tests/nep/nog_niet.gd", 26: "res://tests/nep/nog_niet.gd", 31: "res://tests/nep/nog_niet.gd"}      # de latere zijn er nog niet
		var h := await hoofd()
		if er: Staat.gegevens["geteld"] = {"keer_11": 1.0, "duur_11": 60.0}
		if er: Staat.gegevens["geschreven"] = {"kaaf": {"gleuf": 1.0}, "rondje": {"gleuf": 1.0}, "vogeltje": {"pijlen": 1.0}}
		var s: Scherm = await h.ga("ouder")
		await beelden(3)
		var t := "\n".join(_teksten(s))
		for q: String in ["Kaaf, Laam, Miem en Sien", "soekoen", "hamza", "anti", "de tuinman, de leeuw en de haan: VoxCPM2"] + (["Verhaal 3, hoofdstukje 1: 1 keer", "Kaaf: 1 keer", "Het rondje: 1 keer", "Het vogeltje: 1 keer"] if er else []):
			gelijk(q in t, er, "derde verhaal %s: %s" % ["erin" if er else "nog niet", q])
		for k in s._lijst.get_children(): waar((k as Control).size.x <= 360, "past in de breedte: %s" % k)
		ruim_op()
	Hoofd.boek = {}

## En zo ook het vierde.
func test_het_vierde_verhaal() -> void:
	for er: bool in [true, false]:
		Hoofd.boek = {16: "res://tests/nep/hoofdstuk2.gd" if er else "res://tests/nep/nog_niet.gd", 21: "res://tests/nep/nog_niet.gd", 26: "res://tests/nep/nog_niet.gd", 31: "res://tests/nep/nog_niet.gd"}      # de latere zijn er nog niet
		var h := await hoofd()
		if er: Staat.gegevens["geteld"] = {"keer_16": 1.0, "duur_16": 60.0}
		if er: Staat.gegevens["geschreven"] = {"sjien": {"gleuf": 1.0}, "dubbel": {"gleuf": 1.0}}
		var s: Scherm = await h.ga("ouder")
		await beelden(3)
		var t := "\n".join(_teksten(s))
		for q: String in ["in het vierde Sjien, Thaa, Zaaj en Haa", "sjadda", "de leeuw, de haan, de beer en de wasbeer: VoxCPM2"] + (["Verhaal 4, hoofdstukje 1: 1 keer", "Sjien: 1 keer", "Het dubbel-teken: 1 keer"] if er else []):
			gelijk(q in t, er, "vierde verhaal %s: %s" % ["erin" if er else "nog niet", q])
		for k in s._lijst.get_children(): waar((k as Control).size.x <= 360, "past in de breedte: %s" % k)
		ruim_op()
	Hoofd.boek = {}

## En het vijfde, met de opgerolde Taa en het kleine Alifje.
func test_het_vijfde_verhaal() -> void:
	for er: bool in [true, false]:
		Hoofd.boek = {16: "res://tests/nep/hoofdstuk2.gd", 21: "res://tests/nep/hoofdstuk2.gd" if er else "res://tests/nep/nog_niet.gd", 26: "res://tests/nep/nog_niet.gd", 31: "res://tests/nep/nog_niet.gd"}
		var h := await hoofd()
		if er: Staat.gegevens["geteld"] = {"keer_21": 1.0, "duur_21": 60.0}
		if er: Staat.gegevens["geschreven"] = {"chaa": {"gleuf": 1.0}, "marboeta": {"gleuf": 1.0}}
		var s: Scherm = await h.ga("ouder")
		await beelden(3)
		var t := "\n".join(_teksten(s))
		for q: String in ["in het vijfde Chaa, Djiem, Dhaal en Faa", "taa marboeta", "alif chandjarijja", "de bakker en de goudsmid: VoxCPM2"] + (["Verhaal 5, hoofdstukje 1: 1 keer", "Chaa: 1 keer", "De opgerolde Taa: 1 keer"] if er else []):
			gelijk(q in t, er, "vijfde verhaal %s: %s" % ["erin" if er else "nog niet", q])
		waar("Sjien, Thaa, Zaaj en Haa" in t, "en het vierde staat er ook nog")
		for k in s._lijst.get_children(): waar((k as Control).size.x <= 360, "past in de breedte: %s" % k)
		ruim_op()
	Hoofd.boek = {}

## En het zesde: de an-streepjes, het vogeltje alleen, en de diepe Haa naast de gewone.
func test_het_zesde_verhaal() -> void:
	for er: bool in [true, false]:
		Hoofd.boek = {16: "res://tests/nep/hoofdstuk2.gd", 21: "res://tests/nep/hoofdstuk2.gd", 26: "res://tests/nep/hoofdstuk2.gd" if er else "res://tests/nep/nog_niet.gd", 31: "res://tests/nep/nog_niet.gd"}
		var h := await hoofd()
		if er: Staat.gegevens["geteld"] = {"keer_26": 1.0, "duur_26": 60.0}
		if er: Staat.gegevens["geschreven"] = {"haa": {"gleuf": 1.0}, "haa_dik": {"gleuf": 1.0}, "hamza": {"gleuf": 1.0}, "anstreepjes": {"gleuf": 1.0}}
		var s: Scherm = await h.ga("ouder")
		await beelden(3)
		var t := "\n".join(_teksten(s))
		for q: String in ["in het zesde de diepe Haa, Qaaf, Ajn en Ghajn", "tanwien", "de goudsmid en de ooievaar: VoxCPM2"] + (["Verhaal 6, hoofdstukje 1: 1 keer", "\nHaa: 1 keer", "De diepe Haa: 1 keer", "Het vogeltje alleen: 1 keer", "De twee streepjes: 1 keer"] if er else []):
			gelijk(q in t, er, "zesde verhaal %s: %s" % ["erin" if er else "nog niet", q])
		waar("Chaa, Djiem, Dhaal en Faa" in t, "en het vijfde staat er ook nog")
		for k in s._lijst.get_children(): waar((k as Control).size.x <= 360, "past in de breedte: %s" % k)
		ruim_op()
	Hoofd.boek = {}

## En het zevende: wat dik en dun is, dat Zaa een dikke Dhaal is, en Jaa zonder lichtjes.
func test_het_zevende_verhaal() -> void:
	for er: bool in [true, false]:
		Hoofd.boek = {16: "res://tests/nep/hoofdstuk2.gd", 21: "res://tests/nep/hoofdstuk2.gd", 26: "res://tests/nep/hoofdstuk2.gd", 31: "res://tests/nep/hoofdstuk2.gd" if er else "res://tests/nep/nog_niet.gd"}
		var h := await hoofd()
		if er: Staat.gegevens["geteld"] = {"keer_31": 1.0, "duur_31": 60.0}
		if er: Staat.gegevens["geschreven"] = {"taa": {"gleuf": 1.0}, "taa_dik": {"gleuf": 1.0}, "dhaa_dik": {"gleuf": 1.0}, "jaa_kaal": {"gleuf": 1.0}}
		var s: Scherm = await h.ga("ouder")
		await beelden(3)
		var t := "\n".join(_teksten(s))
		for q: String in ["in het zevende Saad, de dikke Taa, Zaa en Daad", "alle achtentwintig", "moefachcham", "alif maqsoera", "de ooievaar en de wachter: VoxCPM2"] + (["Verhaal 7, hoofdstukje 1: 1 keer", "\nTaa: 1 keer", "De dikke Taa: 1 keer", "\nZaa: 1 keer", "Jaa zonder lichtjes: 1 keer"] if er else []):
			gelijk(q in t, er, "zevende verhaal %s: %s" % ["erin" if er else "nog niet", q])
		waar("de diepe Haa, Qaaf, Ajn en Ghajn" in t, "en het zesde staat er ook nog")
		for k in s._lijst.get_children(): waar((k as Control).size.x <= 360, "past in de breedte: %s" % k)
		ruim_op()
	Hoofd.boek = {}

## Wat het spel tegen het kind zegt, anta of anti: een ouder kan het veranderen, en verder staat het nergens. Zolang er niets gekozen is, is het anta.
func test_anta_of_anti() -> void:
	Hoofd.boek = {11: "res://tests/nep/hoofdstuk2.gd"}
	var h := await hoofd()
	Staat.gegevens["jij"] = ""
	var s: Scherm = await h.ga("ouder")
	await beelden(3)
	var aan := func() -> Array: return ["anta", "anti"].filter(func(w: String) -> bool: return s._lijst.get_node("jij_" + w).theme_type_variation == "Gekozen")
	gelijk(aan.call(), ["anta"], "zolang er niets gekozen is")
	for w: String in ["anti", "anta"]:
		s._lijst.get_node("jij_" + w).pressed.emit()
		await beelden(2)
		gelijk([Staat.jij(), aan.call()], [w, [w]], "een tik op %s" % w)
	var t := "\n".join(_teksten(s))
	waar(not "is een jongen" in t and not "is een meisje" in t, "nergens staat wat het kind is")
	ruim_op()
	Hoofd.boek = {}

func _muis(p: Vector2, neer: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if neer else 0
	e.position = p
	e.global_position = p
	e.pressed = neer
	_vp.push_input(e, true)

## De bladzijde is langer dan een telefoon. Begint de vinger op een knop, dan rolt hij ook, en is dat geen tik op die knop. Een gewone tik doet het nog.
func test_vegen_vanaf_een_knop() -> void:
	Hoofd.boek = {26: "res://tests/nep/nog_niet.gd", 31: "res://tests/nep/nog_niet.gd"}      # met alle verhalen erin is de tekst langer, en staat de knop eerst nog onder het beeld
	var h := await hoofd()
	var s: Scherm = await h.ga("ouder")
	await beelden(3)
	var rol: ScrollContainer = s.find_children("*", "ScrollContainer", true, false)[0]
	var knop: Control = s._lijst.get_node("ondertitel_regel")
	rol.ensure_control_visible(knop)                         # hoe meer verhalen er zijn, hoe langer de tekst erboven
	await beelden(2)
	var begon := rol.scroll_vertical
	var p := knop.get_global_rect().get_center()
	_muis(p, true)
	for i in 10:
		var e := InputEventMouseMotion.new()
		e.button_mask = MOUSE_BUTTON_MASK_LEFT
		e.relative = Vector2(0, -12)
		e.position = p + Vector2(0, -12 * (i + 1))
		e.global_position = e.position
		_vp.push_input(e, true)
		await beelden()
	_muis(p + Vector2(0, -120), false)
	await beelden(3)
	waar(rol.scroll_vertical > begon + 90, "de bladzijde rolt mee: %d" % (rol.scroll_vertical - begon))
	gelijk(Staat.instelling("ondertitel"), null, "en er is niets gekozen")
	rol.scroll_vertical = begon
	await beelden(20)
	rol.scroll_vertical = begon
	await beelden(2)
	knop = s._lijst.get_node("ondertitel_regel")
	for neer: bool in [true, false]: _muis(knop.get_global_rect().get_center(), neer)
	await beelden(3)
	gelijk(Staat.instelling("ondertitel"), "regel", "een tik kiest hem wel")
	Hoofd.boek = {}
	ruim_op()
