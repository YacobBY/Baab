# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## De toeter (ui/toeter.gd): hij zegt wat er op zijn leitje staat. In het verhaal (kern/regie/bordwerk.gd), en als het kind er zelf mee speelt.

func _t(r: Regie) -> Toeter: return r.bordwerk()._toeter

# ------------------------------------------------------------------ wat hij zegt

## De klanken van de toeter bouwt Schrift.klank zelf. In woorden.json staan ze ook, als stukje van een woord, en daar komen ze uit arabisch.py: het moet precies hetzelfde zijn.
func test_klanken_zijn_die_van_de_woorden() -> void:
	var gezien := {}
	for id: String in Woorden.bron()["woorden"]:
		var w := Woorden.woord(id)
		if w.has("verhaal"): continue                            # de toeter is van Baab: achter een latere deur (docs/REEKS.md) staat er meer om een woord dan hij kan zeggen (اَلْ, وَالْ)
		for h: Dictionary in w["hokjes"]:
			var l: Dictionary = w["letters"][h["letters"][0]]
			var lang: bool = h["letters"].size() == 2 and w["letters"][h["letters"][1]]["wie"] != "marboeta" and l["klinker"] != "anstreepjes"      # de opgerolde Taa staat in het hokje van zijn buur, maar maakt niets lang; en de Alif achter de an-streepjes ook niet
			if l["wie"] == "hamza": continue      # het vogeltje alleen ook niet
			if Schrift.klinker(w, h["letters"][0]) == "alifje": continue      # het kleine Alifje zit nooit op de toeter
			if not str(l["zegt"]).begins_with("stuk_") or Schrift.klinker(w, h["letters"][0]) == "dubbel": continue      # met een dubbel-teken stoot hij twee keer de losse klank ("b-b!"): zie test_tekens_4.gd
			if h["tekst"] != Woorden.zo_zeg_je(h["klank"]): continue      # thie-jaab: een korte i, waar ie onder staat (test_lange_namen.gd)
			var k := Schrift.klank(l["wie"], lang, Schrift.klinker(w, h["letters"][0]))
			gezien[k["hokjes"][0]["klank"]] = true
			gelijk([k["latijn"], k["hokjes"][0]["klank"], k["letters"][0]["zegt"], Schrift.zegt_hier(k, 0)], [h["tekst"], h["klank"], l["zegt"], Schrift.zegt_hier(w, h["letters"][0])], "%s in %s" % [h["tekst"], id])
			var kaal: bool = lang and w["letters"][h["letters"][1]]["wie"] == "jaa_kaal"      # Jaa zonder lichtjes klinkt als Alif, en ziet er anders uit: op de toeter staat Alif
			if id != "ism" and not kaal: waar(k["teken"] in w["teken"], "%s staat zo in %s" % [k["teken"], w["teken"]])      # op de toeter heeft Alif vooraan altijd een vogeltje, en in ism niet
			if lang: gelijk([k["letters"][1]["zegt"], Schrift.zegt_hier(k, 1)], [w["letters"][h["letters"][1]]["zegt"], Schrift.zegt_hier(w, h["letters"][1])], "wat de letter zegt die hem lang maakt, in " + id)
			if lang and not kaal and l["vorm"] == k["letters"][0]["vorm"] and w["letters"][h["letters"][1]]["vorm"] in ["los", "eind"]: gelijk(k["letters"].map(func(q: Dictionary) -> String: return q["vorm"]), h["letters"].map(func(i: int) -> String: return w["letters"][i]["vorm"]), "dezelfde vormen als in " + id)
	var klanken := gezien.keys()
	klanken.sort()
	gelijk(klanken, ["stuk_a", "stuk_a_ajn", "stuk_ba", "stuk_baa", "stuk_ban", "stuk_bi", "stuk_bie", "stuk_boe", "stuk_boeoe", "stuk_cha", "stuk_choe", "stuk_da_dik", "stuk_daa", "stuk_dha", "stuk_dhaa", "stuk_dhaa_dik", "stuk_dhi_dik", "stuk_dhie", "stuk_die", "stuk_dja", "stuk_djaa", "stuk_dji", "stuk_doe", "stuk_fa", "stuk_fi", "stuk_fie",
		"stuk_gha", "stuk_ha", "stuk_ha_dik", "stuk_hi", "stuk_hoe", "stuk_hoeoe_dik", "stuk_i", "stuk_ja", "stuk_jaa", "stuk_ka", "stuk_ki", "stuk_la", "stuk_laa", "stuk_ma", "stuk_maa", "stuk_mi", "stuk_mie", "stuk_moe", "stuk_na", "stuk_naa", "stuk_nie", "stuk_noe", "stuk_noeoe", "stuk_oe_ajn", "stuk_qa", "stuk_qaa",
		"stuk_qi", "stuk_ra", "stuk_raa", "stuk_ran", "stuk_ri", "stuk_rie", "stuk_sa", "stuk_sa_dik", "stuk_saa", "stuk_saa_dik", "stuk_sja", "stuk_sjaa", "stuk_sjoe", "stuk_soe", "stuk_ta", "stuk_ta_dik", "stuk_taa", "stuk_thie", "stuk_thoeoe", "stuk_ti", "stuk_toe", "stuk_toeoe", "stuk_wa", "stuk_waa", "stuk_za"], "gezien: in verhaal 3 ook Alif vooraan (a en i)")
	gelijk(["ba", "baa", "na", "naa", "ra", "raa"].filter(func(k: String) -> bool: return not ResourceLoader.exists("res://stem/ar/stuk_%s.ogg" % k)), [], "van elke klank van verhaal 1 is er een stem")

