# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Een klinkerteken komt bij zijn letter (kern/regie/tekenkomst.gd), in echte tijd: "b", het teken zakt en ligt er, "a", "ba!" Een ding tegelijk, en wat klinkt licht op.

var r: Regie

func _toneel(maat := Vector2i(360, 640), nr := 1) -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	r = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = nr
	Staat.nu = nr
	await r.begin("kade", {"staplek": "speler"})
	Staat.gegevens["thuis"] = ["baa", "alif", "noen", "raa"] if nr < 9 else ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa"]
	r.paneel.leg()
	zinnen.clear()

func _doe(f: Callable, elke := Callable()) -> void:
	var af := [false]
	var loop := func() -> void:
		await f.call()
		af[0] = true
	loop.call()
	await _wacht(func() -> bool:
		if elke.is_valid(): elke.call()
		return af[0], "het teken staat erop")

func _vlucht() -> Tekenkomst.Vlucht:
	for n: Node in r._boven.get_children(): if n is Tekenkomst.Vlucht and not n.is_queued_for_deletion(): return n
	return null

## Wat er oplicht zolang er iets klinkt: {"klank_baa": "romp", ...}, zoals een kind het ziet.
func _licht_mee(licht: Dictionary, b: Bord) -> void:
	var op := Geluid._id.trim_prefix("ar/")
	if op == "" or op.begins_with("nl/"): return
	var ls := []
	for i in b._letters.size():
		var q := b._letters[i]
		if q.deel == "teken": ls.append("teken")
		elif q.doel > 0.0: ls.append("%d%s" % [i, " romp" if q.deel == "romp" else ""])
	if not ls.is_empty(): licht[op] = ls

## De allereerste keer, op het bord van de poort. Eerst de letter, dan zijn streepje, dan samen; nooit twee dingen tegelijk. Het hokje komt er pas bij als je "ba" hoort.
func test_het_streepje_stelt_zich_voor() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(768, 1024)]:
		await _toneel(maat)
		r.toon_bord("baab", ["kaal", "dof", "dof"])
		await _s(0.5)
		var b := r.bord
		var licht := {}
		var te_vroeg := [false]
		var langs := []
		var stil := [0.0]
		var begon := tijd
		await _doe(r.teken_stelt_zich_voor.bind(0), func() -> void:
			_licht_mee(licht, b)
			if b.toon_hokjes and not "stuk_ba" in licht: te_vroeg[0] = true
			stil[0] = maxf(stil[0], b._letters[1].vaag)
			var f := _vlucht()
			if f != null:
				langs.append(f.global_position)
				if Geluid.praat(): te_vroeg[0] = true)
		print("      %s: %.1f tellen" % [maat, tijd - begon])
		waar(tijd - begon > 9.0 and tijd - begon < 24.0, "rustig, maar niet eindeloos: %.1f tellen" % (tijd - begon))
		gelijk(zinnen, ["klank_baa", "dit_streepje_is_de_a", "b_en_a_samen_ba", "zeg_het_maar_ba", "stuk_ba"], "b, dan wat het streepje is, dan samen")
		gelijk(licht, {"klank_baa": ["0 romp"], "stuk_a": ["teken"], "stuk_ba": ["0"]}, "en wat klinkt licht op")
		waar(not te_vroeg[0], "geen hokje voor je ba hoort, en niemand praat terwijl het streepje komt")
		waar(stil[0] > 0.9, "de rest is zolang op de achtergrond")
		var hoort: Vector2 = b.plek_van_teken(0)
		waar(langs.size() > 8 and absf(langs[0].x - hoort.x) < 1.0 and langs[0].y < hoort.y - 30.0 and hoort.distance_to(langs[-1]) < 12.0, "het zakt recht naar beneden: %s, %s, %s" % [langs.slice(0, 1), langs.slice(-1), hoort])
		gelijk([b.letter_stand(0), b.tikbaar, b.toon_hokjes, b._alleen, r.adem_in_de_zin, _vlucht()], ["goud", true, true, [], 0.0, null], "en daarna is alles weer gewoon")
		await _eind()

