# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabellen "Waar je op kunt tikken", "Als het anders loopt" en "Hints" van hoofdstukje 8 (docs/VERHAAL-2.md, hoofdstukje 3): op elk moment dat het verhaal op een tik wacht.

const H8 := preload("res://verhaal/hoofdstuk8.gd")
static var _bewaard := {}              ## na welk stuk -> wat er dan bewaard is

func _met_de_bewaarde(h: Hoofd) -> void:
	if not _bewaard.is_empty(): return
	h.speel(8)
	for i in 6000:
		await beelden()
		var r: Regie = h.regie
		if r == null or r.paneel == null or h._wisselt: continue
		if r.gebleven() != "" and not _bewaard.has(r.gebleven()): _bewaard[r.gebleven()] = {"gebleven": Staat.gegevens["gebleven"].duplicate(true), "wakker": Staat.gegevens.get("wakker", {}).duplicate(true)}
		if r._stap == "klaar": return
		if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
		elif r._wacht["soort"] == "tik" and r.wachten.wacht_nu: _tik_op_knop(r, str(r._wacht["wat"]))

func _bij(h: Hoofd, stuk: String) -> Regie:
	for k: String in _bewaard[stuk]: Staat.gegevens[k] = _bewaard[stuk][k].duplicate(true)
	h.speel(8)
	await _tot_rust(h)
	return h.regie

## Dit doet het kind, en dit hoort het dan van iemand.
func _hoort(doe: Callable) -> Array[String]:
	var gezegd: Array[String] = []
	var hoor := func(id: String) -> void: gezegd.append(id.trim_prefix("nl/"))
	Geluid.stem_klaar.connect(hoor)
	await doe.call()
	Geluid.stem_klaar.disconnect(hoor)
	return gezegd

func _tik_nu(r: Regie, knop: String, straks := 14) -> Array[String]:
	return await _hoort(func() -> void:
		r.wereld.tik(r.wereld.vlakken()[knop].get_center())
		await beelden(straks))

func test_in_de_tuin() -> void:
	oor = "goed"
	var h := await _begin(0)
	await _met_de_bewaarde(h)
	for q: Array in [["1", "noen"], ["2", "baa"], ["3", "taa"], ["4", "waaw"]]:
		var r := await _bij(h, "roepen")
		gelijk(await _tik_nu(r, "ding:stok_" + q[0]), ["ar/naam_" + q[1], "ar/klank_" + q[1]], "de plant op stokje %s zegt zijn naam en zijn klank" % q[0])
	for q: Array in [["ding:bloembedbord", "nabaat"], ["ding:boombord", "toet"]]:
		var r := await _bij(h, "roepen")
		r.wereld.tik(r.wereld.vlakken()[q[0]].get_center())
		await beelden(3)
		gelijk(r.bord.woord if is_instance_valid(r.bord) else "", q[1], "%s geeft licht, en leest zichzelf voor" % q[0])
	var r := await _bij(h, "roepen")
	r.wereld.tik(r.wereld.vlakken()["ding:stok_los"].get_center())
	await beelden(3)
	waar(r.vlak != null and is_instance_valid(r.vlak) and r.vlak.stijl == "bordje", "op het lege stokje mag het kind een letter schrijven")
	r = await _bij(h, "roepen")
	gelijk(await _tik_nu(r, "uitgang:heuvel"), ["nog_niet_klaar-1", "nog_niet_klaar-2"] if ResourceLoader.exists("res://stem/nl/nog_niet_klaar-1.ogg") else ["nog_niet_klaar"], "de tuin uit mag nog niet")
	await _eind(h)

## Plop: een bes in je mond, en je tong is paars. Zo vaak als het kind wil.
func test_een_bes_uit_de_boom() -> void:
	oor = "goed"
	var h := await _begin(0)
	await _met_de_bewaarde(h)
	var r := await _bij(h, "roepen")
	var klonk: Array[String] = []
	var hoor := func(naam: String, _db: float) -> void: klonk.append(naam)
	Geluid.begint.connect(hoor)
	for keer in 2:
		klonk.clear()
		await _tik_nu(r, "ding:moerbeiboom", 24)
		waar("plop" in klonk and "hap" in klonk, "keer %d: plop, en hap: %s" % [keer + 1, klonk])
		waar(r.wereld.toneel().get_children().any(func(n: Node) -> bool: return n is H8.Tong), "keer %d: een paarse tong" % (keer + 1))
		gelijk(r._wacht["wat"], "uitgang:tuinhuis", "en het verhaal wacht nog op hetzelfde")
	Geluid.begint.disconnect(hoor)
	await _eind(h)