func test_raa_houdt_alif_niet_vast() -> void:
	gelijk(Schrift.klank("raa", true)["letters"].map(func(l: Dictionary) -> String: return l["vorm"]), ["los", "los"], "Raa niet")
	gelijk(Schrift.klank("noen", true)["letters"].map(func(l: Dictionary) -> String: return l["vorm"]), ["begin", "eind"], "Noen wel")

## Wat hij zegt groeit uit zijn beker, met letters van een maat.
func test_wat_hij_zegt_groeit_met_letters_van_een_maat() -> void:
	var t := Toeter.new()
	t.size = Vector2(360, 470)
	boom().root.add_child(t)
	t.zet("raa")
	await beelden(2)
	var was := maten_van_letters()
	t.stoot("ra", false)
	t.set_process(false)
	for i in 30:
		t._stoot = t._duur * (1.0 - i / 30.0)
		t._hoorn.queue_redraw()
		await beelden()
	waar(maten_van_letters() - was <= 1, "hoogstens een maat erbij: %d" % (maten_van_letters() - was))
	t.free()

# ------------------------------------------------------------------ in het verhaal

## Hoofdstukje 4, stap 3: Raa zonder streepje is lucht. Het kind zet het streepje, en hij stoot kort; met Alif achter Noen lang.
func test_de_toeter_in_het_verhaal() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(360, 780), Vector2i(540, 720)]:
		var r := await _toneel(maat)
		r.toeter("raa")
		var t := _t(r)
		gelijk([t.vlak.bord.woord, t.vlak.bord.stand()["standen"]], ["ra", ["kaal"]], "Raa, nog zonder streepje")
		waar(Rect2(Vector2.ZERO, Vector2(maat.x, r.paneel.position.y + 1.0)).encloses(t.get_global_rect()), "hij past boven de balk: %s" % t.get_global_rect())
		waar(Rect2(Vector2.ZERO, t.size).grow(6.0).encloses(t.hoorn_vlak()) and t.hoorn_vlak().end.y <= t.vlak.position.y + 14.0, "de hoorn staat boven het leitje: %s, %s" % [t.hoorn_vlak(), t.vlak.position])
		waar(t.vlak.size.y > 290.0, "en het leitje is groot genoeg: %s" % t.vlak.size)
		await r.toeter_pfff()
		waar(t._lucht > 0.0, "lucht")
		gelijk(await _kind(r, r.toeter_streepje.bind("gleuf", ["hij_mist_zijn_streepje"])), true, "het streepje")
		gelijk([t.vlak.bord.stand()["standen"], t._zegt, t._duur, r.vlak], [["goud"], "ra", Toeter.KORT, null], "kort")
		r.toeter("noen", true)
		gelijk([t == _t(r), t.vlak.bord.woord, t.vlak.bord.stand()["standen"]], [true, "naa", ["kaal", "goud"]], "dezelfde toeter, iets anders op het leitje")
		await _kind(r, r.toeter_streepje.bind("pijlen"))
		gelijk([t._zegt, t._duur], ["naa", Toeter.LANG], "lang")
		gelijk(_gezegd.filter(func(z: String) -> bool: return z.begins_with("stuk_")), ["stuk_ra", "stuk_naa"], "met de stem erbij")
		gelijk([Staat.gegevens["geschreven"]["streepje"]["gleuf"], Staat.gegevens["geschreven"]["streepje"]["pijlen"]], [1, 1], "onthouden")
		r.toeter_weg()
		await beelden(2)
		gelijk([_t(r), r.leg_anders.is_valid(), r.les()], [null, false, false], "en weer weg")
		await _weg()