## Dan komt Alif: eerst nog "ba" met een kort hokje, en dan "baa", waarbij het uitrekt.
func test_alif_maakt_er_baa_van() -> void:
	await _toneel()
	r.toon_bord("baab", ["goud", "goud", "dof"])
	r.bord.houd_kort(0)
	await _s(0.4)
	var b := r.bord
	var licht := {}
	var hoe := []
	await _doe(r.alif_maakt_lang.bind(1), func() -> void:
		_licht_mee(licht, b)
		var op := Geluid._id.trim_prefix("ar/")
		if op.begins_with("stuk_") and (hoe.is_empty() or hoe[-1] != [op, b._tekst_nu(0)]): hoe.append([op, b._tekst_nu(0)]))
	gelijk(zinnen, ["stuk_ba", "alif_maakt_van_ba", "stuk_ba", "stuk_baa"], "eerst is het nog ba, Stip zegt wat er gebeurt, en dan hoor je het verschil nog eens")
	gelijk(hoe, [["stuk_ba", "ba"], ["stuk_baa", "baa"], ["stuk_ba", "ba"], ["stuk_baa", "baa"]], "in het hokje staat wat je hoort")
	gelijk([licht.get("naam_alif"), licht.get("stuk_ba"), licht.get("stuk_baa")], [["1"], ["0"], ["0", "1"]], "Alif, dan Baa, dan samen")
	gelijk([b._is_kort(0), b.tikbaar, b._alleen, r.adem_in_de_zin], [false, true, [], 0.0], "en daarna is alles weer gewoon")
	await _eind()

## Daarna gaat het zonder uitleg, en net zo: de letter, zijn teken, samen. Stond Alif er al (de deur van Baba), dan eerst ba, en dan baa.
func test_op_het_grote_bord() -> void:
	for q: Array in [["dof", ["klank_baa", "stuk_a", "stuk_ba"]], ["goud", ["klank_baa", "stuk_a", "stuk_ba", "stuk_baa"]]]:
		await _toneel(Vector2i(390, 844), 2)
		r.toon_bord("baab", ["kaal", q[0], q[0]])
		await _s(0.4)
		var b := r.bord
		var licht := {}
		var begon := tijd
		await _doe(r.teken_landt.bind(0), func() -> void: _licht_mee(licht, b))
		print("      %s: %.1f tellen" % [q[0], tijd - begon])
		waar(tijd - begon < 12.0, "het is zo voorbij: %.1f tellen" % (tijd - begon))      # het zijn er drie of vier; op een heel drukke computer werden het er zes
		gelijk(zinnen, q[1], "een ding tegelijk")
		gelijk([licht.get("klank_baa"), licht.get("stuk_a"), licht.get("stuk_ba")], [["0 romp"], ["teken"], ["0"]], "en dat licht op")
		gelijk([b.letter_stand(0), b.toon_hokjes, b._is_kort(0), _vlucht()], ["goud", true, q[0] == "dof", null], "het staat erop")
		await _eind()

## Alif erbij: dan rekt het hokje uit, en klinkt het hele stukje.
func test_kort_wordt_lang() -> void:
	await _toneel()
	r.toon_bord("baab", ["goud", "gat", "dof"])
	await _s(0.4)
	var b := r.bord
	waar(b._is_kort(0) and not b._hangt(0), "er hangt een kort hokje")
	var kort: Rect2 = b._vak_nu(0)
	var lang: Rect2 = b._vakken[0]
	waar(kort.size.x < lang.size.x * 0.75, "en dat is klein: %s, %s" % [kort, lang])
	_tik_midden_van(Rect2(kort.position * PixelVak.PX, kort.size * PixelVak.PX))
	await _s(2.5)
	gelijk(b._laatst, ["letter", 0], "een tik erop is een tik op Baa")
	b.houd_kort(0)
	b.zet_letter(1, "goud")
	await _s(0.8)
	gelijk([b._vak_nu(0), b._tekst_nu(0)], [kort, "ba"], "het wacht nog even")
	b.houd_kort(0, false)
	var breed := []
	await _wacht(func() -> bool:
		breed.append(b._vak_nu(0).size.x)
		return b._hokjes[0].rek <= 0.0, "het rekt uit")
	waar(breed.size() > 3 and breed[0] < lang.size.x and breed[-1] == lang.size.x and b._tekst_nu(0) == "baa", "van kort naar lang: %s" % [breed])
	zinnen.clear()
	await _doe(r.bordwerk().tekens().zegt_nu.bind(1))
	gelijk(zinnen, ["stuk_ba", "stuk_baa"], "en nu zegt het baa, vlak na ba")
	await _eind()

