# SPDX-License-Identifier: GPL-3.0-or-later
extends H30proef
## Midden in hoofdstukje 30 gaat het spel dicht, en later weer open. Het kind komt terug waar het was, en alles staat er nog.

func _open(ding: String) -> bool: return h.regie._opschriften.has(ding) and is_instance_valid(h.regie._opschriften[ding])

func test_op_het_plein() -> void:
	for q: Array in [["pijp", "fontein6#open", false, "baba@rand"], ["bord", "fontein6#vol", true, "baba@rand"], ["straal", "fontein6#vol", true, "baba@druipt"]]:
		var r := await _na(q[0])
		await _s(0.1)
		waar(_beeld_van("fontein").begins_with(q[1]) and r.reis.plek == "plein", "na %s: de fontein is %s" % [q[0], _beeld_van("fontein")])
		gelijk([r._zee_("straal").hangt(), r.reis.dieren["baba"]["plaat"]], [q[2], q[3]], "na %s: de straal, en of Baba nat is" % q[0])
		await _eind()

func test_op_de_kade() -> void:
	## stuk, bootjes binnen, wie er is, potten, je bord hangt er, staat het aan
	for q: Array in [["lucht_qaaf", 2, ["nabil"], 0, 0, false], ["bootjes", 4, ["nabil"], 0, 0, false], ["briefje", 4, ["nabil"], 0, 0, false], ["welkom", 4, ["baba", "nabil"], 3, 0, false], ["verf", 4, ["baba", "nabil"], 1, 0, false],
			["omhoog", 4, ["baba", "nabil"], 0, 1, false], ["aan", 4, ["baba", "nabil"], 0, 1, true]]:
		var r := await _na(q[0])
		await _s(0.1)
		gelijk(r.reis.plek, "kade", "na %s: daar is het kind" % q[0])
		gelijk(r.bootjes.filter(func(b: Bootje) -> bool: return is_instance_valid(b) and b.wakker).size(), q[1], "na %s: de bootjes in de haven" % q[0])
		var wie := _wie_er_zijn(r)
		wie.sort()
		gelijk(wie, q[2], "na %s: wie er is" % q[0])
		gelijk(["rood", "geel", "blauw"].filter(func(p: String) -> bool: return _beeld_van("verfpot6_" + p) == "verfpot6_" + p).size(), q[3], "na %s: de potten" % q[0])
		gelijk(_eigen_borden(r).size(), q[4], "na %s: je eigen bord" % q[0])
		gelijk(_beeld_van("plank6") == "plank6#licht", q[5], "na %s: de plank geeft licht" % q[0])
		waar(r.wereld.dier("hond") != null, "na %s: het hondje slaapt op Nabils voet" % q[0])
		await _eind()

## Ging het kind weg met zijn bord nog laag aan de kettingen, dan hangt het daar weer, en gaat het omhoog.
func test_het_bord_hangt_nog_laag() -> void:
	var r := await _na("plank")
	var hoog: float = r.kade["borden"]["plank"]["midden"][1]
	waar(_eigen_borden(r).size() == 1 and _eigen_borden(r)[0].position.y > hoog - 20.0, "je bord hangt er")
	await _wacht(func() -> bool: return r.is_af("omhoog"), "het gaat omhoog")
	gelijk(_eigen_borden(r)[0].position, _eigen_borden(r)[0].get_meta("hier"), "op zijn plek boven de haven")
	await _eind()

## Was het bord geschilderd en nog niet gelezen, dan hangt het er meteen weer, in de streken van het kind, en hoeft het niets over te doen.
func test_geschilderd_en_nog_niet_gelezen() -> void:
	_met_microfoon("goed")
	var r := await _na("geschilderd")
	await _wacht(func() -> bool: return r.bord != null, "zijn bord hangt er")
	waar(r.bord != null and r.bord.woord == "marhaban" and r.bord.schrift() is Streken, "met zijn eigen letters")
	await _wacht(func() -> bool: return r.is_af("omhoog"), "gelezen, en omhoog")
	gelijk(_eigen_borden(r).size(), 1, "het hangt boven de haven")
	await _eind()

func test_weg_bij_de_potten_en_terug() -> void:
	var r := await _na("welkom")
	await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "drie potten")
	await _uitgepraat()
	for i in 2:
		_tik_midden(r.paneel._deur)
		await _s(0.4)
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
	Staat.bewaart = true
	Staat.bewaar()
	Staat.bewaart = false
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.laad()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
	h.speel(Staat.waar_verder())
	await _wacht(func() -> bool: return h.naam == "wereld" and h.regie != null and h.regie.paneel != null and not h._wisselt, "weer binnen")
	r = h.regie
	await _tikt("verfpot6_rood")
	await _wacht(func() -> bool: return r.is_af("verf"), "rood")
	await _eind()