## Een kneep in de bal: hij zegt nog eens wat er staat. Zonder streepje is dat lucht, en is er alleen nog plaats voor Alif, dan is het nog kort.
func test_een_kneep_in_de_bal() -> void:
	var r := await _toneel()
	r.toeter("noen", true)
	var t := _t(r)
	var knijp := func(standen: Array) -> Array:
		t.zet("noen", true, standen)
		t._lucht = 0.0
		t._stoot = 0.0
		t._zegt = ""
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = true
		e.position = t.hoorn_vlak().position + (Toeter.BAL + Vector2(10, 0)) * t._maat()
		t._gui_input(e)
		return [t._zegt, t._lucht > 0.0]
	gelijk(knijp.call(["kaal", "goud"]), ["", true], "zonder streepje komt er lucht")
	for geval: Array in [[["goud", "weg"], "na"], [["goud", "goud"], "naa"]]:
		await r.tot(func() -> bool: return r._spreekt == "")
		gelijk(knijp.call(geval[0]), [geval[1], false], "en anders zegt hij wat er staat")
	await _weg()

## Klinkt er een stem bij, dan begint de hoorn pas op de klinker: de r van "ra!" hoor je eerst alleen. Zonder opname klinkt hij meteen.
func test_de_hoorn_begint_op_de_klinker() -> void:
	var r := await _toneel()
	r.toeter("raa")
	var t := _t(r)
	var klonk: Array[String] = []
	var hoor := func(naam: String, _db: float) -> void: klonk.append(naam)
	Geluid.begint.connect(hoor)
	t.set_process(false)
	t.stoot("ra", false, 6.0, Geluid.KLINKER_S)
	t._process(Geluid.KLINKER_S * 0.6)
	gelijk([klonk, t._stoot > 0.0], [[], true], "hij beweegt al, en is nog stil")
	t._process(Geluid.KLINKER_S * 0.6)
	gelijk(klonk, ["toeter_kort"], "op de klinker")
	t._process(1.0)
	t.stoot("naa", true)
	gelijk(klonk, ["toeter_kort", "toeter_lang"], "zonder stem meteen, en geen twee keer")
	t.vlak.bord.zet_letter(0, "goud")
	r.bordwerk()._stoot()
	waar(t._straks.size() == 3 and t._straks[0] > 0.05, "in het verhaal klinkt er een stem bij: %s" % [t._straks])
	Geluid.begint.disconnect(hoor)
	t.set_process(true)
	await _weg()

## 's Nachts toetert hij zacht, want er slaapt iemand: de hoorn veel zachter, en de stem zo dat je hem nog verstaat.
func test_zacht_in_de_nacht() -> void:
	var hard := {}
	for nacht: bool in [false, true]:
		var r := await _toneel()
		r.avond = nacht
		r.toeter("raa")
		var t := _t(r)
		t.vlak.bord.zet_letter(0, "goud")
		var klonk := {}
		var hoor := func(naam: String, db: float) -> void: klonk[naam] = db
		Geluid.begint.connect(hoor)
		Hoofd.rust = false                                   # in de rust-stand klinkt er geen stem
		r.bordwerk()._stoot()
		t._process(1.0)
		t.pfff()
		Hoofd.rust = true
		Geluid.begint.disconnect(hoor)
		for k: String in ["toeter_kort", "stem/ar/stuk_ra", "toeter_pfff"]: waar(klonk.has(k), "%s klinkt: %s" % [k, klonk])
		hard[nacht] = klonk
		await _weg()
	var scheelt := func(k: String) -> float: return hard[false].get(k, 0.0) - hard[true].get(k, 0.0)
	waar(scheelt.call("toeter_kort") >= 6.0 and scheelt.call("toeter_pfff") >= 6.0, "de hoorn is 's nachts veel zachter: %s" % hard)
	waar(scheelt.call("stem/ar/stuk_ra") >= 3.0 and scheelt.call("stem/ar/stuk_ra") <= 8.0, "en de stem wat zachter: %s" % hard)