func test_bij_het_tuinhuis() -> void:
	oor = "goed"
	var h := await _begin(0)
	await _met_de_bewaarde(h)
	var r := await _bij(h, "ding")
	gelijk(await _tik_nu(r, "ding:klimop"), ["yara_een_deurknop"], "voor stap 5: Yara voelt iets onder de klimop")
	for d: String in ["wegwijzer", "brievenbus"]:
		r = await _bij(h, "klimop")
		gelijk(await _tik_nu(r, "ding:" + d, 3), [], "%s zegt niets" % d)
		waar(r._opschriften[d]._bromt > 0.0, "%s: de letters brommen" % d)
	r = await _bij(h, "ramen")
	gelijk(await _tik_nu(r, "ding:deurtje", 24), ["yara_wie_is_daar", "ar/woord_daar"], "klop, klop. Wie is daar? Daar!")
	r = await _bij(h, "billen")
	for wie: String in ["noera", "yara"]: gelijk(await _tik_nu(r, "dier:" + wie, 6), ["ar/groet_hajjaa_zusjes"] if ResourceLoader.exists("res://stem/ar/groet_hajjaa_zusjes.ogg") else [], "als er iemand vastzit moedigt %s je aan" % wie)
	r = await _bij(h, "ramen")
	gelijk(await _tik_nu(r, "ding:yarabord"), ["yara_twee_ramen-1", "yara_twee_ramen-2"] if ResourceLoader.exists("res://stem/nl/yara_twee_ramen-1.ogg") else ["yara_twee_ramen"], "Yara in haar raam zegt nog eens wat ze het laatst zei")
	r = await _bij(h, "ramen")
	r.wereld.tik(r.wereld.vlakken()["ding:huisbord"].get_center())
	await beelden(3)
	gelijk(r.bord.woord if is_instance_valid(r.bord) else "", "daar", "het bord van het huis leest zichzelf voor")
	await _eind(h)

## De borden van de paal slapen, ook al riep het kind Daal net wakker: in het volgende hoofdstukje roept het ze zelf.
func test_de_paal_slaapt() -> void:
	oor = "goed"
	var h := await _begin(0)
	await _met_de_bewaarde(h)
	for stuk: String in ["klimop", "daar", "noeraa"]:
		var r := await _bij(h, stuk) if stuk != "noeraa" else await _bij(h, "ramen")
		for b: String in ["wegwijzer", "brievenbus"]: waar(r._opschriften[b].standen.all(func(s: String) -> bool: return s == "dof"), "%s, bij %s: %s" % [b, stuk, r._opschriften[b].standen])
	gelijk(Staat.gegevens.get("wakker", {}).get("tuinhuis", {}), {}, "en hoofdstukje 9 vindt ze zo")
	await _eind(h)

## Elke hint, in de volgorde van de tabel; daarna wijst Stip het aan, en hoor je de vraag nog eens.
func test_hints() -> void:
	oor = "goed"
	var h := await _begin(0)
	await _met_de_bewaarde(h)
	for q: Array in [["roepen", "uitgang:tuinhuis", ["hint_groene_muur", "groet:zusjes:hajjaa", "hint_loop_het_paadje_in"], "hint_groene_muur"], ["ding", "dana", ["hint_naar_de_zee", "hint_bij_de_dolfijn"], "er_springt_iets_uit_zee"],
			["klimop", "huisbord", ["hint_het_ding_weet_het", "hint_tik_op_het_ding"], "het_ding_weet_het"], ["billen", "deurtje", ["hint_bij_het_deurtje"], "trek_hem_los"],
			["plop", "dier:noera", ["hint_bij_het_deurtje", "hint_gele_strik"], "noera_waar_is_onze_koffer"], ["ramen", "dier:noera", ["hint_noera_weet_het", "hint_tik_op_de_gele_strik"], "noera_mag_mijn_naam"],
			["noeraa", "yarabord", ["hint_omhoog", "hint_tik_op_de_blauwe_strik"], "yara_en_mijn_naam"]]:
		var r := await _bij(h, q[0])
		gelijk([r._wacht["wat"], r._hints, r._vraag if r._vraag != "" else r._hints[-1]], [q[1], q[2], q[3]], "de hints bij " + q[0])
		var zei := []
		for i in q[2].size() + 1:
			r._op_dier("maatje")
			await beelden(2)
			zei.append(r._spreekt if r._spreekt != "" else "(stil)")
			for k in 200:
				if r._spreekt == "" and r._tussendoor.is_empty(): break
				await beelden()
		waar(zei[-1] in [q[3], "(stil)"], "%s: aan het eind de vraag nog eens: %s" % [q[0], zei])
	await _eind(h)

