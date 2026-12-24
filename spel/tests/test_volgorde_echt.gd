# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Echt
## Wat er na elkaar klinkt, in echte tijd. Een geluidje dat bij een zin hoort komt eerst: wie er tegelijk doorheen praat laat het kind het geluidje missen.

var klonk: Array = []                  ## [wat er begon te klinken, wanneer]

func _luister() -> void:
	klonk.clear()
	Geluid.begint.connect(_hoor)
func _klaar() -> void:
	Geluid.begint.disconnect(_hoor)
	await _eind()
func _hoor(naam: String, _db: float) -> void: klonk.append([naam, tijd])

func _namen(van: Array) -> Array: return klonk.map(func(q: Array) -> String: return q[0]).filter(func(n: String) -> bool: return n in van)
func _wanneer(naam: String, nr := 0) -> float:
	var l := klonk.filter(func(q: Array) -> bool: return q[0] == naam)
	return l[nr][1] if l.size() > nr else INF

## Eerst gaat het doek eraf, dan pas zegt Stip wat eronder ligt.
func test_eerst_het_doek_dan_de_zin() -> void:
	for q: Array in [[1, "stem/nl/verf_voor_baba"], [2, "stem/nl/bananen_voor_nabil"]]:
		_met_microfoon("goed")
		_luister()
		if q[0] == 1: await _vanaf("")
		else: await _in(2)
		await _tot("paal" if q[0] == 1 else "roep_2")
		var rust := _wanneer(q[1]) - _wanneer("doek")
		waar(rust > 0.3 and rust < 1.5, "hoofdstukje %d: %.2f s na het doek" % [q[0], rust])
		await _klaar()

## Het kind riep "raa": eerst het sterretje, dan pas zijn naam. En is de letter vol, dan begint zijn gebrom op de klinker van zijn naam. Anders is de r niet te horen.
func test_de_eerste_letter_van_een_naam_is_te_horen() -> void:
	_met_microfoon("goed")
	await _in(3, {"af": ["binnen", "wand", "rana"], "plek": "werkplaats", "tas": ["thee", "kwast"], "thuis": ["baa", "alif", "noen"],
		"dieren": {"baba": {"plek": "werkplaats", "staplek": "baba"}, "rana": {"plek": "werkplaats", "staplek": "rana"}}})
	_luister()
	await _tot("raa_gieten", "schrijf")
	await _wacht(func() -> bool: return _wanneer("stem/nl/en_roetsj") < INF and h.regie._spreekt == "", "Stip is uitgepraat")      # anders wacht de naam op hem, en is er niets aan de hand
	await _tot("raa")
	var naam := func(bij: String) -> float:                  # zo lang na `bij` begint zijn naam; onder nul = ervoor
		for q: Array in klonk: if q[0] == "stem/ar/naam_raa" and q[1] >= _wanneer(bij) - 0.5: return q[1] - _wanneer(bij)
		return INF
	waar(naam.call("ster") > 0.2 and naam.call("ster") < 1.0, "%.2f s na het sterretje" % naam.call("ster"))
	waar(naam.call("letter_raa") > -0.45 and naam.call("letter_raa") < -0.05, "%.2f s na zijn gebrom" % naam.call("letter_raa"))
	await _klaar()

## Hoofdstukje 4, stap 8: iemand klopt onder tegen het luik, en dan hoor je Baba. Rana antwoordt pas als het kloppen uit is.
func test_eerst_kloppen_dan_praten() -> void:
	_met_microfoon("goed")
	_luister()
	await _vanaf_stuk("klopt")
	await _wacht(func() -> bool: return _wanneer("stem/ar/groet_laa_rana") < INF, "laa!")
	gelijk(_namen(["klop", "stem/nl/baba_ik_kom_zo", "stem/nl/baba_is_het_hoog", "stem/ar/groet_laa_rana"]), ["klop", "stem/nl/baba_ik_kom_zo", "klop", "stem/nl/baba_is_het_hoog", "stem/ar/groet_laa_rana"], "om de beurt")
	waar(_wanneer("stem/nl/baba_ik_kom_zo") - _wanneer("klop") > 0.4, "het kloppen is eerst te horen: %.2f" % (_wanneer("stem/nl/baba_ik_kom_zo") - _wanneer("klop")))
	await _klaar()

## Het roepbord en de toeter klinken samen met een stem, en beginnen op de klinker: "b-AA", "r-A". Beginnen ze tegelijk, dan is de letter waar het om gaat niet te horen.
func test_het_roepbord_begint_op_de_klinker() -> void:
	_met_microfoon("goed")
	_luister()
	await _vanaf_stuk("roepbord")
	await _tot("baba")
	var na := _wanneer("roepbord_dreun") - _wanneer("stem/ar/woord_baabaa")
	waar(na > 0.05 and na < 0.45, "%.2f s na het begin van baabaa" % na)      # tien keer zo snel: een beeld is hier al gauw een tiende tel
	await _klaar()

## En dan Rana: "jaa Baabaa!" Eerst vliegen beneden de duiven op. Dan is het bord ook bijna uitgedreund, en hoor je haar eerste letter.
func test_eerst_de_duiven_dan_rana() -> void:
	_met_microfoon("goed")
	_luister()
	await _vanaf_stuk("roepbord")
	await _tot("baba")
	var rust := _wanneer("stem/ar/groet_jaa_baabaa_rana") - _wanneer("vleugels")
	waar(rust > 0.2 and rust < 1.3, "%.2f s na de duiven" % rust)      # zolang lopen ze naar het luik
	await _klaar()

## Hoofdstukje 2: het doek gaat open, en het kind tikt meteen op Nabil. Dan loopt het al, en begint Stip niet nog aan "Dat is Nabil!": hij kwam niet verder dan "D...".
func test_wie_al_loopt_hoort_geen_halve_zin() -> void:
	_met_microfoon("goed")
	_luister()
	await _in(2, H2Kind.stand("dag_nabil").merged({"plek": "kade"}, true))
	await _wacht(func() -> bool: return h.regie._wacht["wat"] == "uitgang:plein", "naar het plein")
	_tik_op("uitgang:plein")
	await _wacht(func() -> bool: return h.regie.reis.plek == "plein" and h.regie.op_plek(), "het plein")
	_vaart(1.0)                                              # het gaat om tienden van een tel: ook op een drukke computer
	await _wacht(func() -> bool: return not h._wisselt, "het doek")
	var l: Node2D = h.regie.wereld.dier("speler")
	l.zet_neer(Vector2(79, 14))
	l.ga(PackedVector2Array([Vector2(29, 57)]))              # het loopt nog naar binnen ...
	await _s(0.8)
	waar(l.loopt() and _wanneer("stem/nl/dat_is_nabil") == INF, "Stip begon nog niet")
	l.zet_neer(Vector2(79, 14))                              # ... en is ver van Nabil als het tikt: na reis.BINNEN_S is het er nog niet
	_tik_op("dier:nabil")
	await _wacht(func() -> bool: return _wanneer("stem/ar/groet_marhaban_nabil") < INF, "marhaban!")
	gelijk(_namen(["stem/nl/dat_is_nabil", "stem/ar/groet_marhaban_nabil"]), ["stem/ar/groet_marhaban_nabil"], "alleen Nabil")
	await _klaar()
