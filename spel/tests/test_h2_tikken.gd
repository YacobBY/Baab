# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 2 in echte tijd: een kind dat tikt op wat het ziet, terwijl er iemand praat of een bord voorleest.

const NAAB := ["ar/naam_noen", "ar/naam_alif", "ar/naam_baa", "ar/stuk_naa", "ar/klank_baa", "ar/woord_naab"]
const OPMERKINGEN := ["die_slapen_nog", "dicht_eerst_het_bord", "nabil_waar_is_mijn_pet", "de_lamp_is_uit", "zo_heet_de_stad", "lees_jij_later_voor", "kruk_van_nabil", "he_zijn_pet"]

func _in_volgorde(alles: Array, wil: Array, wat: String) -> void:
	var i := 0
	for z: String in wil:
		var hier := alles.find(z, i)
		if hier < 0: return fout("%s: '%s' komt niet na '%s'. Er klonk: %s" % [wat, z, alles[maxi(0, i - 1)], alles.slice(maxi(0, i - 1), i + 14)])
		i = hier + 1

## Een kind dat iets anders aantikt zodra er iemand praat. Hoogstens twee opmerkingen tussen twee zinnen van het verhaal, geen een midden in de les van Noen, en het gesprek van Nabil en
## Baba blijft heel.
func test_overal_op_tikken() -> void:
	_met_microfoon("goed")
	await _in(2, H2Kind.stand("nabil", ["bananen"]))
	var laatst := [0, ""]
	await _tot("deur", "schrijf", func(r: Regie) -> void:
		if r._spreekt == laatst[1] or r._spreekt == "" or r._wacht["soort"] in ["schrijf", "tik"]: return
		laatst[0] += 1
		laatst[1] = r._spreekt
		r._zei_bij.clear()                                    # die telt op de klok van de computer, en hier gaat alles tien keer zo snel
		var k: String = ["ding:bakkerbord", "ding:fontein", "dier:nabil", "ding:raambord", "ding:deurbord", "dier:maatje", "ding:bankje"][laatst[0] % 7]
		if r.wereld.vlakken().has(k): _tik(r.wereld.get_global_transform() * r.wereld.vlakken()[k].get_center()))
	var rij := 0
	var meest := 0
	for z in zinnen:
		rij = rij + 1 if z in OPMERKINGEN else 0
		meest = maxi(meest, rij)
	waar(meest <= 2, "hoogstens twee opmerkingen achter elkaar: %s" % [zinnen])
	gelijk(zinnen.slice(zinnen.find("hij_heet_noen")).slice(0, 4), ["hij_heet_noen", "hij_zegt_n", "roep_zijn_naam", "naam_noen"], "de les blijft heel")
	_in_volgorde(zinnen, ["groet:nabil:marhaban", "hallo_nabil", "nabil_kan_niet_weg", "nabil_kijk_wat_hier_staat", "nabil_slagtand_twee", "nabil_ze_bedoelen_mij", "baba_mijn_deur", "baba_kan_er_niet_uit", "groet:nabil:aasif", "sorry_zegt_hij", "nabil_maar_het_staat_er"], "wat ze zeggen")
	await _tot("klaar")
	await _eind()

## Een tik op het bord van de deur: het leest zichzelf voor. Doet het kind intussen wat het verhaal vraagt, of loopt het weg, dan is het bord meteen weg, en praat er niemand door een ander heen.
func test_een_bord_leest_voor() -> void:
	for daarna: String in ["", "nest", "uitgang:kade"]:
		await _in(2, H2Kind.stand("nest"))
		var r: Regie = h.regie
		await _wacht(func() -> bool: return r.wachten.wacht_nu and r.wachten._los == null and not r.bezig() and r._tussendoor.is_empty(), "het verhaal wacht")
		stemmen.clear()
		_tik_op("deurbord")
		if await _wacht(func() -> bool: return r._bord_praat, "het bord leest voor"):
			if daarna == "":
				await _wacht(func() -> bool: return r.bord == null, "en gaat weer weg")
				gelijk(stemmen, NAAB, "de letters, de stukjes en het woord")
			else:
				if daarna == "nest": _tik_op(daarna)
				else: r.wereld._tik_uitgang("kade")               # de poort zit nu achter het bord: het konijn was al onderweg
				if daarna == "nest": await _wacht(func() -> bool: return "hij_heet_noen" in zinnen, "Noen")
				else: await _wacht(func() -> bool: return r.reis.plek == "kade" and not h._wisselt, "de kade")
				gelijk([r.bord, r._bord_praat], [null, false], "%s: het bord is weg" % daarna)
				gelijk(r._boven.get_children().filter(func(k: Node) -> bool: return (k is Bord or k is Plank) and not k.is_queued_for_deletion() and k.modulate.a > 0.5).size(), 0, "%s: er hangt niets meer" % daarna)
			await _wacht(func() -> bool: return r.wereld.dier("maatje") != null and r.wereld.dier("maatje").visible, "Stip staat er weer")      # als ze van haar plank af is
		await _eind()

