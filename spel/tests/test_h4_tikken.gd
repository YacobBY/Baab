# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Proef
## De tabellen "Waar je op kunt tikken" en "Hints" van hoofdstukje 4 (docs/VERHAAL.md): op elk moment dat het verhaal op een tik wacht.

const BIJ := ["bootje", "toeter", "hutbord", "wekken"]      ## daar is het hele dak te zien. Bij het luik en bij de thee staat het beeld van dichtbij

func _bij(h: Hoofd, stuk: String) -> Regie:
	Staat.gegevens["gebleven"] = tot(stuk)
	h.speel(4)
	await _tot_rust(h)
	return h.regie

## Dit doet het kind, en dit hoort het dan van iemand.
func _hoort(doe: Callable) -> Array[String]:
	var gezegd: Array[String] = []
	var hoor := func(id: String) -> void: if id.begins_with("nl/"): gezegd.append(id.trim_prefix("nl/"))
	Geluid.stem_klaar.connect(hoor)
	await doe.call()
	Geluid.stem_klaar.disconnect(hoor)
	return gezegd

func test_waar_je_op_kunt_tikken() -> void:
	oor = "goed"
	var h := await _begin(0)
	for stuk: String in BIJ:
		for q: Array in [["ding:toren", ["zie_je_dat_raam"]], ["ding:rand", ["best_hoog"]], ["uitgang:werkplaats", ["rana_niet_weggaan"]], ["ding:nest", []], ["ding:gekko", []], ["ding:hut", []], ["ding:toeter", ["de_toeter_zegt"] if stuk in ["hutbord", "wekken"] else []], ["ding:roepbord", []]]:
			if stuk in ["toeter", "wekken"] and q[0] == "ding:" + {"toeter": "toeter", "wekken": "roepbord"}[stuk]: continue      # daar wacht het verhaal zelf op
			var r := await _bij(h, stuk)
			var wat := "%s, bij %s" % [q[0], stuk]
			var wacht := r._wacht.duplicate()
			gelijk(await _hoort(func() -> void:
				r.wereld.tik(r.wereld.vlakken()[q[0]].get_center())
				await beelden(3)
				if q[0] == "ding:roepbord": waar(r._opschriften["roepbord"]._bromt > 0.0, wat + ": de letters brommen")
				if q[0] == "ding:toeter": gelijk(is_instance_valid(r.bordwerk()._toeter), stuk in ["hutbord", "wekken"], wat + ": na stap 3 mag het kind erop spelen, en daarvoor zegt hij alleen pfff")
				await beelden(12)), q[1], wat)
			gelijk(r._wacht, wacht, wat + ": het verhaal wacht nog op hetzelfde")
	await _eind(h)

## Na de hints wijst Stip het aan, en hoor je de vraag nog eens: van haar, van Rana, of van onder het luik.
func test_hints() -> void:
	oor = "goed"
	var h := await _begin(0)
	for q: Array in [["bootje", "bootje:baa", ["hint_naar_de_zee", "hint_bootje_met_de_mand"], "rana_mijn_knijpers"], ["toeter", "toeter", ["hint_bij_het_trapgat", "hint_koperen_hoorn"], "de_toeter_zegt"],
			["hutbord", "dier:rana", ["hint_rana_weet_het", "hint_tik_op_rana"], "zullen_we_je_naam"], ["wekken", "roepbord", ["hint_bij_het_trapgat", "hint_bij_het_grote_bord"], "dit_is_het_roepbord"],
			["baba", "luik", ["hint_bij_het_trapgat"], "baba_ik_kom_zo"], ["slok", "theeblad", [], "rana_thee_op_het_dak"]]:
		var r := await _bij(h, q[0])
		gelijk([r._wacht["wat"], r._hints, r._vraag], [q[1], q[2], q[3]], "de hints bij " + q[0])
		gelijk(await _hoort(func() -> void:
			for i in q[2].size() + 1:
				r._op_dier("maatje")
				await beelden(12)), q[2] + [q[3]], "wat het kind hoort als het %d keer op Stip tikt, bij %s" % [q[2].size() + 1, q[0]])
	await _eind(h)

