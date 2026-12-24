# SPDX-License-Identifier: GPL-3.0-or-later
extends H2Kind
## Een kind dat het anders doet dan het verhaal bedacht had, en alles waar het zomaar op tikt.

## Tikt ergens op en wacht tot het stil is. Geeft wat er klonk.
func _tik_en_luister(r: Regie, k: String) -> Array:
	r._zei_bij.clear()
	zei.clear()
	if not r.wereld.vlakken().has(k):
		fout("%s is hier niet te tikken" % k)
		return []
	r.wereld.tik(r.wereld.vlakken()[k].get_center())
	for i in 12:
		await beelden()
		_kijk_wat_er_klinkt(r)
		if r.bord != null and not "bord " + r.bord.woord in zei: zei.append("bord " + r.bord.woord)      # zonder wachten leest het zonder geluid; test_h2_echt.gd hoort het
	await _speel_door(func() -> bool: return r._spreekt == "" and r._tussendoor.is_empty() and r.bord == null, func(_r: Regie) -> bool: return true)
	return zei.duplicate()

## Wat er gebeurt bij een tik op iets leuks. [stuk, plek, waarop, wat er klinkt]
func test_waar_je_op_kunt_tikken() -> void:
	for q: Array in [
			["nabil", "kade", "ding:toren", ["de_lamp_is_uit"]],
			["nabil", "kade", "ding:stadsbord", ["zo_heet_de_stad", "lees_jij_later_voor"]],
			["nabil", "kade", "ding:sloep", ["ar/naam_baa", "ar/klank_baa"]],
			["nabil", "kade", "ding:kruk", ["kruk_van_nabil", "he_zijn_pet"]],
			["nabil", "plein", "ding:raambord", ["die_slapen_nog"]],
			["nabil", "plein", "ding:bakkerbord", ["die_slapen_nog"]],
			["nabil", "plein", "ding:fonteinbord", ["die_slapen_nog"]],
			["nabil", "plein", "ding:fontein", []],
			["nabil", "plein", "ding:nest", []],
			["nabil", "kade", "ding:poortbord", ["bord baab"]],
			["nest", "plein", "ding:deurbord", ["bord naab"]],
			["pet", "plein", "ding:deurbord", ["bord baab"]],
			["nest", "plein", "dier:nabil", ["nabil_maar_het_staat_er"]],
			["nest", "plein", "ding:raam", ["baba_kan_er_niet_uit"]],
			["pet", "plein", "ding:nest", ["ar/naam_noen"]],
			["pet", "plein", "dier:nabil", ["nabil_waar_is_mijn_pet"]],
			["pet", "plein", "uitgang:werkplaats", ["nabil_waar_is_mijn_pet"]]]:
		var r := await _bij(q[0])
		await _speel_door(func() -> bool: return r.wachten.wacht_nu and r.wachten._los == null and r._spreekt == "" and r._tussendoor.is_empty(), func(_r: Regie) -> bool: return true)
		if q[1] != r.reis.plek:
			await r.reis.ga(q[1])
			await beelden(3)
		if q[0] == "nest": r.praten.laatste = {"nabil": "nabil_maar_het_staat_er", "baba": "baba_kan_er_niet_uit"}
		if q[0] == "pet": r.praten.laatste = {"nabil": "nabil_waar_is_mijn_pet"}
		var af: Array = r.reis.klaar.duplicate()
		gelijk(await _tik_en_luister(r, q[2]), q[3], "%s op %s, bij %s" % [q[2], q[1], q[0]])
		gelijk(r.reis.klaar, af, q[2] + ": het verhaal gaat er niet van verder")
		await _klaar()

