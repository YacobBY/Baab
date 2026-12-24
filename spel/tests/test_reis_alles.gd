# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Water en vuur, uit hoofdstukje 3 (docs/VERHAAL.md): elke stand die er bestaat, en alles wat het kind daar kan doen. En wat er gezegd wordt "als het anders loopt".

const Nep := preload("res://tests/nep/nepplekken.gd")

func test_vanaf_elke_stand_naar_het_eind() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk5.gd"}
	var naar := await _alle_standen(2)
	var stappen := 0
	for s: String in naar: stappen += naar[s].size()
	print("%d standen, %d stappen ertussen" % [naar.size(), stappen])
	waar(naar.size() >= 18, "alle volgordes zijn er: %d standen" % naar.size())
	for eerst: String in ["ketel lucifers", "ketel water |", "fornuis lucifers |", "ketel lucifers water"]:      # lucifers voor, tussen en na de ketel en het water
		waar(naar.keys().any(func(s: String) -> bool: return s.get_slice("|", 0).strip_edges() == ("fornuis " + eerst.trim_prefix("fornuis ").trim_suffix(" |"))), "ook deze volgorde: %s" % eerst)
	Hoofd.boek = {}
	Nep.ruim_op()

## De tabel "Als het anders loopt". [wat er af is, plek, tas, waar het kind op tikt, wat er gezegd wordt]
func test_als_het_anders_loopt() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk5.gd"}
	oor = "goed"
	var h := await _begin(1)
	Nep.zet_klaar()
	for q: Array in [
			[["fornuis"], "nepplein", [], "ding:fontein", ["waar_doen_we_het_water_in"], "de fontein zonder ketel"],
			[["fornuis", "ketel", "water"], "nephuis", ["ketel_vol"], "dier:baba", ["baba_water_heb_ik"], "met water, zonder lucifers"],
			[["fornuis", "lucifers"], "nephuis", ["lucifers"], "dier:baba", ["baba_vuur_heb_ik"], "met lucifers, zonder water"],
			[["fornuis"], "nephuis", [], "dier:baba", ["baba_nu_nog_lucifers", "baba_ketel_is_leeg"], "met niets"],
			[["begin"], "kade", [], "dier:nabil", ["hallo_nabil"], "op de kade voor het bord licht geeft"]]:
		Staat.gegevens["gebleven"] = {"hoofdstuk": 2, "tot": q[0][-1], "af": q[0], "plek": q[1], "tas": q[2], "thuis": ["baa", "alif", "noen"], "dieren": {"baba": {"plek": "nephuis", "staplek": "baba", "plaat": "muis"}, "nabil": {"plek": "kade", "staplek": "nabil_kruk", "plaat": "olifant"}}}
		h.speel(2)
		await _tot_rust(h)
		var r: Regie = h.regie
		var gezegd: Array[String] = []
		var hoor := func(id: String) -> void: if id.begins_with("nl/") and not id.trim_prefix("nl/") in gezegd: gezegd.append(id.trim_prefix("nl/"))
		var af: Array = r.reis.klaar.duplicate()
		Geluid.stem_klaar.connect(hoor)
		r.wereld.tik(r.wereld.vlakken()[q[3]].get_center())
		await beelden(3)
		await _tot_rust(h)
		Geluid.stem_klaar.disconnect(hoor)
		gelijk(gezegd, q[4], q[5])
		gelijk([r.reis.klaar, r.reis.plek], [af, q[1]], q[5] + ": er is verder niets gebeurd")
		if q[1] == "kade": gelijk(r.bootjes, [], "de zee is nog leeg")
	await _eind(h)
	Hoofd.boek = {}
	Nep.ruim_op()

## De tabel "Hints": waar het kind ook is, eerst op welke plek, dan bij wie of wat; en is het er al, dan niet meer op welke plek.
func test_hints() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk5.gd"}
	oor = "goed"
	var h := await _begin(1)
	Nep.zet_klaar()
	for q: Array in [
			[["fornuis"], "nephuis", ["hint_bij_het_fornuis", "hint_iets_dat_rammelt"], "fornuis"],
			[["fornuis", "ketel", "lucifers"], "nephuis", ["hint_op_het_plein", "hint_bij_de_fontein"], "uitgang:nepplein"],
			[["fornuis", "ketel", "lucifers"], "nepplein", ["hint_bij_de_fontein"], "fontein"],
			[["fornuis", "ketel", "water"], "nephuis", ["hint_op_de_kade", "hint_bootjes_op_zee"], "uitgang:nepplein"],
			[["fornuis", "ketel", "water"], "nepplein", ["hint_op_de_kade", "hint_bootjes_op_zee"], "uitgang:kade"],
			[["fornuis", "ketel", "water", "lucifers"], "kade", ["hint_in_de_werkplaats", "hint_bij_baba"], "uitgang:plein"],
			[["fornuis", "ketel", "water", "lucifers"], "nephuis", ["hint_bij_baba"], "dier:baba"]]:
		Staat.gegevens["gebleven"] = {"hoofdstuk": 2, "tot": q[0][-1], "af": q[0], "plek": q[1], "tas": ["ketel"], "thuis": ["baa"], "dieren": {"baba": {"plek": "nephuis", "staplek": "baba", "plaat": "muis"}}}
		h.speel(2)
		await _tot_rust(h)
		gelijk([h.regie._hints, h.regie._wacht["wat"]], [q[2], q[3]], "%s, op %s" % [q[0], q[1]])
	await _eind(h)
	Hoofd.boek = {}
	Nep.ruim_op()

## Je dier is nog onderweg naar Baba als het kind weggaat. Het komt aan terwijl het doek dichtgaat, en dan is het verhaal er al niet meer.
func test_nog_onderweg() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk5.gd"}
	var h := await _begin(1)
	h.speel(2)
	await _tot_rust(h)
	var w: Scherm = h.regie.wereld
	h.stop_verhaal()
	await beelden(3)
	w.dier_getikt.emit("baba")
	w.getikt.emit("fontein")
	w.uitgang.emit("nepplein")
	await beelden(3)
	gelijk(h.scherm, w, "er gebeurt niets meer")
	await _eind(h)
	Hoofd.boek = {}
	Nep.ruim_op()