## Het kind zegt niet wie er op het leitje staat, en schrijft hem dan. Zolang maakt de toeter plaats: het tekenvlak ligt eronder, en de letter die het naschrijft is helemaal te zien.
func test_wie_staat_erop() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(360, 780), Vector2i(480, 640), Vector2i(540, 720)]:
		var r := await _toneel(maat)
		r.toeter("raa")
		var t := _t(r)
		var was := t.get_global_rect()
		var zag := [false]
		await _kind(r, r.roepen.bind("raa", t.vlak), func(_r: Regie, v: TekenVlak) -> bool:
			if zag[0]: return false
			zag[0] = true
			var leitje := t.vlak.get_global_rect()
			var letter := t.vlak.bord.get_global_transform() * t.vlak.bord.vlak_van(0)
			waar(not leitje.intersects(v.get_global_rect()), "het tekenvlak ligt niet over het leitje op %s: %s, %s" % [maat, leitje, v.get_global_rect()])
			waar(leitje.encloses(letter) and letter.size.y > 48.0, "en Raa staat er helemaal op: %s in %s" % [letter, leitje])
			waar(t.hoorn_vlak().end.y <= t.vlak.position.y + 14.0, "met de hoorn erboven")
			return false)
		waar(zag[0], "het kind schreef hem")
		gelijk(t.get_global_rect(), was, "daarna is de toeter weer zo groot als hij was")
		await _weg()

## Schuift het toestel, dan ligt de toeter er weer goed.
func test_draaien() -> void:
	var r := await _toneel(Vector2i(540, 720))
	r.toeter("noen", true)
	_vp.size = Vector2i(480, 640)
	await beelden(3)
	waar(Rect2(0, 0, 480, r.paneel.position.y + 1.0).encloses(_t(r).get_global_rect()), "%s" % _t(r).get_global_rect())
	var s := Rect2(Vector2.ZERO, _t(r).vlak.bord.size)
	for i in 2: waar(s.encloses(_t(r).vlak.bord.vlak_van(i)), "letter %d ligt nog op het leitje" % i)
	await _weg()

# ------------------------------------------------------------------ zelf spelen

## Wacht tot het leitje hierop wacht.
func _wil(r: Regie, teken: String) -> bool:
	for i in 600:
		await beelden()
		var v := r.vlak
		if v != null and is_instance_valid(v) and v._fase == "schrijft" and v._lijnen.is_empty() and v.teken == teken: return true
	fout("het leitje wacht niet op %s maar op %s" % [teken, r.vlak.teken if r.vlak != null else "niets"])
	return false

func _teken(v: TekenVlak, t: String, midden: Vector2, maat: float) -> void:
	var zet := Transform2D(0.0, Vector2.ONE * maat, 0.0, midden - Schrijver.kader(Schrijver.romp(t)).get_center() * maat)
	for l: PackedVector2Array in Schrijver.romp(t) + Array(Schrijver.puntjes(t)).map(func(p: Vector2) -> PackedVector2Array: return PackedVector2Array([p])):
		_pen_neer(v, zet * l[0])
		for p in l: _pen_naar(v, zet * p)
		_pen_op(v)

