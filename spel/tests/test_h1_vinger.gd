# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Tikken met een echte vinger, terwijl er al een duim op het glas ligt: op dingen, op een speldje, op Stip, op een zeilbootje, op twee letters na elkaar, en op
## een letter terwijl het kind mag roepen.

## Tot het verhaal bij de paal op een tik wacht, en Stip is uitgesproken.
func _bij_de_paal() -> bool:
	await _vanaf("baa")
	return await _tot("paal", "tik") and await _wacht(func() -> bool: return not h.regie.bezig(), "Stip is uitgesproken")

func test_een_duim_op_het_glas() -> void:
	if await _bij_de_paal():
		var getikt: Array[String] = []
		h.regie.wereld.getikt.connect(func(id: String) -> void: getikt.append(id))
		var duim := {"krab": DUIM, "toren": Vector2(355, 330), "kruk": Vector2(180, 380), "stadsbord": Vector2(100, 620)}
		for ding: String in duim:
			_leg_duim(duim[ding])
			_tik_op(ding)
		_vinger(0, _duim, false)
		gelijk(getikt, duim.keys(), "de vinger die tikt telt, en de duim niet")
	await _eind()

func test_een_speldje_op_de_tas() -> void:
	if await _bij_de_paal():
		var p: Paneel = h.regie.paneel
		zinnen.clear()
		_tik_midden(p.vakje("speld/baa"))
		await _wacht(func() -> bool: return "klank_baa" in zinnen and h.regie._spreekt == "", "Baa zegt wie hij is")
		gelijk(zinnen, ["naam_baa", "klank_baa"], "een vinger op zijn speldje")
		var hier := p._volgend()
		Staat.pak("thee")
		await beelden(2)
		waar(p.vakje("tas/thee").get_global_rect().get_center().distance_to(hier) < 1.0, "wat naar de tas vliegt landt waar het blijft liggen")
	await _eind()

## De sloep is Baa en de paal wordt Alif. Vlak na elkaar getikt blijft Alif staan, en hij praat met zijn eigen stem.
func test_twee_letters_door_elkaar() -> void:
	for na: float in [0.2, 0.5, 2.0]:
		var wat := "de paal %.1f tel na de sloep" % na
		if await _bij_de_paal():
			var r: Regie = h.regie
			_konijn_bij("paal")
			_tik_op("sloep")
			await _s(na)
			_tik_op("paal")
			zinnen.clear()
			var mis := {}
			var sprong := [Vector2.INF, Vector2.ZERO]         # waar Alif stond toen hij stuiterde, en waar hij hoort
			var kijk := func(_r: Regie) -> void:
				var f := r.figuur if r.figuur != null and is_instance_valid(r.figuur) else null
				var wie := f.letter if f != null else "niemand"
				if r._spreekt in ["hij_heet_alif", "hij_zegt_aa", "roep_zijn_naam"]:
					if wie != "alif": mis["%s staat er bij %s" % [wie, r._spreekt]] = true
					else: sprong[1] = f.position
				if wie == "alif" and f._doet == "stuiter" and sprong[0] == Vector2.INF: sprong[0] = f.position
			if await _wacht(func() -> bool: return r._wacht["soort"] == "", wat + ": die tik telt"): await _tot("alif_gieten", "", kijk)
			gelijk(mis.keys(), [], wat)
			gelijk(zinnen, ["hij_heet_alif", "hij_zegt_aa", "roep_zijn_naam", "naam_alif"], wat + ": alleen Alif praat")
			gelijk(sprong[0], sprong[1], wat + ": hij stuitert pas als hij er staat")
		await _eind()