## Wie terugloopt naar de tuin ziet planten die wakker zijn, en geen slapende tuinman: die is mee. En daar vandaan wijst Stip het paadje.
func test_terug_naar_de_tuin() -> void:
	oor = "goed"
	var h := await _begin(0)
	await _met_de_bewaarde(h)
	for stuk: String in ["ding", "klimop", "ramen"]:
		var r := await _bij(h, stuk)
		r.wereld.tik(r.wereld.vlakken()["uitgang:tuin"].get_center())
		for i in 200:
			await beelden()
			if r.reis.plek == "tuin" and not h._wisselt: break
		await _tot_rust(h)
		gelijk([r.reis.plek, r.wereld.dier("tuinman"), r.wereld.dier("noera")], ["tuin", null, null], "%s: er is niemand" % stuk)
		waar(not r.wereld.toneel().get_children().any(func(n: Node) -> bool: return n is Kijkgat.Stuk), "%s: en niemand slaapt in de kruiwagen" % stuk)
		waar(r.borden().filter(func(o: Opschrift) -> bool: return o is LetterPlant).all(func(o: Opschrift) -> bool: return o.is_wakker(0)), "%s: de planten zijn wakker" % stuk)
		gelijk([r._wacht["wat"], r._hints[0]], ["uitgang:tuinhuis", "hint_groene_muur"], "%s: het verhaal gaat verder achter de klimop" % stuk)
	await _eind(h)

## Liet het kind in hoofdstukje 7 nog een plant groeien, naast het bloembed, dan slaapt die ook, en wordt hij bij de laatste vanzelf mee wakker. En wie 7 oversloeg heeft vier planten.
func test_nog_een_plant() -> void:
	oor = "goed"
	for q: Array in [[{}, 4], [{"los": {"wie": "alif", "lijnen": ["50,100 50,0"]}}, 5]]:
		var h := await _begin(0)
		Staat.gegevens["planten"] = q[0]
		h.speel(8)
		for i in 400:
			await beelden()
			if h.regie != null and h.regie.paneel != null and not h._wisselt: break
		var planten: Array = h.regie.borden().filter(func(o: Opschrift) -> bool: return o is LetterPlant)
		gelijk([planten.size(), planten.filter(func(o: Opschrift) -> bool: return o.is_wakker(0)).size()], [q[1], 0], "eerst slapen ze allemaal")
		for i in 3000:
			await beelden()
			if h.regie.is_af("wakker"): break
		waar(planten.all(func(o: Variant) -> bool: return is_instance_valid(o) and o.is_wakker(0)), "en nu is iedereen wakker")
		h.regie.wereld.tik(h.regie.wereld.vlakken()["ding:stok_los"].get_center())
		await beelden(3)
		waar(not (is_instance_valid(h.regie.vlak) and h.regie.vlak.stijl == "bordje"), "terwijl het verhaal iets vertelt komt er geen tekenvlak")
		await _tot_rust(h)
		h.regie.wereld.tik(h.regie.wereld.vlakken()["ding:stok_los"].get_center())
		await beelden(3)
		waar(is_instance_valid(h.regie.vlak) and h.regie.vlak.stijl == "bordje", "en zodra het wacht mag het kind er nog een laten groeien")
		await _eind(h)

## Stil blijven in de tuin: dan roepen de zusjes nog eens, van achter de klimop.
func test_de_zusjes_roepen_nog_eens() -> void:
	oor = "goed"
	var h := await _begin(0)
	await _met_de_bewaarde(h)
	var r := await _bij(h, "roepen")
	r._hint()
	await beelden(12)
	var klinkt: Array[String] = []
	r._hint()
	for i in 12:
		await beelden()
		if r._spreekt != "" and not r._spreekt in klinkt: klinkt.append(r._spreekt)
	gelijk(klinkt, ["groet:zusjes:hajjaa"], "hajjaa!")
	await _eind(h)
