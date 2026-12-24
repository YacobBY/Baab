# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## Een bord dat half klaar is (kern/regie/bordwerk.gd, "wie"): per letter schrijft het kind hem, springt hij van de tas, stond hij er al, of mist alleen zijn klinkerteken nog. En letters op een
## bord in de plek die op hun klinkerteken wachten, of een voor een wakker worden. In de rust-stand, dus zonder wachten.

const LETTERS := ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa"]

func _verhaal_2(maat := Vector2i(360, 640)) -> Regie:
	var r := await _toneel(maat)
	Staat.nu = 9
	Staat.gegevens["thuis"] = LETTERS.duplicate()
	r.paneel.leg()
	return r

## Wat het vlak achter elkaar vroeg.
func _vragen(uit: Array) -> Callable: return func(_r: Regie, v: TekenVlak) -> bool:
	if v._fase == "schrijft" and (uit.is_empty() or uit[-1] != v.teken): uit.append(v.teken)
	return false

func _klank() -> Array: return _gezegd.filter(func(z: String) -> bool: return z.begins_with("klank_") or z.begins_with("stuk_") or z.begins_with("naam_"))

# ------------------------------------------------------------------ per letter wie hem zet

## De tuindeur: Taa springt van de tas, met zijn krul, en het kind doet de rest. Waaw maakt lang: dan zegt het bord het hele stukje.
func test_de_tuindeur() -> void:
	var r := await _verhaal_2()
	var vragen := []
	var na := []
	var af: Variant = await _kind(r, r.schrijf_bord.bind("toet", {"wie": ["tas", "kind", "kind"], "hulp": "pijlen", "zinnen": [[], ["waaw_geen_hand"], []], "na": func(i: int) -> void: na.append(i)}), _vragen(vragen))
	gelijk([af, vragen, na], [true, ["waaw_eind", "taa_los"], [0, 1, 2]], "het kind schrijft er twee")
	gelijk(_klank(), ["stuk_toe", "stuk_toeoe", "klank_taa"], "kort, lang, en de laatste")
	gelijk([r.bord.stand()["standen"], r.vlak, r.bord.scale], [["goud", "goud", "goud"], null, Vector2.ONE], "het bord is af, en hangt er weer groot")
	waar("stip_stip" in _gezegd and not "stip" in _gezegd, "twee lichtjes: %s" % [_gezegd])
	waar("waaw_geen_hand" in _gezegd, "en de zin van de tweede letter klinkt")
	gelijk(r.bord._thee.keys(), [1], "Waaw drinkt thee")
	gelijk([Staat.trede("waaw"), Staat.trede("krul")], [1, 0], "wat het kind schreef telt, en wat van de tas kwam niet")
	await _weg()

## Bij Noera springen Raa en Alif samen, en dan klinkt het hele stukje. Bij de boom komen er twee stukjes bij, en die klinken na elkaar.
func test_er_springen_er_twee_samen() -> void:
	for q: Array in [["noeraa", ["kind", "kind", "tas", "tas"], ["noen_begin", "krul_boven", "waaw_eind"], ["stuk_noe", "stuk_noeoe", "stuk_raa"], [1, 2, 3]], ["toet", ["kind", "tas", "tas"], ["taa_begin", "krul_boven"], ["stuk_toe", "stuk_toeoe", "klank_taa"], [1]]]:
		var r := await _verhaal_2()
		var vragen := []
		var af: Variant = await _kind(r, r.schrijf_bord.bind(q[0], {"wie": q[1], "hulp": "hoofd", "streepje": "hoofd"}), _vragen(vragen))
		gelijk([af, vragen, _klank()], [true, q[2], q[3]], str(q[0]))
		gelijk(r.bord._thee.keys(), q[4], "wie er thee drinkt in " + str(q[0]))
		waar(r.bord.stand()["standen"].all(func(s: String) -> bool: return s == "goud"), "en het bord is af")
		await _weg()

