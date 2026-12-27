# SPDX-License-Identifier: GPL-3.0-or-later
extends H15proef
## Wat het kind ziet in de nacht, op telefoons en tablets: niets hangt voor een letter, de letters op de leuning blijven boven het tekenvlak, de potten staan er helemaal op, je bord hangt boven je deur, en
## in het laatste beeld is het dak leeg, met het raam in de toren en de vierde deur erop.

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]

func _hier(r: Regie, px: Rect2) -> Rect2:
	var a: Vector2 = r.wereld.op_scherm(px.position)
	return Rect2(a, r.wereld.op_scherm(px.end) - a)

func _te_zien(r: Regie, px: Rect2, wat: String) -> void:
	var v := _hier(r, px)
	waar(Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).grow(1.0).encloses(v), "%s is helemaal te zien: %s" % [wat, v])

func _bordvak(r: Regie, b: String) -> Rect2:
	var q: Dictionary = r.kade["borden"][b]
	return Rect2(q["midden"][0] - q["breed"] * 0.5, q["midden"][1] - q["hoog"] * 0.5, q["breed"], q["hoog"])

## Bij de trap is voor het kiezen alles te lezen: de drie borden, en Miem en Sien op hun leuning. Niemand staat ervoor. Op de wijzer staat Jaa, en verder niets.
func test_bij_de_trap() -> void:
	for maat in MATEN:
		var r := await _na("", "rechts", maat)
		if await _tot("welke_trap", "tik"):
			await _s(0.5)
			for b: String in ["boekdeur", "wijzer", "rond"]:
				_te_zien(r, _bordvak(r, b), "%s: het bord %s" % [maat, b])
				for id: String in r.wereld.dieren(): waar(not r.wereld.dier(id).vlak().grow(-4.0).intersects(_bordvak(r, b)), "%s: %s staat voor het bord %s" % [maat, id, b])
			gelijk(r._opschriften["wijzer"].standen, ["goud", "weg", "weg", "weg"] as Array[String], "%s: Jaa, en verder niets" % maat)
			var x := {}
			for l: String in ["miem", "sien"]:
				var hij: Control = r.wereld.toneel().get_node("leuning_" + l)
				x[l] = hij._hier.x
				_te_zien(r, Rect2(hij.position, hij.size * hij.scale), "%s: %s op zijn leuning" % [maat, l])
			waar(x["miem"] > x["sien"] and x["sien"] > _bordvak(r, "wijzer").end.x, "%s: van rechts naar links Miem, Sien, en dan pas Jaa: %s" % [maat, x])
		await _eind()

## Met de letters: het gele bed, de potten, en het bord boven je deur. Op een tablet ligt de balk over een deel van de plek.
func test_in_de_werkplaats() -> void:
	for maat in MATEN:
		var r := await _na("kast", "links", maat)
		await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "Baba vraagt een kleur")
		await _s(1.2)
		_te_zien(r, _bordvak(r, "bed"), "%s: het lege bord" % maat)
		for p: String in ["verfpot_1", "verfpot_2", "verfpot_3"]:
			var pot: Rect2 = r.wereld.vlakken()["ding:" + p]
			waar(pot.end.y <= r.paneel.position.y + 1.0 and minf(pot.size.x, pot.size.y) >= 48.0, "%s: %s staat er helemaal op: %s, en de balk begint op %s" % [maat, p, pot, r.paneel.position.y])
		for id: String in r.wereld.dieren(): waar(not r.wereld.dier(id).vlak().grow(-4.0).intersects(_bordvak(r, "bed")), "%s: %s staat voor het bord" % [maat, id])
		await _eind()

## Mag het kind op de kast tikken, dan mag het ook op de wand: dan zijn alle borden van Baba te zien, ook op een lage tablet, en ook sarier en kitaab, die nu helemaal wakker zijn.
func test_alle_borden_van_baba() -> void:
	for q: Array in MATEN.map(func(m: Vector2i) -> Array: return [m, "rana"]) + [[Vector2i(480, 640), "luik"], [Vector2i(480, 640), "bord"]]:
		var maat: Vector2i = q[0]
		var stuk: String = q[1]                              # wie wegging en terugkomt, of wie het hele stuk zag, of wie straks gaat slapen
		var r := await _na(stuk, "rechts", maat)
		await _wacht(func() -> bool: return r._wacht["soort"] == "tik" and r._wacht["wat"] == "verfkast", "het kind mag op de kast tikken")
		await _s(1.5)
		for b: String in ["wand_1", "wand_2", "wand_6", "wand_8", "bed"]: _te_zien(r, _bordvak(r, b), "%s, na %s: het bord %s" % [maat, stuk, b])
		var kast: Rect2 = r.wereld.vlakken()["ding:verfkast"]
		waar(kast.end.y <= r.paneel.position.y + 1.0, "%s, na %s: en de kast ook: %s" % [maat, stuk, kast])
		await _eind()

