# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 2 in echte tijd, met een echte vinger: van begin tot eind, met alles wat er na elkaar klinkt.

## Wat het bord zegt als het zichzelf voorleest, en wat iemand daarna zegt.
const NAAB := ["ar/naam_noen", "ar/naam_alif", "ar/naam_baa", "ar/stuk_naa", "ar/klank_baa", "ar/woord_naab"]

const KIJKT := 25.0                    ## tellen: langer kijkt het kind nergens achter elkaar alleen maar toe. Komt er een zin bij, laat het dan eerder zelf iets doen (.anders_vanzelf() in wachten.gd)

func _in_volgorde(alles: Array, wil: Array, wat: String) -> void:
	var i := 0
	for z: String in wil:
		var hier := alles.find(z, i)
		if hier < 0: return fout("%s: '%s' komt niet na '%s'. Er klonk: %s" % [wat, z, alles[maxi(0, i - 1)], alles.slice(maxi(0, i - 1), i + 14)])
		i = hier + 1

func test_van_de_kade_tot_de_deur_open_gaat() -> void:
	_met_microfoon("goed")
	await _in(2)
	var begon := tijd
	var gezien := {}
	var k := Kijkt.new()
	var kijk := func(r: Regie) -> void:                        # wat er te zien hoort te zijn terwijl iemand dit zegt
		k.van(r, tijd)
		match r._spreekt:
			"kist_met_niks": if r.bootjes.size() > 1 and is_instance_valid(r.bootjes[1]) and r.bootjes[1].lading == "krab": gezien["krab"] = not r.wereld.ding("krab")["s"].visible
			"baba_mijn_deur": gezien["raam"] = str(r.wereld.ding("raam").get("naam", "")) == "raam#open"
			"groet:nabil:aasif": if r._stap == "raam": gezien["verlegen"] = r.wereld.dier("nabil").houding == "verlegen"
			"groet:nabil:sjoekran": gezien["pet"] = r.wereld.dier("nabil").plaat == "nabil"
			"hallo_baba": gezien["deur"] = str(r.wereld.ding("deur").get("naam", "")) == "deur#open" and r.wereld.dier("baba") != null
		if r._stap == "wek" and r.borden().any(func(o: Opschrift) -> bool: return o.woord == "choebz" and o.is_wakker(1)): gezien["baa wakker"] = true
		if r._stap == "deur" and r.borden().any(func(o: Opschrift) -> bool: return o.woord == "naafidha" and o.is_wakker(0) and o.is_wakker(1)): gezien["noen wakker"] = true
	await _tot("klaar", "", kijk)
	for wat: String in ["krab", "raam", "verlegen", "baa wakker", "noen wakker", "pet", "deur"]: waar(gezien.get(wat, false), "te zien: %s" % wat)
	print("%.0f tellen, zonder nadenken en met een vlugge vinger; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [tijd - begon, k.langst, k.waar])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(tijd - begon < 300.0, "niet langer dan vijf minuten: %.0f" % (tijd - begon))
	_in_volgorde(stemmen, ["nl/nabil_kijk_wat_hier_staat"] + NAAB + ["nl/nabil_slagtand_twee", "nl/nabil_ze_bedoelen_mij", "nl/baba_mijn_deur", "nl/baba_kan_er_niet_uit", "nl/sorry_zegt_hij", "nl/nabil_maar_het_staat_er", "nl/lichtjes_al_terug"], "het bord leest zichzelf voor")
	_in_volgorde(stemmen, ["ar/klank_baa", "ar/woord_baab", "ar/woord_baab", "nl/nabil_baab_een_deur-1", "nl/nabil_niet_mij", "nl/nabil_waar_is_mijn_pet"], "het kind leest, en dan Nabil")
	_in_volgorde(zinnen, ["groet:baba:marhaban", "hallo_baba", "baba_wie_schreef_die_baa", "die_daar_is_nieuw", "baba_nieuw", "baba_mij_kennen_ze", "baba_mijn_leerling", "baba_jouw_kwast", "baba_en_verf", "groet:rana@weg:anaa_hoenaa", "baba_rana_waar"], "Baba komt naar buiten")
	var afgekapt := stemmen.filter(func(s: String) -> bool: return s.ends_with("afgekapt") and not "stip" in s and not "lichtje" in s and not "giet" in s and not "noen_schrijf" in s and not "even_smal" in s and not "hoort" in s and not "ei" in s)
	gelijk(afgekapt, [], "niemand wordt afgekapt, behalve Stip als het kind al schrijft")
	var r: Regie = h.regie
	gelijk([Staat.tas, Staat.gegevens["thuis"], r.reis.dieren["nabil"]["staplek"]], [["thee", "kwast"], ["baa", "alif", "noen"], "nabil_kruk"], "wat het kind heeft, en Nabil zit op zijn kruk")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/verder") != null, "de knoppen"):
		gelijk(Staat.gegevens["gebleven"], {}, "het is uit")
	await _eind()

## Door de poort: de pijl terug hangt midden in de opening. Zolang er iemand onderdoor loopt is hij er niet, anders valt hij over zijn gezicht. Daarna is hij er wel.
func test_geen_pijl_over_een_gezicht() -> void:
	await _in(2, H2Kind.stand("nabil", [], ["dag_nabil"]).merged({"plek": "kade"}, true))
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r.wachten.wacht_nu and not r.bezig() and not r.wereld.dier("speler").loopt(), "het verhaal wacht"):
		_vaart(2.0)
		_tik_op("uitgang:plein")
		await _wacht(func() -> bool: return is_instance_valid(r.wereld) and str(r.wereld.plek.get("id", "")) == "plein", "het plein")
		var pijl: Sprite2D = r.wereld._pijlen["kade"]
		var gezien := {"iemand": false, "pijl": 0.0}
		await _wacht(func() -> bool:
			var ervoor := ["speler", "maatje"].any(func(id: String) -> bool: return r.wereld.dier(id).vlak().has_point(pijl.get_meta("px")))
			if ervoor: gezien.merge({"iemand": true, "pijl": maxf(gezien["pijl"], pijl.modulate.a)}, true)
			return not ervoor and pijl.modulate.a > 0.9, "daarna hangt hij er weer")
		gelijk(gezien, {"iemand": true, "pijl": 0.0}, "wie binnenkomt loopt eronderdoor, en dan is hij er niet")
	await _eind()