## Yara: het eind staat er al. Taa zit zolang op de rand te kijken, smal, en gaat weg als het bord af is.
func test_het_eind_staat_er_al_en_iemand_kijkt() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(540, 720)]:
		var r := await _verhaal_2(maat)
		var vragen := []
		var begin := []
		var zat := []
		var af: Variant = await _kind(r, r.schrijf_bord.bind("jaaraa", {"wie": ["kind", "kind", "er", "er"], "hulp": ["pijlen", "hoofd"], "streepje": "hoofd", "erbij": "taa"}), func(r_: Regie, v: TekenVlak) -> bool:
			if v._fase == "schrijft" and begin.is_empty(): begin.append_array(v.bord.stand()["standen"])
			var hij: Variant = r_.bordwerk()._erbij
			if hij != null and zat.is_empty():
				var om := Rect2(hij.position + hij.ruimte().position, hij.ruimte().size)
				zat.append([hij.letter, hij.vlak().size.x < 0.7 * LetterFiguur.maak("taa", 44.0).vlak().size.x, Rect2(Vector2.ZERO, maat).encloses(om), absf(hij.position.y + hij.vlak().end.y - r_.vlak.position.y) < 14.0, not (r_.bord.get_global_transform() * Rect2(Vector2.ZERO, r_.bord.size)).intersects(om.grow(-3.0))])
			return _vragen(vragen).call(r_, v))
		gelijk([af, vragen], [true, ["jaa_begin", "streepje_boven", "alif_eind"]], "Jaa met zijn a-streepje, en Alif")
		gelijk(begin, ["weg", "dof", "goud", "goud"], "Raa en de laatste Alif stonden er al")
		gelijk(zat, [["taa", true, true, true, true]], "op %s zit Taa smal op de rand, helemaal in beeld, en niet voor het kleine bord" % maat)
		gelijk(_klank(), ["stuk_ja", "stuk_jaa"], "ja, en met Alif jaa")
		gelijk(r.bordwerk()._erbij, null, "en hij is weer weg")
		await _weg()

## Zet het kind bij Yara de twee lichtjes boven, dan is dat Taa, en die zit er al. Hij springt op en zegt hallo, er komt geen tweede Taa, en het bord wacht nog op Jaa.
func test_wie_er_al_zit_zegt_hallo() -> void:
	var r := await _verhaal_2()
	var deed := [0]
	var figuren := [0]
	var af: Variant = await _kind(r, r.schrijf_bord.bind("jaaraa", {"wie": ["kind", "kind", "er", "er"], "hulp": "pijlen", "erbij": "taa"}), func(r_: Regie, v: TekenVlak) -> bool:
		figuren[0] = maxi(figuren[0], r_._boven.get_children().filter(func(n: Node) -> bool: return n is LetterFiguur and not n.is_queued_for_deletion()).size())
		if deed[0] > 0 or v.teken != "jaa_begin" or v._fase != "schrijft" or r_._spreekt != "": return deed[0] > 0 and not "bord_wacht_op_jaa" in _gezegd
		deed[0] = 1
		for l: PackedVector2Array in Schrijver.romp("taa_begin") + Array(Schrijver.puntjes("taa_begin")).map(func(p: Vector2) -> PackedVector2Array: return PackedVector2Array([p])):
			_pen_neer(v, v._op_vlak() * l[0])
			for p in l: _pen_naar(v, v._op_vlak() * p)
			_pen_op(v)
		return true)
	gelijk(af, true, "en het komt er")
	var na := _gezegd.slice(_gezegd.find("naam_taa"))
	gelijk([na.slice(0, 3), figuren[0]], [["naam_taa", "hoi_taa_kijken", "bord_wacht_op_jaa"], 1], "%s" % [_gezegd])
	await _weg()

## De brievenbus: alles staat er, op een i-streepje na. Dan klinkt het hele stukje.
func test_alleen_het_klinkerteken() -> void:
	var r := await _verhaal_2()
	var vragen := []
	var af: Variant = await _kind(r, r.schrijf_bord.bind("baried", {"wie": ["er", "teken", "er", "er"], "streepje": "pijlen", "zinnen": [[], ["er_mist_nog_een_streepje"]]}), _vragen(vragen))
	gelijk([af, vragen, _klank()], [true, ["istreepje_onder"], ["stuk_rie"]], "een i-streepje, en dan rie")
	waar("er_mist_nog_een_streepje" in _gezegd, "de zin die erbij hoort: %s" % [_gezegd])
	gelijk([Staat.gegevens["geschreven"]["istreepje"]["pijlen"], Staat.gegevens["geschreven"].has("raa")], [1, false], "alleen dat telt")
	await _weg()

## Wie halverwege wegging gaat verder: ook wat van de tas moest komen staat er dan al. En is alles er al, dan komt het bord alleen in beeld.
func test_verder_waar_het_kind_was() -> void:
	for q: Array in [[1, ["waaw_eind", "taa_los"]], [2, ["taa_los"]], [3, []]]:
		var r := await _verhaal_2()
		var vragen := []
		var af: Variant = await _kind(r, r.schrijf_bord.bind("toet", {"wie": ["tas", "kind", "kind"], "hulp": "pijlen", "al": q[0]}), _vragen(vragen))
		gelijk([af, vragen, r.bord.stand()["standen"]], [true, q[1], ["goud", "goud", "goud"]], "er staan er al %d" % q[0])
		await _weg()

