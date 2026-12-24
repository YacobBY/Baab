# SPDX-License-Identifier: GPL-3.0-or-later
extends H5proef
## De hints van hoofdstukje 5 (VERHAAL.md): waar het kind kan zien hoe een letter moet, waar de verf staat, en wat er op het lege bord hoort.

## Een tik op Stip zegt waar je kijkt, de tweede waar je op tikt; dan laat de letter zich groot zien.
func test_een_letter_uit_het_hoofd() -> void:
	var r := await _na("")
	if await _tot("lucht_baa", "schrijf") and await _uitgepraat():
		zinnen.clear()
		for hint: String in ["hint_op_je_tas", "hint_tik_op_de_letter"]:
			_tik_midden(r.paneel._ballon)
			await _wacht(func() -> bool: return hint in zinnen, hint)
			await _uitgepraat()
		gelijk(zinnen.filter(func(z: String) -> bool: return z != "naam_baa"), ["hint_op_je_tas", "hint_tik_op_de_letter"], "eerst waar, dan wat")
		r.vlak._schim = 0.0
		r.vlak._stil = 0.0
		_tik_midden(_tas("baa"))
		await _wacht(func() -> bool: return r.vlak._schim > 0.5, "de letter staat even groot in de lucht")
		await _uitgepraat()
		zinnen.clear()
		_tik_midden(r.paneel._ballon)
		await _wacht(func() -> bool: return "eerst_baa" in zinnen, "en daarna vraagt Stip het gewoon nog eens")
	await _eind()

## Doet het kind niets, dan komt de hulp uit zichzelf: de letter licht op en zegt zijn naam, Stip wijst op de tas, en dan staan de pijlen er.
func test_als_het_stil_blijft() -> void:
	var r := await _na("lucht_baa")
	if await _tot("lucht_noen", "schrijf") and await _uitgepraat():
		zinnen.clear()
		await _wacht(func() -> bool: return "hint_tik_op_de_letter" in zinnen, "twee hints")
		gelijk(zinnen, ["naam_noen", "hint_op_je_tas", "hint_tik_op_de_letter"], "de naam, en dan de hints")
		gelijk(r.vlak.hulp, "pijlen", "en de pijlen staan er")
	await _eind()

## Het kind schrijft Baa zo klein als een duim. Dat ziet van ver niemand: van de toren komt een lichtje kijken, het zoekt halverwege, en het gaat terug. Dan zegt Baba het nog eens: "Schrijf
## groot!" Eerst was de letter zomaar weg.
func test_te_klein_voor_de_lucht() -> void:
	var r := await _na("")
	if await _tot("lucht_baa", "schrijf") and await _uitgepraat():
		zinnen.clear()
		var v := r.vlak
		var romp: PackedVector2Array = Schrijver.romp("baa_los")[0]
		var zet := Transform2D(0.0, Vector2.ONE * v._schaal * 0.2, 0.0, v.binnen.get_center() - Schrijver.kader([romp]).get_center() * v._schaal * 0.2)
		_pen_neer(v, zet * romp[0])
		for p in romp: _pen_naar(v, zet * p)
		_pen_op(v)
		await _wacht(func() -> bool: return is_instance_valid(v._zoeker), "er komt een lichtje kijken")
		await _wacht(func() -> bool: return "baba_schrijf_groot" in zinnen, "schrijf groot")
		gelijk([v._zoeker, v._lijnen.size(), r.is_af("lucht_baa"), v.teken], [null, 0, false, "baa_los"], "het lichtje is terug, en de lucht is weer leeg")
		await _wacht(func() -> bool:
			if is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r.is_af("lucht_baa"), "groot geschreven, en dan komt hij thuis")
	await _eind()

## Op de pet boven het muurtje en op het briefje tikt het kind zelf. Doet het niets, dan wijst Stip het aan, en even later gebeurt het toch: wie liever toekijkt mist niets.
func test_wie_niets_doet() -> void:
	for q: Array in [["plof", "rand", "wie_staat_daar", "nabil_dat_bord"], ["papiertje", "theeblad", "een_briefje", "baba_kan_het_niet_lezen"]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool: return r._wacht["wat"] == q[1] and not r.bezig() and not zinnen.is_empty(), "het verhaal wacht op %s, en de vraag is net nog eens gesteld" % q[1]):
			zinnen.clear()
			var begon := tijd
			if await _wacht(func() -> bool: return q[3] in zinnen, "%s: het gaat vanzelf" % q[1]): gelijk(zinnen.slice(0, zinnen.find(q[3])), [q[2]], "%s: eerst wijst Stip het aan" % q[1])
			waar(tijd - begon > 15.0, "%s: maar niet te vlug: na %.0f tellen" % [q[1], tijd - begon])
		await _eind()

func test_de_verf() -> void:
	var r := await _na("nabil")
	if await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "Baba vraagt een kleur"):
		await _uitgepraat()
		gelijk(r.wereld._gloeit, ["verfpot_1", "verfpot_2", "verfpot_3"], "de drie potten gloeien allemaal")
		zinnen.clear()
		await _wacht(func() -> bool: return zinnen.size() >= 3, "drie hints")
		gelijk(zinnen.slice(0, 3), ["hint_op_het_dak", "hint_drie_potten", "baba_kies_een_kleur"], "op het dak, bij de potten, en dan vraagt Baba het nog eens")
		await _wacht(func() -> bool: return r.wereld.dier("maatje").voxel.distance_to(r.wereld.staplek("stip_verfpotten")) < 1.0, "Stip staat bij de potten")
	await _eind()

## Elke pot is goed, en geeft zijn eigen kleur.
func test_elke_kleur() -> void:
	for q: Array in [["verfpot_1", "rood"], ["verfpot_2", "geel"], ["verfpot_3", "blauw"]]:
		var r := await _na("nabil")
		if await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "Baba vraagt een kleur"):
			_tik_op(q[0])
			await _wacht(func() -> bool: return r.is_af("verf"), "gekozen")
			gelijk(["verfpot_1", "verfpot_2", "verfpot_3"].filter(func(p: String) -> bool: return r.wereld.ding(p)["s"].visible), [q[0]], "alleen die pot staat er nog")
			await _tot("bord", "schrijf")
			gelijk(r.vlak.kwast, EigenBord.KLEUR[q[1]], "en daar schildert het kind mee")
		await _eind()

func test_het_lege_bord() -> void:
	var r := await _na("verf")
	if await _tot("bord", "schrijf") and await _uitgepraat():
		zinnen.clear()
		for hint: String in ["hint_het_bord_weet_het", "hint_tik_op_het_bord"]:
			_tik_midden(r.paneel._ballon)
			await _wacht(func() -> bool: return hint in zinnen, hint)
			await _uitgepraat()
		zinnen.clear()
		_tik_midden(r.bord)
		await _wacht(func() -> bool: return "klank_baa" in zinnen, "het bord fluistert zijn woord")
		gelijk(zinnen, ["stuk_naa", "klank_baa"], "in stukjes")
	await _eind()
