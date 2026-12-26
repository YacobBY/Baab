# SPDX-License-Identifier: GPL-3.0-or-later
extends H2Kind
## Een kind dat alles meteen goed roept.

const VERHAAL := ["poort_is_open", "roep_eerst_de_bootjes", "ar/naam_baa", "bananen_voor_nabil", "daar_wacht_er_nog_een", "ar/naam_alif", "kist_met_niks",
	"groet:nabil:marhaban", "hallo_nabil", "nabil_kan_niet_weg", "nabil_kijk_wat_hier_staat", "nabil_slagtand_twee", "nabil_ze_bedoelen_mij",
	"zie_je_dat_raam", "baba_mijn_deur", "baba_kan_er_niet_uit", "groet:nabil:aasif", "sorry_zegt_hij", "nabil_maar_het_staat_er",
	"hij_heet_noen", "hij_zegt_n", "ar/klank_noen", "roep_zijn_naam", "ar/naam_noen", "giet_hem_vol_nest", "en_zijn_ei", "stip", "noen_is_thuis",
	"overal_slapen_letters", "roep_ze_wakker", "ar/naam_baa", "ar/naam_alif", "noen_schrijf_je_groot", "en_zijn_lichtje", "stip", "roep_zijn_naam", "ar/naam_noen", "ar/klank_noen",
	"hier_hoort_baa", "en_zijn_lichtje", "stip", "ar/klank_baa", "ar/stuk_baa", "nu_jij", "nabil_baab_een_deur", "nabil_niet_mij", "groet:nabil:aasif", "nabil_waar_is_mijn_pet",
	"he_zijn_pet", "groet:nabil:sjoekran", "dank_je_zegt_hij",
	"wie_staat_daar", "groet:baba:marhaban", "hallo_baba", "baba_wie_schreef_die_baa", "die_daar_is_nieuw", "baba_nieuw", "baba_mij_kennen_ze", "baba_mijn_leerling", "baba_jouw_kwast", "baba_en_verf", "groet:rana@weg:anaa_hoenaa", "baba_rana_waar"]

func test_van_begin_tot_eind() -> void:
	var u := await _speel_2("goed")
	gelijk(u["vroeg"], [["naam_baa", "naam_alif"], ["naam_alif"], ["naam_noen"], ["naam_baa"], ["naam_alif"], ["naam_noen"], ["woord_baab"]], "zeven keer luistert het oor; bij de bootjes mag het kind kiezen")
	gelijk(u["telt"]["schrijf_keer"], 3.0, "drie keer schrijven")
	gelijk([u["schreef"]["noen"]["gleuf"], u["schreef"]["noen"]["pijlen"], u["schreef"]["baa"]["gleuf"], u["telt"]["lees_stem"]], [1, 1, 1, 1.0], "Noen in de gleuf en op de muur, het tandje van Baa, en het woord gelezen")
	gelijk([u["tas"], u["thuis"], u["klaar"]], [["thee", "kwast"], ["baa", "alif", "noen"], [2]], "de verf is voor Baba, de bananen zijn op, en het kind heeft een kwast")
	gelijk([u["nabil"]["plaat"], u["nabil"]["plek"], u["nabil"]["staplek"]], ["nabil@kruk", "kade", "nabil_kruk"], "Nabil zit weer op zijn kruk, met zijn pet op")
	var i := 0
	for z: String in VERHAAL:                                # in deze volgorde; er mag iets tussen zitten
		var hier: int = u["zei"].find(z, i)
		if hier < 0:
			fout("'%s' klinkt niet na '%s': %s" % [z, u["zei"][maxi(0, i - 1)], u["zei"].slice(i, i + 12)])
			break
		i = hier + 1

## Roept het kind eerst Alif, dan vaart die eerst binnen. Ze komen toch allebei.
func test_het_andere_bootje_eerst() -> void:
	await _start("goed")
	Oor.set_script(load("res://tests/kind_oor.gd"))
	Oor.antwoorden = ["goed:naam_alif"]
	_h.speel(2)
	var riep := []
	var tot := func() -> bool: return _h.regie.is_af("nabil")
	await _speel_door(tot, func(r: Regie) -> bool:
		if r._stap.begins_with("boot_") and not r._stap in riep: riep.append(r._stap)
		return false)
	gelijk(riep, ["boot_alif", "boot_baa"], "eerst Alif, en dan Baa")
	gelijk([Staat.heeft("bananen"), _h.regie.reis.haven.binnen.keys()], [true, ["kade/alif", "kade/baa"]], "de bananen komen ook")
	await _klaar()