## Meteen door de poort, zonder de bootjes: dan zijn er geen bananen, en de bootjes wachten. Later tikt het kind op een zeil, en dan mag het dat alsnog roepen.
func test_zonder_de_bootjes() -> void:
	await _start("weg")                                       # het kind loopt weg voor het iets riep
	_h.speel(2)
	var weg := [false]
	await _speel_door(func() -> bool: return _h.regie.is_af("nabil"), func(r: Regie) -> bool:
		if r._stap == "roep_1" and not weg[0] and r._wacht["soort"] == "roep":
			weg[0] = true
			r.wereld.tik(r.wereld.vlakken()["uitgang:plein"].get_center() if r.wereld.vlakken().has("uitgang:plein") else Vector2.ZERO)
			if not r.wereld.vlakken().has("uitgang:plein"): r.wachten._door = "plein"      # ingezoomd op de zee zie je de poort niet; dan liep het al
			oor = "goed"
		return weg[0] and r.reis.plek == "kade")
	var r: Regie = _h.regie
	gelijk([Staat.heeft("bananen"), r.is_af("roep_1"), r.reis.haven.binnen], [false, false, {}], "geen bananen, en de bootjes wachten nog")
	await _speel_door(func() -> bool: return r.is_af("deur"))
	gelijk(r._wacht["wat"], "uitgang:kade", "Nabil vraagt om zijn pet, en die ligt op de kade")
	await r.reis.ga("kade")
	zei.clear()
	var b: Bootje = r.bootjes.filter(func(q: Bootje) -> bool: return q.letter == "baa")[0]
	r._tik_eerst(b.zeil(), false)
	await _speel_door(func() -> bool: return r.is_af("boot_baa"), func(_r: Regie) -> bool: return _r._wacht["soort"] == "tik")
	waar("roep_zijn_naam" in zei and "bananen_voor_nabil" in zei and Staat.heeft("bananen"), "nu komen de bananen: %s" % [zei])
	waar(not r.is_af("riep_alif") and not "daar_wacht_er_nog_een" in zei, "en Stip begint niet over het andere bootje")
	await _speel_door(func() -> bool: return r._stap == "klaar")
	waar(not Staat.heeft("bananen"), "die eet Nabil daarna op")
	await _klaar()

## Wie de pet al had hoeft er niet om terug: Nabil vraagt, en een tik is genoeg.
func test_de_pet_al_gevonden() -> void:
	for wanneer: String in ["in hoofdstukje 1", "aan het begin"]:
		await _start("goed")
		if wanneer == "in hoofdstukje 1": Staat.pak("pet")
		_h.speel(2)
		var getikt := [wanneer == "in hoofdstukje 1"]
		await _speel_door(func() -> bool: return _h.regie._stap == "klaar", func(r: Regie) -> bool:
			if not r.wachten.wacht_nu or r.reis.plek != "kade" or r._stap != "nabil": return false
			if not getikt[0]: r.wereld.tik(r.wereld.vlakken()["ding:kruk"].get_center())
			getikt[0] = true
			return not Staat.heeft("pet"))
		waar(not "pet_vinden" in _h.regie.stappen, wanneer + ": niet terug naar de kade")
		gelijk(_h.regie.stappen.count("pet"), 1, wanneer + ": en Nabil krijgt hem")
		gelijk(Staat.tas, ["thee", "kwast"], wanneer + ": hij zit niet meer in de tas")
		await _klaar()

## Nabil wacht op zijn pet. Heeft het kind bananen, dan eet hij die vast op, in een hap; daarna wacht hij nog.
func test_eerst_de_bananen() -> void:
	var r := await _bij("pet", ["bananen"])
	await _speel_door(func() -> bool: return r._spreekt == "" and r._tussendoor.is_empty() and r._wacht["soort"] == "tik", func(_r: Regie) -> bool: return true)
	gelijk(r._wacht["wat"], "uitgang:kade", "eerst de pet")
	r.wereld.tik(r.wereld.vlakken()["dier:nabil"].get_center())
	await beelden(20)
	gelijk([Staat.heeft("bananen"), r.is_af("pet"), r._wacht["wat"], r.reis.dieren["nabil"]["staplek"]], [false, false, "uitgang:kade", "nabil_opzij"], "op, en hij staat er nog")
	Staat.pak("pet")
	await _speel_door(func() -> bool: return r._stap == "klaar")
	gelijk(Staat.tas, ["thee", "kwast"], "en dan komt alles goed")
	await _klaar()

