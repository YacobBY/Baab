# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Trekt het kind tussendoor aan het lint, of klopt het zomaar op de deur, dan kijken de ogen even, en gaat het luikje weer dicht. Er klinkt niets dat het verhaal nog moet zeggen, en
## het verhaal onthoudt het niet. En een tik op de ogen: ze knipperen.

const KLAAR := {"af": ["boekje", "baba_klopt", "klop", "wakker", "timmeren"], "plek": "grotetrap", "tas": ["kwast", "briefje", "boekje"], "beelden": {"grotetrap/kar": ["kar#krult0"]}, "dicht": {"leeszaal": [], "markt": ["straks_eerst_het_boek"]}}

func _ogen() -> Array: return h.regie.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Kijkgat.Stuk and n.naam.begins_with("leeuw@ogen") and not n.is_queued_for_deletion())

func test_de_ogen_kijken_even() -> void:
	_met_microfoon("goed")
	await _in(11, KLAAR)
	var r: Regie = h.regie
	if await _tot("kar", "tik"):
		await _wacht(func() -> bool: return r._spreekt == "", "Stip is uitgepraat")
		for ding: String in ["leeslint", "boekdeur", "luikje"]:
			zinnen.clear()
			_tik_op(ding)
			if await _wacht(func() -> bool: return _ogen().size() == 1 and r.wereld.ding("luikje")["naam"] == "luikje#open", ding + ": er kijkt iemand door het luikje"):
				await _wacht(func() -> bool: return _ogen().is_empty() and r.wereld.ding("luikje")["naam"] == "luikje#dicht", ding + ": en het gaat weer dicht")
			gelijk(zinnen, [], ding + ": en niemand zegt er iets bij")
			waar(not r.reis.dieren.has("leeuw") and not r.reis.beelden.has("grotetrap/luikje"), ding + ": het verhaal onthoudt het niet")
			await _s(1.0)
		# en kijkt er nog iemand als het kind op de kar tikt, dan gaat het verhaal gewoon verder
		_tik_op("boekdeur")
		await _wacht(func() -> bool: return _ogen().size() == 1, "er kijkt nog iemand")
		_tik_op("kar")
		await _wacht(func() -> bool: return is_instance_valid(r.figuur), "Kaaf komt eraan")
		await _wacht(func() -> bool: return _ogen().is_empty(), "en de ogen zijn weer weg")
	await _eind()

func test_ze_knipperen() -> void:
	_met_microfoon("goed")
	await _in(11, {"af": ["boekje", "baba_klopt"], "plek": "grotetrap", "tas": ["kwast", "briefje", "boekje"], "dieren": {"baba": {"plek": "grotetrap", "staplek": "baba", "plaat": "baba@plank"}}, "dicht": {"leeszaal": [], "markt": ["straks_eerst_het_boek"]}})
	var r: Regie = h.regie
	if await _tot("klop", "tik"):
		_tik_op("boekdeur")
		if await _wacht(func() -> bool: return r._spreekt == "wie_ben_jij_vraagt_hij", "Stip vraagt het"):
			_vaart(1.0)
			var keer := [0]
			var knippert := func() -> bool: return "knipper" in r.wereld.dier("leeuw").beeld()
			await _s(0.3)
			await _wacht(func() -> bool: return r.wereld.vlakken().has("dier:leeuw"), "je kunt op de ogen tikken")      # op een drukke computer is 0,3 s maar een paar beelden
			_tik_op("dier:leeuw")
			await _wacht(func() -> bool:
				keer[0] += int(knippert.call())
				return keer[0] > 0, "de ogen knipperen")
			_vaart(SNEL)
			waar(r._stap == "klop", "en het verhaal gaat gewoon door")
	await _eind()