## En dan langs de fontein: jij en Stip lopen voor haar bord langs, en verdwijnen er niet achter, ook niet achter de letters. Staan jullie stil, dan is het bord weer helemaal vrij.
func test_voor_het_bord_van_de_fontein_langs() -> void:
	await _in(2, H2Kind.stand("nabil", [], ["dag_nabil"]).merged({"plek": "kade"}, true))
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r.wachten.wacht_nu and not r.bezig() and not r.wereld.dier("speler").loopt(), "het verhaal wacht"):
		_vaart(2.0)
		_tik_op("uitgang:plein")
		await _wacht(func() -> bool: return is_instance_valid(r.wereld) and str(r.wereld.plek.get("id", "")) == "plein" and r._opschriften.has("fontein"), "het plein")
		var w: Scherm = r.wereld
		var bord: Sprite2D = w.ding("fonteinbord")["s"]
		var letters: Opschrift = r._opschriften["fontein"]
		var hoog := [bord.z_index, letters.z_index]
		var hout := Rect2(w.ding("fonteinbord")["px"] + bord.offset, bord.texture.get_size()).grow(-3.0)
		var ervoor := {"speler": 0, "maatje": 0}
		await _wacht(func() -> bool:
			for wie: String in ervoor:
				var n: Node2D = w.dier(wie)
				if not n.loopt() or not n.vlak().intersects(hout) or n.voet().y < 252.0: continue
				ervoor[wie] += 1
				if maxi(bord.z_index, letters.z_index) >= n.z_index: fout("%s loopt achter het bord langs: %s" % [wie, n.voet()])
			return r._spreekt == "nabil_de_bootjes" and not w.dier("speler").loopt() and not w.dier("maatje").loopt(), "jullie staan er")
		waar(ervoor["speler"] > 0 and ervoor["maatje"] > 0, "allebei kwamen ze erlangs: %s" % ervoor)
		await _s(0.2)
		gelijk([bord.z_index, letters.z_index], hoog, "daarna ligt het bord weer zoals het lag")
		for wie: String in ervoor: waar(w.dier(wie).kijkt in [2, 3], "%s kijkt naar de kant van Nabil: %d" % [wie, w.dier(wie).kijkt])
	await _eind()
