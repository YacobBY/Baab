# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## De kleine spelstukken van verhaal 4: een gat waarna het kind zelf verder schrijft, Stips snuit, en na een hallo weer weten wie je zocht.

func _in(nr: int, maat := Vector2i(360, 640)) -> Regie:
	var r := await _tuin(maat, nr)
	Staat.gegevens["thuis"] = Staat.BEGIN[nr]["thuis"].duplicate()
	r.paneel.leg()
	return r

## Banaan of amandel: het kind kiest de eerste letter, en schrijft daarna zelf de laatste. Tot dan is die plek leeg, en staat het rondje nog niet op Waaw.
func test_een_gat_en_dan_zelf_verder() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(390, 844)]:
		for q: Array in [["miem", "mawz"], ["laam", "lawz"]]:
			var r := await _in(19, maat)
			var zag := []
			var af: Variant = await _kind(r, r.vul_het_gat.bind("mawz", 0, {"ook": {"laam": "lawz"}, "hulp": "pijlen", "straks": [2], "kaal": [1], "zinnen": ["banaan_of_amandel"]}), func(_r: Regie, v: TekenVlak) -> bool:
				if zag.is_empty() and v.bord != null: zag.append(range(3).map(func(i: int) -> String: return v.bord.letter_stand(i)))
				if not _mag(v) or not v._lijnen.is_empty(): return true
				_streek(v, q[0] + "_begin")
				return true)
			gelijk([af, zag], [q[0], [["weg", "kaal", "weg"]]], "%s: het gat, en dan nog een" % q[1])
			gelijk([r.bord.woord, r.bord.stand()["standen"]], [q[1], ["goud", "goud", "weg"]], "alleen de laatste mist nog, en het rondje landde")
			waar(await _kind(r, r.schrijf_bord.bind(str(r.bord.woord), {"wie": ["er", "er", "kind"], "hulp": "pijlen", "zinnen": [[], [], ["daar_is_de_bij_weer"]]})), "die schrijft het zelf")
			gelijk([r.bord.woord, r.bord.stand()["standen"]], [q[1], ["goud", "goud", "goud"]], "het hele woord")
			await _weg()

## Zonder "straks" blijft een gat zoals het was, met de rest er al.
func test_een_gewoon_gat() -> void:
	var r := await _in(10)
	gelijk(await _kind(r, r.vul_het_gat.bind("noer", 1, {"ook": {"alif": "naar"}, "hulp": "pijlen"})), "waaw", "de lantaarn")
	gelijk(r.bord.stand()["standen"], ["goud", "goud", "goud"], "alles staat er")
	await _weg()

## Schrijft het kind een andere letter die het kent, dan zegt Stip daarna wie ze zocht, met zijn plaatje. Hangt er een bord, dan wacht dat bord. Voor een letter van eerder blijft het zoals het was.
func test_na_het_hallo_weer_wie_ze_zocht() -> void:
	for q: Array in [["zaaj", "nu_zaaj"], ["thaa", "nu_thaa"], ["miem", "bord_wacht_op_miem"]]:
		var r := await _in(20)
		var deed := [false]
		await _kind(r, r.schrijf.bind(q[0], "los", "hoofd", []), func(_r: Regie, v: TekenVlak) -> bool:
			if deed[0] or not _mag(v) or not v._lijnen.is_empty(): return deed[0] and not q[1] in _gezegd
			deed[0] = true
			_streek(v, "waaw_los")
			return true)
		var hallo := _gezegd.find("hoi_waaw_kijken")
		waar(hallo >= 0 and _gezegd.find(q[1]) == hallo + 1, "%s: %s" % [q[0], _gezegd])
		await _weg()

## Stips snuit: hij komt, wacht op een tik, en anders gaat het vanzelf. Elke tik daarna doet ze het nog eens. En hij past, op elke maat.
func test_de_snuit() -> void:
	for naam: String in ["rust", "0", "1", "2"]: waar(Platen.heeft("spul", "snuit/th_" + naam), "het beeld snuit/th_%s is er" % naam)
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		var r := await _in(17, maat)
		await _kind(r, r.snuit.bind("th", {"tong": ["steek_je_tong_uit"], "blaast": ["en_nu_blazen"], "klank": "klank_thaa"}))
		gelijk(_gezegd, ["steek_je_tong_uit", "en_nu_blazen", "klank_thaa"], "in deze volgorde")
		var s := r.groot as Snuit
		waar(s != null and r.les() and Rect2(Vector2.ZERO, r.wereld.size).encloses(s.get_global_rect()), "hij staat er groot, en helemaal in beeld")
		gelijk([s._beeld, r._wacht["soort"]], ["rust", ""], "en is weer rustig")
		_gezegd.clear()
		var e := InputEventScreenTouch.new()
		e.pressed = true
		s._gui_input(e)
		await _tot(func() -> bool: return not s._bezig, "nog eens")
		gelijk(_gezegd, ["klank_thaa"], "bij een tik doet ze het voor")
		r.snuit_weg()
		gelijk([r.groot, r.les()], [null, false], "weg")
		await _weg()

## Loopt het kind weg terwijl ze het voordoet, dan houdt alles op.
func test_de_snuit_en_weg() -> void:
	var r := await _in(17)
	var af := _start(r.snuit.bind("th", {"tong": ["steek_je_tong_uit"]}))
	await beelden(2)
	Hoofd.nu.stop_verhaal()
	await beelden(20)
	waar(af[1], "klaar")
	ruim_op()