## Naar de toren is het laatste streepje altijd boven, ook als het kind zelf voor anti koos. En de hokjes zijn klein en leeg: het kind leest nu alleen.
func test_de_vraag_naar_de_toren() -> void:
	for hoe: String in ["", "anta", "anti"]:
		_met_microfoon("goed")
		var r := await _na("toren")
		if hoe != "": Staat.gegevens["jij"] = hoe
		await _tikt("tas:leeuwenbord")
		if await _tot("vraag_lezen", "roep"):
			gelijk(r.bord.woord, "man_anta", "%s: altijd anta" % hoe)
			gelijk(r.bord._hokjes.map(func(q: Variant) -> float: return float(q.sterkte)).max(), 0.0, "%s: kleine, lege hokjes" % hoe)
			await _wacht(func() -> bool: return "hij_hoorde_je" in zinnen, "hij hoorde je")
			waar(r.wereld.toneel().has_node("torenraam") and r.wereld.toneel().get_node("torenraam").staat, "en hij blijft staan")
			await _wacht(func() -> bool: return "baba_hij_gaat_ook_slapen" in zinnen, "hij gaat ook slapen")
			gelijk(r.wereld.ding("toren")["naam"], "toren#0", "het lichtje is uit")
		await _eind()

## Komt het raam in de toren dichtbij, dan zie je het helemaal, met wie erachter staat: ook op een lage tablet, waar de bovenkant van het dak buiten beeld valt.
func test_het_raam_past_erop() -> void:
	for maat in MATEN:
		_met_microfoon("goed")
		var r := await _na("toren", "rechts", maat)
		await _tikt("tas:leeuwenbord")
		if await _wacht(func() -> bool: return is_instance_valid(r) and r.op_plek() and r.wereld.toneel().has_node("torenraam") and r.wereld.toneel().get_node("torenraam").staat, "%s: hij staat er" % maat):
			await _s(0.4)
			var t: Control = r.wereld.toneel().get_node("torenraam")
			if maat != Vector2i(480, 640): gelijk(t.omlaag, 0.0, "%s: het hoeft niet te zakken" % maat)
			_te_zien(r, Rect2(84, 85 + t.omlaag, 102, 93), "%s: het raam, met zijn lijst" % maat)
		await _eind()

## Het laatste beeld: het dak is leeg, ook de krab is weg, want zijn lantaarn hangt bij je bed. Van dichtbij zie je het raam in de toren en de vierde deur, en daarna weer de hele haven.
func test_het_laatste_beeld() -> void:
	for maat in MATEN:
		var r := await _na("kamer", "rechts", maat)
		gelijk([r.reis.plek, r.wereld.ding("krab")["naam"]], ["dak", "niets"], "%s: op het dak, en zonder krab" % maat)
		waar(["speler", "maatje"].all(func(id: String) -> bool: return not r.wereld.dier(id).visible) and _wie_er_zijn(r).is_empty(), "%s: het dak is leeg" % maat)
		await _wacht(func() -> bool: return str(r.wereld.ding("stranddeur")["naam"]).begins_with("stranddeur"), "een vierde deur")
		await _s(0.6)
		gelijk(r.wereld.ding("toren")["naam"], "toren#lager", "%s: een raam lager brandt het weer" % maat)
		_te_zien(r, Rect2(r.wereld.ding("stranddeur")["px"] - Vector2(6, 11), Vector2(12, 11)), "%s: de vierde deur" % maat)
		_te_zien(r, Rect2(r.kade["toren"]["raam"][0] - 5, r.kade["toren"]["raam"][1] - 5, 10, 24), "%s: het raam, en dat eronder" % maat)
		await _tot("klaar")
		await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "%s: de letters staan er" % maat)
		waar(r.wereld._zoom.x < 1.05, "%s: het beeld is weer gewoon" % maat)
		for b: Bootje in r.bootjes: if is_instance_valid(b): _te_zien(r, Rect2(b.zeil() - Vector2(6, 6), Vector2(12, 12)), "%s: het zeil van %s" % [maat, b.letter])
		var slot: Slot = r._boven.get_node("slot")
		gelijk(slot.letters.map(func(f: LetterFiguur) -> String: return f.letter), ["kaaf", "laam", "miem", "sien"], "%s: de vier van dit verhaal zwaaien" % maat)
		for f in slot.letters: for b: Bootje in r.bootjes: if is_instance_valid(b):
			var zeil := _hier(r, Rect2(b.zeil() - Vector2(8, 9), Vector2(16, 16)))
			waar(not Rect2(f.position + f.vlak().position, f.vlak().size).intersects(zeil), "%s: %s hangt over het zeil van %s" % [maat, f.letter, b.letter])
		await _eind()