func _tik_midden_van(vak: Rect2) -> void:
	for neer: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = neer
		e.position = vak.get_center()
		r.bord._gui_input(e)

## Bij elk woord hangt een kort hokje onder zijn eigen letter, binnen de plaats van het lange, en past zijn tekst erin.
func test_het_korte_hokje_past() -> void:
	await _toneel()
	for w: String in Woorden.bron()["woorden"]:
		var woord := Woorden.woord(w)
		if not woord.get("leesbaar", false): continue
		for k: int in woord["hokjes"].size():
			var ls: Array = woord["hokjes"][k]["letters"]
			if ls.size() < 2: continue
			for maat: Vector2 in [Vector2(336, 216), Vector2(460, 280)]:
				var b := Bord.new()
				h.add_child(b)
				b.size = maat
				b.zet(w, range(woord["letters"].size()).map(func(i: int) -> String: return "goud" if i == ls[0] else "dof"))
				var v: Rect2 = b._vak_nu(k)
				waar(b._is_kort(k) and b._vakken[k].encloses(v) and v.size.x >= Bord._breed(b._zegt_hier(ls[0]), v.size.y, woord["hokjes"][k]["dik"]) + 4.0, "%s, hokje %d op %s: %s in %s" % [w, k, maat, v, b._vakken[k]])
				b.free()
	await _eind()

## Kende het kind het teken al voor dit hoofdstukje, dan valt het er gewoon op: geen b, en niets dat vliegt. Zo blijft het later kort.
func test_later_gaat_het_vlug() -> void:
	await _toneel(Vector2i(360, 640), 10)
	r.toon_bord("baab", ["kaal", "dof", "dof"])
	await _s(0.4)
	var vloog := [false]
	await _doe(r.teken_landt.bind(0), func() -> void: vloog[0] = vloog[0] or _vlucht() != null)
	gelijk([zinnen, vloog[0], r.bord.letter_stand(0)], [["stuk_ba"], false, "goud"], "alleen ba")
	await _eind()

## De toeter doet het voor. Daarna staat de letter er weer kaal, en is het kind aan de beurt. Bij het i-streepje zakt het streepje naar onder de letter.
func test_de_toeter_doet_het_voor() -> void:
	for zakt: bool in [false, true]:
		await _toneel(Vector2i(390, 844), 9 if zakt else 4)
		r.toeter("raa", false, "istreepje" if zakt else "streepje", ["streepje", "istreepje"] if zakt else [])
		await _s(0.4)
		var stond := roundf(r.bordwerk()._toeter.vlak.bord.vlak_van(0).position.y)
		var hoogst := [INF]
		var laagst := [-INF]
		var letter := []
		await _doe(r.toeter_doet_voor.bind(zakt), func() -> void:
			var f := _vlucht()
			var v: TekenVlak = r.bordwerk()._toeter.vlak
			if v.bord != null: letter.append(roundf(v.bord.vlak_van(0).position.y))
			if f != null and f.visible and r._spreekt == "" and v.bord.klinker(0) == "istreepje":
				hoogst[0] = minf(hoogst[0], f.global_position.y)
				laagst[0] = maxf(laagst[0], f.global_position.y))
		var t: Toeter = r.toeter_in_beeld()
		gelijk(zinnen, ["klank_raa", "stuk_a", "stuk_ra"], "r, a, en samen ra")
		gelijk([t.vlak.bord.letter_stand(0), t.vlak.bord.klinker(0), _vlucht()], ["kaal", "istreepje" if zakt else "streepje", null], "en nu het kind")
		if zakt:
			waar(laagst[0] - hoogst[0] > 60.0, "het zakte van boven naar onder: %s tot %s" % [hoogst[0], laagst[0]])
			waar(letter.all(func(y: float) -> bool: return absf(y - stond) <= 2.0), "en de letter bleef staan waar hij stond: %s, en dan %s tot %s" % [stond, letter.min(), letter.max()])
		await _eind()