## Een leeg leitje. Het kind schrijft Noen, zet het streepje, en hoort na; schrijft het Alif erachter, dan naa. Dan een nieuwe letter; en in plaats van een streepje nog een andere.
func test_vrij_spelen() -> void:
	var r := await _toneel()
	r._zet_wacht("tik", "paal")
	r.toeter_vrij()
	var t := _t(r)
	var zei := []
	Geluid.stem_klaar.connect(func(id: String) -> void: if id.begins_with("ar/stuk_"): zei.append(id.trim_prefix("ar/stuk_")))
	if await _wil(r, "baa_los"):
		var v := t.vlak
		gelijk([v.bord, v.rustig, r.les()], [null, true, true], "een leeg leitje")
		_teken(v, "noen_los", v.size * 0.5, 1.4)
		if await _wil(r, "streepje_boven"):
			gelijk(v.bord.woord, "na", "Noen, zonder streepje")
			var k := v._letter_onder()
			_pen_neer(v, Vector2(k.get_center().x + 24, k.position.y - 30))
			_pen_naar(v, Vector2(k.get_center().x - 24, k.position.y - 16))
			_pen_op(v)
		if await _wil(r, "alif_eind"):
			gelijk([zei, v.bord.woord, v.bord.stand()["standen"]], [["na"], "naa", ["goud", "weg"]], "na! En er is plaats gemaakt voor Alif")
			var q := v.bord.vlak_van(1)
			_teken(v, "alif_los", v.bord.position + q.get_center(), q.size.y / 170.0)
		if await _wil(r, "baa_los"):
			gelijk([zei, v.bord], [["na", "naa"], null], "naa! En dan is het leitje weer leeg")
			_teken(v, "raa_los", v.size * 0.5, 1.5)
		if await _wil(r, "streepje_boven"):
			gelijk(v.bord.woord, "ra", "Raa")
			_teken(v, "baa_los", v.size * Vector2(0.5, 0.55), 1.4)
			for i in 3000: if v.bord == null or v.bord.woord == "ra": await beelden()
		gelijk([v.bord.woord if v.bord != null else "niets", v.teken], ["ba", "streepje_boven"], "een nieuwe letter in plaats van een streepje mag ook")
	gelijk(r._wacht, {"soort": "tik", "wat": "paal"}, "het verhaal wacht intussen nog op hetzelfde")
	t.klaar.emit()
	await beelden(3)
	gelijk([_t(r), r.vlak, r.leg_anders.is_valid(), r.bordwerk()._speelt], [null, null, false, false], "een tik op het vinkje, en hij is weg")
	await _weg()

## Wacht het verhaal nog nergens op (het script zelf wacht tot het kind is uitgespeeld), dan zegt de regie dat het kind schrijft: er is iemand bezig.
func test_het_verhaal_wacht_op_het_spelen() -> void:
	var r := await _toneel()
	var klaar := [false]
	var doe := func() -> void:
		await r.toeter_vrij()
		klaar[0] = true
	doe.call()
	if await _wil(r, "baa_los"):
		gelijk([r._wacht, klaar[0]], [{"soort": "schrijf", "wat": "baa"}, false], "het speelt nog")
		_t(r).klaar.emit()
		await beelden(3)
		gelijk([r._wacht["soort"], klaar[0]], ["", true], "klaar, en het verhaal gaat verder")
	await _weg()

## Loopt het kind naar een andere plek terwijl het nog speelde, dan gaat de toeter niet mee. En komt hij later weer, dan is het een nieuwe.
func test_weglopen_van_de_toeter() -> void:
	var r := await _toneel()
	r.toeter_vrij()
	if await _wil(r, "baa_los"):
		for i in 60: if r._spreekt != "" or not r._tussendoor.is_empty(): await beelden()      # Stip zegt eerst wat hij doet; een kaal scherm heeft geen dieren die praten
		var w := r.wereld
		r.wereld = Scherm.new()
		await beelden(4)
		gelijk([_t(r), r.toeter_in_beeld(), r.bordwerk()._speelt, r.vlak], [null, null, false, null], "weg")
		r.wereld.free()
		r.wereld = w
	r.toeter("raa")
	var eerst := r.toeter_in_beeld()
	waar(eerst != null, "hij is er weer")
	eerst.hide()                                             # opgeruimd, maar nog niet weg
	r.toeter("noen")
	waar(r.toeter_in_beeld() != null and r.toeter_in_beeld() != eerst, "en dan komt er een nieuwe")
	eerst.free()
	await _weg()

