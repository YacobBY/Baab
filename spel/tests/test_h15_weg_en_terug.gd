# SPDX-License-Identifier: GPL-3.0-or-later
extends H15proef
## Midden in hoofdstukje 15 gaat het spel dicht, en later weer open. Het kind komt terug waar het was, en alles staat er nog: de trap die het koos met zijn lantaarns, de letters in de stad en de
## bootjes in de haven, de pot verf, en zijn eigen bord boven het deurtje.

const H15 := preload("res://verhaal/hoofdstuk15.gd")

func _brandt(r: Regie, kant: String) -> int: return range(10).filter(func(i: int) -> bool: return r.wereld.ding("lantaarn_%s_%d" % [kant, i])["naam"] == "lantaarn#aan").size()

func test_bij_de_trap() -> void:
	for kant: String in KANTEN:
		var ander := "links" if kant == "rechts" else "rechts"
		var r := await _na("wijzer", kant)
		await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "het verhaal wacht op de trap")
		gelijk([r._wacht["wat"], _brandt(r, kant), _brandt(r, ander)], ["trap_" + kant, 10, 0], "%s: alleen op die trap branden de lantaarns" % kant)
		gelijk([r._opschriften["wijzer"].woord, r.wereld.ding("pijl")["naam"], r.wereld.ding(H15.WACHT[kant])["naam"].begins_with(H15.WACHT[kant])], [H15.WOORD[kant], "pijl#0" if kant == "rechts" else "pijl#4", true], "%s: de pijl wijst, en er wacht iemand" % kant)
		gelijk(_wie_er_zijn(r), ["haan"], "%s: de haan slaapt op de wijzer" % kant)
		gelijk(zinnen.filter(func(z: String) -> bool: return z in ["het_is_nacht_naar_baba", "kies_een_trap"]), [], "%s: en niemand begint opnieuw" % kant)
		await _eind()

## Ging het kind weg nadat het koos en voor het las, dan staat zijn woord er nog, en leest het dat.
func test_gekozen_en_nog_niet_gelezen() -> void:
	for kant: String in KANTEN:
		_met_microfoon("goed")
		var r := await _na(kant, kant)
		if await _tot("wijzer_lezen", "roep"): gelijk(r.bord.woord, H15.WOORD[kant], "%s: zijn eigen woord hangt er" % kant)
		await _tot("trap", "tik")
		gelijk(r._wacht["wat"], "trap_" + kant, "%s: en daar gaan jullie heen" % kant)
		await _eind()

## Halverwege staan jullie op jullie tree, bij wie daar zit. Doet het kind niets, dan lopen jullie na een paar tellen vanzelf verder, ook nu het net terugkomt.
func test_halverwege() -> void:
	for kant: String in KANTEN:
		var r := await _na("trap", kant)
		gelijk(["speler", "maatje"].map(func(id: String) -> bool: return r.wereld.dier(id).hoogte > 0.0), [true, true], "%s: jullie staan op de trap" % kant)
		await _wacht(func() -> bool: return r._wacht["wat"] == H15.WACHT[kant], "%s: hij zit er nog" % kant)
		var begon := tijd
		await _wacht(func() -> bool: return r.reis.plek == "dak", "%s: vanzelf verder" % kant)
		waar(tijd - begon < 16.0, "%s: na %.0f tellen" % [kant, tijd - begon])
		await _eind()

func test_op_het_dak_en_in_de_werkplaats() -> void:
	## stuk, plek, letters in de stad, wie er is, potten, je bord hangt er
	for q: Array in [["halverwege", "dak", 0, ["baba"], 0, 0], ["lucht_laam", "dak", 2, ["baba"], 0, 0], ["lucht", "dak", 4, ["baba"], 0, 0], ["vraag", "dak", 4, ["baba"], 0, 0], ["luik", "werkplaats", -1, null, 0, 0],
			["rana", "werkplaats", -1, ["baba", "rana"], 0, 0], ["kast", "werkplaats", -1, ["baba", "rana"], null, 0], ["verf", "werkplaats", -1, ["baba", "rana"], 1, 0], ["bord", "werkplaats", -1, ["baba", "rana"], null, 1],
			["slapen", "werkplaats", -1, ["rana"], 0, 1], ["kamer", "dak", 4, [], 0, 0]]:
		var r := await _na(q[0], "links" if q[0] == "lucht_laam" else "rechts")
		await _s(0.2)
		gelijk(r.reis.plek, q[1], "na %s: daar is het kind" % q[0])
		if q[2] >= 0:
			var stad: Array = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Stadslichtjes)
			gelijk([stad.size(), H15.LETTERS.filter(func(l: String) -> bool: return stad[0].is_aan(l)).size(), r.bootjes.filter(func(b: Bootje) -> bool: return is_instance_valid(b) and b.wakker).size()], [1, q[2], q[2]], "na %s: de letters in de stad, en hun bootjes" % q[0])
			gelijk(r.wereld.ding("krab")["naam"] == "krab#rust", q[0] not in ["lucht_laam", "kamer"], "na %s: de krab liep mee, als het kind langs de bootjes ging" % q[0])
		if q[3] != null:
			var wie := _wie_er_zijn(r)
			wie.sort()
			gelijk(wie, q[3], "na %s: wie er is" % q[0])
		if q[4] != null: gelijk(H15.POTTEN.filter(func(p: String) -> bool: return q[1] == "werkplaats" and r.wereld.ding(p)["naam"] == p and r.wereld.ding(p)["s"].visible).size(), q[4], "na %s: de potten" % q[0])
		gelijk(r.wereld.toneel().find_children("*", "Node2D", true, false).filter(func(n: Node) -> bool: return n is EigenBord).size(), q[5], "na %s: je eigen bord" % q[0])
		var weg := ["speler", "maatje"].filter(func(id: String) -> bool: return not r.wereld.dier(id).visible)
		gelijk(weg.size(), 2 if q[0] in ["slapen", "kamer"] else 0, "na %s: jij en Stip liggen in bed, of niet" % q[0])
		await _eind()

## Het pijltje terug, het spel dicht, en later de deur weer door: bij de potten, met het goede bed erachter.
func test_weg_bij_de_potten_en_terug() -> void:
	var r := await _na("kast", "links")
	await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "Baba vraagt een kleur")
	await _uitgepraat()
	for i in 2:
		_tik_midden(r.paneel._deur)
		await _s(0.4)
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
	Staat.bewaart = true
	Staat.bewaar()
	Staat.bewaart = false
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.laad()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
	zinnen.clear()
	h.speel(Staat.waar_verder())
	await _wacht(func() -> bool: return h.naam == "wereld" and h.regie != null and h.regie.paneel != null and not h._wisselt, "weer binnen")
	r = h.regie
	await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "Baba wacht op een kleur")
	waar("baba_er_staat_nog_niets_op" in zinnen, "en vroeg het gewoon nog eens")
	_tik_op("verfpot_3")
	await _wacht(func() -> bool: return r.is_af("verf"), "blauw")
	gelijk(r.is_af("links"), true, "en langs welke trap het kind ging weet het spel nog")
	await _eind()