## Gaat het kind weg terwijl er iemand van de tas springt, of net als een letter klaar is, dan houdt alles op. Het scherm is dan meteen weg, met het vlak en het bord erbij, en het verhaal
## loopt nog even leeg: dat mag nergens aan een ding komen dat er niet meer is (dat is een motorfout, en die maakt deze proef rood).
func test_weg_terwijl_er_iemand_springt() -> void:
	for hoe: Dictionary in [{"wie": ["tas", "tas", "tas", "tas"]}, {"wie": ["kind", "kind", "tas", "tas"], "hulp": "hoofd", "streepje": "hoofd"}, {"wie": ["kind", "teken", "er", "er"], "hulp": "hoofd"}]:
		for tel: int in 14:
			var r := await _verhaal_2()
			Hoofd.rust = false
			Engine.time_scale = 8.0
			var uit := []
			var doe := func() -> void: uit.append(await r.schrijf_bord("noeraa", hoe))
			doe.call()
			var tot := Time.get_ticks_msec() + 15 + tel * 55
			while Time.get_ticks_msec() < tot and uit.is_empty():
				if r.vlak != null and is_instance_valid(r.vlak) and r._wacht["soort"] == "schrijf": _schrijf(r.vlak)
				await beelden()
			var klaar := not uit.is_empty()
			Hoofd.nu.stop_verhaal()
			for n: Node in r._boven.get_children(): n.free()
			await beelden(3)
			if not klaar and hoe["wie"][1] != "teken": gelijk(uit, [false], "%s, weg na tel %d: het bord weet dat het niet af is" % [hoe["wie"], tel])      # zette het vlak net zelf een klinkerteken, dan hoort het verhaal er niets meer van
			Engine.time_scale = 1.0
			Hoofd.rust = true
			ruim_op()

## Met de kwast op leeg hout, en met pijlen: van een letter die er nog niet staat is er dan ook geen gat.
func test_schilderen_met_pijlen() -> void:
	var r := await _verhaal_2()
	var af: Variant = await _kind(r, r.schrijf_bord.bind("banaat", {"hulp": ["pijlen", "pijlen", "hoofd", "hoofd"], "streepje": "hoofd", "kwast": "geel", "eigen": "bankje", "plaatje": "meisjes"}))
	gelijk([af, EigenBord.is_er("bankje"), EigenBord.woord("bankje")], [true, true, "banaat"], "vier letters in je eigen kleur")
	gelijk(_klank(), ["stuk_ba", "stuk_na", "stuk_naa", "klank_taa"], "ba, na, naa, t")
	await _weg()

## Met acht letters is de balk hoger, en hangt het bord dat het kind zelf maakt klein bovenin. Het plaatje van licht ernaast past dan nog: niet over de rand, en niet over het tekenvlak.
func test_het_plaatje_past_met_acht_letters() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		var r := await _verhaal_2(maat)
		Staat.gegevens["tas"] = ["kwast", "briefje", "koffer"]
		r.paneel.leg()
		var gezien := []
		await _kind(r, r.schrijf_bord.bind("banaat", {"hulp": "hoofd", "streepje": "hoofd", "kwast": "geel", "eigen": "bankje", "plaatje": "slagtand"}), func(r_: Regie, v: TekenVlak) -> bool:
			var s: Variant = r_.bordwerk()._erbij
			if gezien.is_empty() and s is Sprite2D:
				var hij := Rect2(s.position - s.texture.get_size() * s.scale * 0.5, s.texture.get_size() * s.scale)
				var bord := r_.bord.get_global_transform() * Rect2(Vector2.ZERO, r_.bord.size)
				gezien.append(Rect2(Vector2.ZERO, Vector2(maat.x, v.position.y)).encloses(hij) and hij.position.x >= bord.end.x - 6.0 and hij.size.x >= 48.0)
				if not gezien[0]: fout("op %s staat het plaatje op %s, het vlak begint op %.0f, en het bord hangt op %s" % [maat, hij, v.position.y, bord])
			return false)
		gelijk(gezien, [true], "op %s" % maat)
		await _weg()

## Kent het kind de letters en het klinkerteken, dan is het hokje klein of leeg. De krul telt daarbij zelf mee: wie alleen het a-streepje kent leest hem nog.
func test_de_hokjes_kijken_naar_hun_eigen_teken() -> void:
	var r := await _verhaal_2()
	var sterkte := func(woord: String) -> Array:
		r.toon_bord(woord, ["goud", "goud", "goud", "goud"])
		var uit: Array = r.bord._hokjes.map(func(q: Variant) -> float: return q.sterkte)
		r.sluit_bord()
		return uit
	for l: String in LETTERS: Staat.schreef(l, "pijlen")
	for i in 2: Staat.schreef("streepje", "pijlen")
	gelijk([sterkte.call("toet"), sterkte.call("daar"), sterkte.call("baried")], [[1.0, 0.5], [0.5, 0.5], [0.5, 1.0, 0.5]], "de krul en het i-streepje zijn nog nieuw")
	for i in 2: Staat.schreef("krul", "hoofd")
	gelijk([sterkte.call("toet"), sterkte.call("baried")], [[0.5, 0.5], [0.5, 1.0, 0.5]], "nu kent het kind de krul ook")
	for i in 2: Staat.schreef("istreepje", "pijlen")
	gelijk(sterkte.call("baried"), [0.5, 0.5, 0.5], "en het i-streepje")
	await _weg()

