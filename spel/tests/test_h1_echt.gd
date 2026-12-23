# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het hoofdstukje in echte tijd: van begin tot eind, overal op tikken terwijl Stip praat, en weggaan en terugkomen.

func test_van_begin_tot_eind() -> void:
	await _begin()
	h.speel(1)
	var straks := [0.0]
	var tikt := func(r: Regie) -> void:                        # in de film geeft een tik een sterretje, meer niet
		if not r._stap.begins_with("film") or tijd < straks[0]: return
		straks[0] = tijd + 1.0
		_tik(Vector2(200, 300))
	await _tot("film_nacht")
	var begon := tijd
	if await _tot("opening", "", tikt):
		var r: Regie = h.regie
		waar(tijd - begon > 23.0, "de film duurt even lang als het kind tikt: %.1f" % (tijd - begon))
		waar(r.wereld.dier("speler") != null and r.wereld.dier("maatje") != null, "na de film staan jij en Stip op de kade")
		waar(r.paneel.visible and not r.leg_anders.is_valid(), "de balk is er, en de film legt het beeld niet meer")
		await _wacht(func() -> bool: return r.wereld.position.y == 0.0, "de plek ligt weer bovenaan")
	var open := [false]
	await _tot("kijkje", "", func(r: Regie) -> void: if r._stap == "bord_lezen" and r.bord == null and str(r.wereld.ding("poort").get("naam", "")).ends_with("poort#open"): open[0] = true)
	waar(open[0], "de poort staat open, en het bord hangt er niet meer voor")
	for id: String in ["poort_is_dicht", "hij_heet_baa", "naam_baa", "klank_baa", "giet_hem_vol", "en_zijn_lichtje", "stip", "baa_is_thuis", "kijk_op_zee", "hij_heet_alif", "naam_alif", "klank_alif", "thee_baba", "dan_komt_alif", "bord_wil_nog_een_baa",
		"schrijf_de_eerste", "baab_dat_is_een_deur"]: waar(id in zinnen, id + " klinkt")
	waar(zinnen.find("hij_heet_baa") < zinnen.find("hij_zegt_b") and zinnen.find("hij_zegt_b") < zinnen.find("roep_zijn_naam"), "op volgorde")
	waar(not "hij_hoorde_je" in zinnen, "er was geen microfoon")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[1], {}], "af, en de volgende keer van voren af aan")
	if await _wacht(func() -> bool: return h.scherm.get_node_or_null("nogeens") != null, "de knoppen op het slotscherm"):
		_tik_midden(h.scherm.get_node("nogeens"))
		await _wacht(func() -> bool: return h.naam == "wereld" and h.regie._stap != "", "nog eens")
		gelijk(h.regie.stappen, ["film_nacht"], "nog eens begint met de film: misschien is het een ander kind")
	await _eind()

const OPMERKINGEN := ["kruk_van_nabil", "he_zijn_pet", "de_lamp_is_uit", "zo_heet_de_stad", "lees_jij_later_voor", "dicht_eerst_het_bord"]

## Een kind dat iets anders aantikt zodra Stip iets zegt. Hoogstens twee opmerkingen tussen twee zinnen van het verhaal, en geen een midden in de les van een letter.
func test_overal_op_tikken() -> void:
	await _vanaf("")
	var laatst := [0, ""]
	await _tot("alif_gieten", "schrijf", func(r: Regie) -> void:
		if r._spreekt == laatst[1] or r._spreekt == "" or r._wacht["soort"] in ["schrijf", "tik"]: return
		laatst[0] += 1
		laatst[1] = r._spreekt
		r._zei_bij.clear()                                    # die telt op de klok van de computer, en hier gaat alles tien keer zo snel
		_tik_op(["toren", "stadsbord", "poort", "kruk"][laatst[0] % 4]))
	var rij := 0
	var meest := 0
	for z in zinnen:
		rij = rij + 1 if z in OPMERKINGEN else 0
		meest = maxi(meest, rij)
	gelijk(meest, 2, "hoogstens twee opmerkingen achter elkaar: %s" % [zinnen])
	for les: Array in [["hij_heet_baa", "hij_zegt_b", "roep_zijn_naam", "naam_baa"], ["hij_heet_alif", "hij_zegt_aa", "roep_zijn_naam", "naam_alif"]]:
		gelijk(zinnen.slice(zinnen.find(les[0])).slice(0, 4), les, "de les blijft heel")
	await _eind()