## De meeuw glijdt voor Alif langs naar beneden, en ligt daarna weer gewoon. Tikt het kind intussen op Baa, dan zegt Alif niet "baa".
func test_de_meeuw_glijdt_van_alif_af() -> void:
	if await _bij_de_paal():
		var r: Regie = h.regie
		var meeuw: Sprite2D = r.wereld.ding("meeuw")["s"]
		var was := meeuw.z_index
		if await _tot("paal", "zelf") and await _wacht(func() -> bool: return meeuw.z_index > r.figuur.z_index, "de meeuw is voor Alif"):
			_tik_midden(r.paneel.vakje("speld/baa"))
			var mond := [false]
			await _tot("alif_gieten", "", func(_r: Regie) -> void: if r.figuur != null and is_instance_valid(r.figuur): mond[0] = mond[0] or r.figuur.praat)
			waar("naam_baa" in zinnen, "Baa zegt zijn naam")
			waar(not mond[0], "en Alif houdt zijn mond dicht")
			gelijk(meeuw.z_index, was, "de meeuw ligt niet meer voorop")
	await _eind()

## Twintig vlugge tikken, en het bootje ligt weer op zijn waterlijn.
func test_een_bootje_blijft_op_het_water() -> void:
	if await _bij_de_paal():
		var r: Regie = h.regie
		for b in r.bootjes:
			var y := b.position.y
			for i in 20:
				_tik(r.wereld.get_global_transform() * r.wereld.op_scherm(b.zeil()))
				waar(b._hop != null and b._hop.is_running(), "het bootje van %s springt op bij een tik" % b.letter)
				await _s(0.12)
			await _s(1.0)
			gelijk(b.position.y, y, "en ligt daarna weer op zijn waterlijn")
	await _eind()

## Eerst waar, dan bij wat, en de derde keer loopt Stip erheen en wijst ze, en ze vraagt het gewoon nog eens. De eerste hint komt vanzelf; een tik op Stip of op
## haar ballon vraagt om de volgende.
func test_de_hints() -> void:
	if await _bij_de_paal():
		var r: Regie = h.regie
		var stil := func() -> bool: return r._spreekt == "" and r._tussendoor.is_empty()
		await _wacht(func() -> bool: return zinnen.size() == 2 and stil.call(), "de eerste hint")
		_tik_op("dier:maatje")
		await _wacht(func() -> bool: return zinnen.size() == 3 and stil.call(), "de tweede hint")
		_tik_midden(r.paneel.hoofd)
		await _wacht(func() -> bool: return r.wereld.dier("maatje")._rij.any(func(q: Array) -> bool: return str(q[0]).begins_with("wijs")), "Stip wijst")
		await _wacht(stil, "Stip is uitgesproken")
		gelijk(zinnen, ["zie_je_die_paal", "hint_midden_kade", "hint_meeuw", "zie_je_die_paal"], "de derde hint is de vraag zelf")
	await _eind()

## Het kind mag roepen. Zonder microfoon is daar echt tijd voor. Tikt het intussen op de letter, dan beweegt die alleen: praatte hij, dan ging het oor dicht.
func test_roepen() -> void:
	for oor: bool in [false, true]:
		var hoort := []
		var tik := func() -> void:
			var f: LetterFiguur = h.regie.figuur
			_tik(h.regie.wereld.get_global_transform() * h.regie.wereld.op_scherm(f.position))
			hoort.append([f.letter, f._doet, Geluid._id])
		if oor: _met_microfoon("goed", tik)
		if await _bij_de_paal():
			var r: Regie = h.regie
			if not oor and await _tot("paal", "zelf"):
				_vaart(1.0)
				var begon := tijd
				tik.call()
				await _wacht(func() -> bool:
					if r._wacht["soort"] != "zelf": return true
					if Geluid._id != "": hoort.append(Geluid._id)
					return false, "het roepen is voorbij")
				waar(tijd - begon > 1.5, "het kind heeft de tijd: %.1f tel" % (tijd - begon))
				_vaart(SNEL)
			await _tot("alif_gieten")
			gelijk(hoort, [["alif", "stuiter", ""]], "met een microfoon: %s" % oor)
		await _eind()

## Een kind dat niets doet op het tekenvlak: eerst zegt de letter wie hij is, en later zegt Stip het nog eens.
func test_een_leeg_tekenvlak() -> void:
	if await _bij_de_paal() and await _tot("alif_gieten", "schrijf"):
		await _wacht(func() -> bool: return "een_streep" in zinnen, "een streep")
		zinnen.clear()
		await _s(22.0)
		gelijk(zinnen, ["naam_alif", "een_streep"], "wat het hoort")
	await _eind()