## Er is geklopt. Een tik op het luik doet het open, en een tik op de tegels er vlak voor ook: dan zegt Rana niet meer dat er niemand weg mag, want er wil juist iemand binnen.
func test_het_luik_open() -> void:
	oor = "goed"
	var h := await _begin(0)
	for q: Array in [["ding:luik", 0.5], ["uitgang:werkplaats", 0.9]]:
		var knop: String = q[0]
		var r := await _bij(h, "baba")
		gelijk([r._wacht["wat"], r.wereld._gloeit, r.wereld.dier("baba")], ["luik", ["luik"], null], "%s: het verhaal wacht, het luik gloeit, en Baba staat er nog onder" % knop)
		var vak: Rect2 = r.wereld.vlakken()[knop]
		var hier := vak.position + vak.size * Vector2(0.5, q[1])
		gelijk(r.wereld._wat(hier), knop, "daar zit het")
		var zei := await _hoort(func() -> void:
			r.wereld.tik(hier)
			await _tot_rust(h))
		gelijk([r.is_af("baba"), r.wereld.dier("baba") != null, "rana_niet_weggaan" in zei, zei.slice(0, 1)], [true, true, false, ["baba_zijn_we_er_al"]], "%s: Baba is boven" % knop)
	await _eind(h)

## "Kom!" Een tik op het blad is goed, en een tik op Rana die roept ook. Het luik is dan weer gewoon dicht.
func test_een_glas_thee() -> void:
	oor = "goed"
	var h := await _begin(0)
	for knop: String in ["ding:theeblad", "dier:rana"]:
		var r := await _bij(h, "slok")
		gelijk(await _hoort(func() -> void:
			r.wereld.tik(r.wereld.vlakken()["uitgang:werkplaats"].get_center())
			await beelden(12)), [], "het luik is dicht, en niemand zegt er iets van")
		gelijk([r._wacht["wat"], r.is_af("slok")], ["theeblad", false], "het verhaal wacht op het kind")
		r.wereld.tik(r.wereld.vlakken()[knop].get_center())
		await _tot_rust(h)
		waar(r.is_af("slok"), "%s: jullie drinken thee" % knop)
	await _eind(h)

## Tikt het kind op het lege bordje zelf in plaats van op Rana, dan is dat ook goed.
func test_het_bordje_mag_ook() -> void:
	oor = "goed"
	var h := await _begin(0)
	var r := await _bij(h, "hutbord")
	r.wereld.tik(r.wereld.vlakken()["ding:hutbord"].get_center())
	await _tot_rust(h)
	waar(r.is_af("hutbord") and r._wacht["wat"] == "roepbord", "het bord hangt er: %s" % [r.reis.klaar])
	await _eind(h)

## Het kind tikt eerst op het bootje van Noen. Dan vraagt Stip om die letter, en zijn de kussens er het eerst.
func test_het_andere_bootje_eerst() -> void:
	oor = "goed"
	var h := await _begin(0)
	var r := await _bij(h, "bootje")
	r.wereld.tik(_te_tikken(r)["bootje:noen"].get_center())
	for i in 4000:
		await beelden()
		if r.is_af("bootje"): break
		if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
	gelijk([r.is_af("bootje"), r.reis.haven.binnen.keys(), r.wereld.ding("kussens")["naam"], str(r.wereld.ding("hut")["naam"]).begins_with("hut#los")], [true, ["dak/noen"], "kussens", true], "Noen is binnen, met de kussens; het laken waait nog los")
	await _tot_rust(h)
	gelijk([r.reis.haven.binnen.keys(), r.wereld.ding("hut")["naam"], r._wacht["wat"]], [["dak/noen", "dak/baa"], "hut#vast", "toeter"], "en dan de knijpers")
	await _eind(h)