## Een dichte deur zegt waarom: eerst omdat het bord nog fout is. Is dat goed, dan gaat het om de pet van Nabil.
func test_de_deur_van_baba_is_dicht() -> void:
	for q: Array in [["nest", ["dicht_eerst_het_bord"]], ["pet", ["nabil_waar_is_mijn_pet"]]]:
		var r := await _bij(q[0])
		await _speel_door(func() -> bool: return r.wachten.wacht_nu and r.wachten._los == null and r._spreekt == "" and r._tussendoor.is_empty(), func(_r: Regie) -> bool: return true)
		zei.clear()
		r.wereld._tik_uitgang("werkplaats")
		await beelden(3)
		await _speel_door(func() -> bool: return r._spreekt == "" and r._tussendoor.is_empty(), func(_r: Regie) -> bool: return true)
		gelijk([zei, r.reis.plek], [q[1], "plein"], "bij " + q[0])
		await _klaar()

## Een bord dat licht geeft leest zichzelf voor als het kind erop tikt. Loopt het intussen weg, of doet het wat het verhaal vraagt, dan blijft er niets hangen. En wie op het bord
## tikt waar Nabil voor staat, tikt ook goed: dan begint hij te praten.
func test_een_bord_dat_voorleest() -> void:
	for q: Array in [["nest", "ding:deurbord", "uitgang:kade"], ["nest", "ding:deurbord", "ding:nest"]]:
		var r := await _bij(q[0])
		await _speel_door(func() -> bool: return r.wachten.wacht_nu and r.wachten._los == null and r._spreekt == "" and r._tussendoor.is_empty(), func(_r: Regie) -> bool: return true)
		r.wereld.tik(r.wereld.vlakken()[q[1]].get_center())
		await beelden(2)
		waar(r.bord != null, "het bord komt")
		var v: Dictionary = r.wereld.vlakken()
		r.wereld.tik(v[q[2]].get_center())
		await _speel_door(func() -> bool: return r.reis.plek == "kade" and r.bord == null if q[2] == "uitgang:kade" else r.is_af("nest"))
		gelijk(r.bord, null, "%s: het bord is weg" % q[2])
		waar(r.wereld.dier("maatje").visible, "%s: en Stip staat er weer" % q[2])
		await _speel_door(func() -> bool: return r._stap == "klaar")
		await _klaar()
	var r := await _bij("nabil")
	await _speel_door(func() -> bool: return r.wachten.wacht_nu and r.wachten._los == null and r._spreekt == "", func(_r: Regie) -> bool: return true)
	r.wereld.tik(r.wereld.vlakken()["ding:deurbord"].get_center())
	await beelden(3)
	await _speel_door(func() -> bool: return r.is_af("nabil"))
	await _klaar()

## Baba had het laatste woord, en het kind loopt door de poort. Praat er op de kade meteen iemand anders, dan is Baba er al niet meer: dat mag niets uitmaken.
func test_weg_als_baba_net_praatte() -> void:
	var r := await _bij("nest")
	await _speel_door(func() -> bool: return r.wachten.wacht_nu and r.wachten._los == null and r._spreekt == "" and r._tussendoor.is_empty(), func(_r: Regie) -> bool: return true)
	gelijk(await _tik_en_luister(r, "ding:raam"), ["baba_kan_er_niet_uit"], "hij roept nog eens")
	r.reis.aangekomen.connect(func(_plek: String) -> void: r.zeg("de_lamp_is_uit"), CONNECT_ONE_SHOT)      # in hetzelfde beeld waarin het plein weggaat
	await r.reis.ga("kade")
	await beelden(4)
	gelijk(r.reis.plek, "kade", "het kind is op de kade")
	await _klaar()