## Een glas thee staat nooit voor een letter, een klinkerteken of een lichtje: niet op het bord dat er hangt, en niet op dat onder de hand.
func test_geen_glas_voor_een_letter() -> void:
	await hoofd()
	for w: String in ["toet", "banaat", "nabaat", "daar", "noeraa", "jad", "jaaraa", "baried", "noer"]: for maat: Vector2 in [Vector2(344, 216), Vector2(344, 190), Vector2(460, 280)]: for groot: bool in [false, true]:
		var b: Bord = TekenBord.new() if groot else Bord.new()
		_vp.add_child(b)
		b.size = Vector2(maat.x - 24.0, 330.0) if groot else maat
		b.zet(w, ["goud", "goud", "goud", "goud"])
		var ls: Array = Woorden.woord(w)["letters"]
		for i in ls.size():
			if Schrijver.bron().has(str(ls[i]["wie"]) + "_begin"): continue
			var glas := Rect2((b as TekenBord)._glas_plek(i) if groot else b._thee_plek(i), Vector2(13, 16) * (2.0 if groot else 1.0))
			if groot and glas.position.y <= TekenBord.RAND_THEE: continue      # daar valt de letter zelf ook buiten beeld
			for k in ls.size():
				if k == i: continue
				for s in b.schrift().strepen(k, b._maat) + b.schrift().strepen(k, b._maat, "tekens"):
					if glas.intersects(Rect2(Vector2(s.position) + b._nul, s.size)):
						fout("%s op %s, groot %s: het glas van letter %d staat voor letter %d" % [w, maat, groot, i, k])
						break
		b.free()
	ruim_op()

# ------------------------------------------------------------------ op een bord in de plek

## Letters die al wakker zijn mag je ook met hun nummer zeggen. Wie op zijn klinkerteken wacht wordt goud zonder, en met r.wakker() heeft hij het.
func test_een_letter_wacht_op_zijn_teken() -> void:
	var r := await _verhaal_2()
	r.opschrift("poort", "jaaraa", [2, 3])
	var o: Opschrift = r.borden()[0]
	gelijk(o.standen, ["dof", "dof", "goud", "goud"], "op hun plek, en niet op hun letter: er staan twee Alifs")
	r.opschrift("poort", "baried", [], [1])
	o = r._opschriften["poort"]
	await r.maak_wakker("raa")
	gelijk([o.standen, o.is_wakker(1), o.is_wakker()], [["dof", "kaal", "dof", "dof"], true, false], "Raa is goud, zonder zijn i-streepje")
	await r.wek_op("poort", [0, 3])
	gelijk(o.standen, ["goud", "kaal", "dof", "goud"], "alleen deze twee, van dit bord")
	r.wakker("poort")
	gelijk(o.standen, ["goud", "goud", "goud", "goud"], "en nu heeft Raa het ook")
	var zonder := Opschrift._beeld("baried", 34, 24, 0.0, ["goud", "kaal", "goud", "goud"])
	var met := Opschrift._beeld("baried", 34, 24, 0.0, ["goud", "goud", "goud", "goud"])
	waar(zonder != met, "en dat zie je")
	await _weg()

## In het echt, met de lichtjes die van de toren komen: r.wek_op is pas klaar als de letters goud zijn, en gaat het kind intussen weg, dan ook.
func test_wek_op_in_het_echt() -> void:
	var r := await _verhaal_2()
	r.opschrift("poort", "banaat", ["baa", "noen", "alif"])
	Hoofd.rust = false
	Engine.time_scale = 6.0
	await r.wek_op("poort", [3])
	gelijk(r.borden()[0].standen, ["goud", "goud", "goud", "goud"], "de laatste is er nu ook")
	r.opschrift("poort", "banaat")
	var klaar := [false]
	var doe := func() -> void:
		await r.wek_op("poort", [0, 1, 2, 3])
		klaar[0] = true
	doe.call()
	await beelden(3)
	r.stop()
	await beelden(4)
	waar(klaar[0], "gestopt")
	Engine.time_scale = 1.0
	Hoofd.rust = true
	ruim_op()
