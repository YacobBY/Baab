# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 25 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-5.md, in die volgorde, en niets dubbel.

const HOORT := ["een_tafel_vol_brood", "baba_ik_draag_de_thee", "baba_je_blad_is_een_bord", "baba_ik_had_niets_anders", "slurf_schrijf_hem_maar", "roep_zijn_naam", "findjaan_dat_is_een_kopje",
	"weet_je_nog_de_eerste_dag", "toen_zei_ik_later", "nu_is_het_later", "hier_slaapt_er_een", "pak_de_gouden_verf", "niemand_zei_het_ooit_hardop", "manaara_een_vuurtoren", "zo_heet_deze_stad", "nabil_ik_woon_hier_al_zo_lang",
	"nabil_nu_weet_ik_waar", "en_de_lamp_is_uit", "op_zee_nog_donker", "nu_chaa", "nu_djiem", "nu_dhaal", "en_nu_faa", "twintig_bootjes_binnen", "bakker_van_ons_allemaal", "bakker_dat_mag_jij_kiezen", "baba_eerst_een_bord", "daal_geen_hand",
	"hadieja_dat_is_een_cadeau", "bakker_voor_wie_is_het", "hij_heeft_het_echt", "kijk_eens_naar_dat_lichtje", "elke_nacht_een_raam_lager", "baba_dan_is_hij_er_nooit", "wij_gaan_naar_hem_toe", "baba_over_zee_brr", "hoorde_je_dat_chajr", "slaap_lekker_arnab"]
const LICHTJES := ["en_zijn_lichtje", "stip", "stip_stip", "en_zijn_lichtjes", "nu_jij", "nog_twee_lichtjes_erboven", "lichtje_een_boven"]

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var gezegd: Array[String] = []
	var arabisch: Array[String] = []
	var hoor := func(id: String) -> void:
		var zin := id.trim_prefix("nl/").get_slice("-", 0)
		if id.begins_with("nl/") and (gezegd.is_empty() or gezegd[-1] != zin): gezegd.append(zin)
		if id.begins_with("ar/groet_") or id.begins_with("ar/woord_"): arabisch.append(id.trim_prefix("ar/"))
	Geluid.stem_klaar.connect(hoor)
	await _volgt_de_hints(25)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(gezegd.filter(func(z: String) -> bool: return z in HOORT), HOORT, "de zinnen, in de volgorde van het verhaal")
	gelijk(gezegd.filter(func(z: String) -> bool: return not z in HOORT and not z in LICHTJES), [], "en meer zegt er niemand")
	gelijk(arabisch.filter(func(g: String) -> bool: return g.begins_with("groet_")), ["groet_jaa_salaam_baba", "groet_manaara_baba", "groet_toesbihoena_alaa_chajr_baba"], "Baba drinkt, zegt hoe de stad heet, en zegt welterusten")
	waar(arabisch.count("woord_manaara") >= 3, "de naam van de stad: het bord, en de berg twee keer: %s" % [arabisch])
	gelijk([EigenBord.is_er("cadeau"), EigenBord.woord("cadeau")], [true, "hadieja"], "je eigen bordje hangt er")
	waar(Staat.heeft("belletje_toren"), "wie niet kiest geeft het aan de toren")