## Het kind doet al wat Stip gaat vragen: dan vraagt ze het niet meer. En wat ze nog bij iets anders wilde zeggen laat ze, ook als het kind alleen ergens anders naar kijkt.
func test_wie_het_al_doet() -> void:
	await _vanaf("")
	if await _wacht(func() -> bool: return "dol_op_nieuw" in zinnen, "de opening"):
		_tik_op("toren")
		_konijn_bij("sloep")
		await _wacht(func() -> bool: return h.regie._spreekt == "de_lamp_is_uit", "de lamp")
		_tik_op("sloep")
		await _tot("baa_gieten")
		waar(not "zie_je_die_boot" in zinnen, "Stip vraagt niet meer om de boot: %s" % [zinnen])
	await _eind()
	for daarna: String in ["paal", "krab"]:
		await _vanaf("baa")
		if await _wacht(func() -> bool: return "zie_je_die_paal" in zinnen, "de paal"):
			_tik_op("toren")
			_konijn_bij("paal")
			_tik_op(daarna)
			if daarna == "paal": await _tot("alif_gieten")
			else: await _wacht(func() -> bool: return h.regie._spreekt == "" and h.regie._tussendoor.is_empty(), "Stip is uitgesproken")
			waar(not "de_lamp_is_uit" in zinnen, "Stip begint niet meer over de lamp: %s" % [zinnen])
		await _eind()

## Zodra een letter thuis is, is dat bewaard, ook als zijn bootje nog vaart. Gaat het spel dan dicht, dan begint het straks daar, zonder film, en zit de verf of
## de thee gewoon in de tas.
func test_verder_waar_je_was() -> void:
	for q: Array in [["", "baa", 0, "verf", "paal"], ["baa", "alif", 1, "thee", "bord"]]:
		await _vanaf(q[0])
		Staat.bewaart = true
		if await _tot("bootje_" + q[1]):
			waar(not "film_nacht" in h.regie.stappen, "de film hoort bij het begin")
			var b: Bootje = h.regie.bootjes[q[2]]
			var zee := b.position
			await _wacht(func() -> bool: return b.position.x < zee.x - 5.0, "het bootje vaart")
			waar(not Staat.heeft(q[3]), "de lading is er nog niet")
			h.stop_verhaal()
			Staat.bewaart = false
			Staat.gegevens = Staat.LEEG.duplicate(true)
			Staat.laad()
			h.speel(1)
			await _wacht(func() -> bool: return h.regie._stap != "", "verder")
			gelijk([h.regie.stappen, Staat.is_thuis(q[1]), Staat.heeft(q[3])], [[q[4]], true, true], "verder na %s, met zijn lading in de tas" % q[1])
			var lig: Array = h.regie.kade["boot"]["lig"][q[2]]
			gelijk([h.regie.bootjes[q[2]].position, h.regie.bootjes[q[2]].wakker], [Vector2(lig[0], lig[1]), true], "en zijn bootje ligt aan de kade")
		Staat.bewaart = false
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
		await _eind()

## Een tik op het pijltje is nog niet genoeg: pas de tweede gaat weg. Zo is het ook met de terugknop van het toestel.
func test_het_pijltje() -> void:
	for knop: Callable in [func() -> void: _tik_midden(h.regie.paneel._deur), func() -> void: h.terug()]:
		await _vanaf("baa")
		if await _tot("paal", "tik"):
			knop.call()
			await _s(0.3)
			gelijk([h.naam, h._wisselt], ["wereld", false], "na een keer")
			knop.call()
			await _wacht(func() -> bool: return h.naam == "titel", "na nog een keer de deur")
		await _eind()

## Schrijft het kind een andere letter dan er op het bord hoort, dan komt die kijken, en Stip noemt de letter waar het bord op wacht.
func test_een_andere_letter_op_het_bord() -> void:
	await _vanaf("alif")
	if await _tot("bord_alif", "schrijf") and await _wacht(func() -> bool: return h.regie._spreekt == "", "Stip is uitgesproken"):
		var v: TekenVlak = h.regie.vlak
		zinnen.clear()
		var k := Schrijver.kader(Schrijver.romp("baa_los"))
		var past := Transform2D(0.0, Vector2.ONE * 200.0 / k.size.x, 0.0, v.size * 0.5 - k.get_center() * 200.0 / k.size.x)
		for lijn: PackedVector2Array in Schrijver.romp("baa_los") + [PackedVector2Array([Vector2(k.get_center().x, k.end.y + 34.0)])]:
			_pen_neer(v, past * lijn[0])
			for p in lijn: _pen_naar(v, past * p)
			_pen_op(v)
		await _wacht(func() -> bool: return zinnen.size() > 2 and h.regie._spreekt == "", "drie zinnen")
		gelijk(zinnen, ["naam_baa", "hoi_baa_kijken", "bord_wacht_op_alif"], "Baa komt kijken, en het bord wacht op Alif")
		waar(is_instance_valid(h.regie.vlak) and h.regie.stand()["wacht"] == {"soort": "schrijf", "wat": "alif"}, "en het kind mag het gewoon nog eens proberen")
	await _eind()