## Op het lege leitje schrijft het kind Taa: die komt later. En dan Alif: die kent het, maar hij toetert niet. Allebei komen ze even kijken, en het leitje is weer leeg.
func test_een_andere_letter_op_het_leitje() -> void:
	var r := await _toneel()
	r.toeter_vrij()
	var v := _t(r).vlak
	for q: Array in [["taa_los", "die_komt_later"], ["alif_los", "hoi_alif_kijken"]]:
		if not await _wil(r, "baa_los"): break
		_gezegd.clear()
		_teken(v, q[0], v.size * 0.5, 1.4)
		for i in 400:
			if r._spreekt != "" and not r._spreekt in _gezegd: _gezegd.append(r._spreekt)
			if q[1] in _gezegd and r._spreekt == "": break
			await beelden()
		gelijk(_gezegd.slice(-2), ["naam_" + str(q[0]).get_slice("_", 0), q[1]], "%s" % [_gezegd])
		gelijk([v.bord, v._lijnen], [null, []], "het leitje is weer leeg")
	await _weg()

## Het kind tikte op de toeter, en doet er dan niets mee. Niet elk kind snapt het vinkje: na een tijdje gaat hij vanzelf weg, en helpt Stip weer. Wie in de bal knijpt of schrijft speelt nog.
func test_wie_niets_doet_met_de_toeter() -> void:
	var r := await _toneel()
	r._zet_wacht("tik", "paal")
	r.toeter_vrij()
	var tellen := func(s: float) -> void:
		while s > 0.0:
			await beelden()
			s -= r.get_process_delta_time()
	if await _wil(r, "baa_los"):
		Engine.time_scale = 12.0
		for i in 3:
			await tellen.call(Bordwerk.UITGESPEELD_S * 0.7)
			waar(is_instance_valid(_t(r)), "wie af en toe in de bal knijpt speelt nog (%d)" % i)
			if i < 2: r.bordwerk()._knijp()
		await tellen.call(Bordwerk.UITGESPEELD_S * 0.5)
		gelijk([_t(r), r.vlak, r.bordwerk()._speelt], [null, null, false], "maar doet het niets meer, dan gaat hij weg")
		r._stil = 3.0
		await beelden(3)
		waar(r._stil >= 3.0, "en loopt de klok van de hints weer")
		Engine.time_scale = 1.0
	await _weg()

## Een leeg leitje zegt een kind niets. De eerste keer zegt Stip erbij wat de toeter doet, en daarna weet het kind het.
func test_stip_zegt_een_keer_wat_je_ermee_kunt() -> void:
	var r := await _toneel()
	r._zet_wacht("tik", "paal")
	var gezegd := []
	Geluid.stem_klaar.connect(func(id: String) -> void: if id.begins_with("nl/"): gezegd.append(id))
	for i in 2:
		r.toeter_vrij()
		if not await _wil(r, "baa_los"): break
		await beelden(6)
		_t(r).klaar.emit()
		await beelden(6)
	gelijk(gezegd, ["nl/de_toeter_zegt"], "een keer")
	await _weg()

## Het verhaal ruimt op wat er op het glas ligt terwijl het kind nog speelt. Dan gaat de toeter helemaal weg, en niet alleen zijn leitje. Straks mag het kind weer, en blijft het stil,
## dan helpt Stip gewoon.
func test_opruimen_terwijl_het_kind_speelt() -> void:
	var r := await _toneel()
	r._zet_wacht("tik", "paal")
	for weg: Callable in [r._ruim_op, r.sluit_vlak]:
		r.toeter_vrij()
		if not await _wil(r, "baa_los"): break
		weg.call()
		await beelden(4)
		gelijk([_t(r), r.vlak, r.bordwerk()._speelt], [null, null, false], "hij is weg, en het spelen is klaar")
		r._leg()                                             # het toestel draait: er is geen toeter meer om goed te leggen
		r._stil = 3.0
		await beelden(3)
		waar(r._stil >= 3.0, "de klok van de hints loopt weer: %.2f" % r._stil)
	await _weg()

## Kent het kind nog geen letters, dan valt er niets te spelen. En stoppen midden in het spel laat niets achter.
func test_vrij_spelen_stopt_netjes() -> void:
	var r := await _toneel()
	Staat.gegevens["thuis"] = ["alif"]
	await r.toeter_vrij()
	gelijk(_t(r), null, "met alleen Alif blijft hij dicht")
	Staat.gegevens["thuis"] = ["baa", "alif"]
	r.toeter_vrij()
	await _wil(r, "baa_los")
	Hoofd.nu.stop_verhaal()
	await beelden(4)
	gelijk(r.bordwerk()._speelt, false, "gestopt")
	ruim_op()