## Op het leitje zegt Stip het nog eens, en ook daar licht op wat klinkt: "R en a: ra!"
func test_stip_zegt_het_op_het_leitje() -> void:
	for q: Array in [["raa", "streepje", "r_en_a_ra", "klank_raa", "stuk_a", "stuk_ra", 4], ["baa", "krul", "krul_is_de_oe", "klank_baa", "stuk_oe", "stuk_boe", 6], ["raa", "istreepje", "onder_is_het_de_i", "klank_raa", "stuk_i", "stuk_ri", 9]]:
		await _toneel(Vector2i(390, 844), q[6])
		r.toeter(q[0], false, q[1])
		var b: Bord = r.toeter_in_beeld().vlak.bord
		b.zet_letter(0, "goud")
		await _s(0.4)
		var licht := {}
		await _doe(r.zeg_met_licht.bind(q[2], b, 0), func() -> void: _licht_mee(licht, b))
		gelijk([licht.size(), licht.get(q[3]), licht.get(q[4]), licht.get(q[5])], [3, ["0 romp"], ["teken"], ["0"]], str(q[2]))
		await _eind()

## Een kind dat midden in de uitleg op alles tikt, of dat het nazegt: het gaat gewoon door.
func test_tikken_en_nazeggen() -> void:
	for hoort: String in ["goed", "stem", "stil"]:
		_met_microfoon(hoort)
		await _toneel()
		r.toon_bord("baab", ["kaal", "dof", "dof"])
		await _s(0.5)
		await _doe(r.teken_stelt_zich_voor.bind(0), func() -> void:
			if randf() < 0.1: _tik_midden_van(Rect2(r.bord._vlak(randi() % 3)))
			if randf() < 0.05: r._op_dier("maatje"))
		gelijk([r.bord.letter_stand(0), r.stil_geroepen], ["goud", 0], hoort)
		await _eind()

## Gaat het kind weg terwijl het teken vliegt, terwijl het landt of terwijl de letter praat, dan is alles stil en blijft er niets hangen.
func test_weg_op_elk_moment() -> void:
	for wat: String in ["b", "vliegt", "stip", "ba", "toeter"]:
		await _toneel()
		if wat == "toeter": r.toeter("raa")
		else: r.toon_bord("baab", ["kaal", "dof", "dof"])
		await _s(0.4)
		var doe: Callable = r.toeter_doet_voor.bind(false) if wat == "toeter" else r.teken_stelt_zich_voor.bind(0) if wat == "stip" else r.teken_landt.bind(0)
		doe.call()
		if await _wacht(func() -> bool: return {"b": r._spreekt == "klank_baa", "vliegt": _vlucht() != null, "ba": r._spreekt == "stuk_ba", "stip": r._spreekt == "b_en_a_samen_ba", "toeter": _vlucht() != null}[wat], wat):
			Staat.vlag("zag_broodje")                            # anders zegt Stip op het beginscherm terecht iets over het broodje
			h.stop_verhaal()
			await h.ga("titel")
			await _s(2.0)
			gelijk([h.naam, Geluid.praat()], ["titel", false], "weg bij " + wat)
		await _eind()

## En op elk ander moment ook, ook in de rust tussen twee stappen, en met een tekenvlak erbij.
func test_weg_op_twintig_momenten() -> void:
	for k in 20:
		await _toneel(Vector2i(360, 640), 1 if k % 4 < 2 else 3)
		var stuk: Callable = [
			func() -> void:
				r.toon_bord("baab", ["kaal", "dof", "dof"])
				await r.teken_stelt_zich_voor(0),
			func() -> void:
				r.toon_bord("baab", ["goud", "goud", "dof"])
				r.bord.houd_kort(0)
				await r.alif_maakt_lang(1),
			func() -> void: await r.schrijf_bord("naar", {"hulp": "gleuf"}),
			func() -> void:
				r.toeter("raa")
				await r.toeter_doet_voor()][k % 4]
		stuk.call()
		var tot: float = tijd + 0.3 + (k / 4) * [2.7, 1.7, 1.3, 0.9][k % 4] + randf() * 0.8
		await _wacht(func() -> bool:
			if k % 4 == 2 and r.vlak != null and is_instance_valid(r.vlak) and r._wacht["soort"] == "schrijf": _schrijf(r.vlak)
			return tijd > tot, "een moment")
		Staat.vlag("zag_broodje")                            # anders zegt Stip op het beginscherm terecht iets over het broodje
		h.stop_verhaal()
		await h.ga("titel")
		await _s(1.5)
		gelijk([h.naam, Geluid.praat()], ["titel", false], "weg bij stuk %d, na %.1f tellen" % [k % 4, tot])
		await _eind()