## Terwijl Baba praat tikt het kind ergens anders. Het konijn loopt erheen, met Stip erachteraan, en bij de volgende zinnen staan ze weer bij Baba, goed in beeld.
func test_weglopen_terwijl_baba_praat() -> void:
	await _in(2, H2Kind.stand("baba"))
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r._spreekt == "hallo_baba", "Baba is er"):
		var jij: Node2D = r.wereld.dier("speler")
		var bij_baba: Vector2 = jij.voxel
		_tik(r.wereld.get_global_transform() * r.wereld.op_scherm(Vector2(121, 185)))      # de steeg, rechts boven in beeld
		await _wacht(func() -> bool: return jij.voxel.distance_to(bij_baba) > 20.0, "het konijn loopt weg")
		await _wacht(func() -> bool: return r._spreekt == "baba_mijn_leerling", "Baba praat door")
		var beeld := Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y)
		for id: String in ["speler", "maatje"]:
			var n: Node2D = r.wereld.dier(id)
			waar(beeld.has_point(r.wereld.op_scherm(n.vlak().get_center())), "%s is weer in beeld: %s" % [id, r.wereld.op_scherm(n.vlak().get_center())])
		waar(jij.voxel.distance_to(bij_baba) < 3.0, "en het konijn staat weer bij Baba: %s" % jij.voxel)
	await _eind()

## Nabil heeft zijn pet. Tikt het kind dan nog eens op hem, of op de deur van Baba, dan vraagt niemand er meer om.
func test_hij_vraagt_niet_om_wat_hij_al_heeft() -> void:
	for wat: String in ["dier:nabil", "uitgang:werkplaats"]:
		await _in(2, H2Kind.stand("pet", ["pet"]))
		var r: Regie = h.regie
		if await _wacht(func() -> bool: return r.wachten.wacht_nu and not r.bezig() and r._tussendoor.is_empty(), "Nabil vraagt om zijn pet"):
			_tik_op("dier:nabil")
			await _wacht(func() -> bool: return r.wereld.dier("nabil") != null and r.wereld.dier("nabil").plaat == "nabil", "hij heeft hem")
			zinnen.clear()
			if wat == "dier:nabil":
				await _s(0.4)                                 # het beeld komt nog dichterbij
				_tik_op(wat)
			else: r.wereld._tik_uitgang("werkplaats")
			await _tot("baba")
			waar(zinnen.has("dank_je_zegt_hij") and not zinnen.has("nabil_waar_is_mijn_pet"), "%s: %s" % [wat, zinnen])
		await _eind()

## Staat er deur op het bord, dan roept Baba bij een tik op zijn raam niet meer dat hij er niet uit kan.
func test_baba_kan_er_weer_uit() -> void:
	var stand := H2Kind.stand("deur")
	stand["af"].append("puntje")
	_met_microfoon("goed")
	await _in(2, stand)
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r.is_af("puntje") and r._stap == "deur" and not r.les() and r._spreekt == "groet:nabil:aasif", "Nabil snapt het"):
		waar(Rect2(Vector2.ZERO, r.wereld.size).has_point(r.wereld.vlakken()["ding:raam"].get_center()), "het raam is te zien")
		_tik_op("raam")
		await _tot("pet_vinden")
		waar(not zinnen.has("baba_kan_er_niet_uit"), "%s" % [zinnen])
	await _eind()
