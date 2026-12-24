# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 9 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-2.md, in die volgorde, en niets dubbel. Alleen "Hé. Wie staat daar?" komt erbij: daar mag het kind op de pet tikken.

const ZINNEN := ["het_huis_is_nat", "wie_staat_daar", "nabil_post", "nabil_noera_woont_hier", "nabil_waar_woont_yara", "yara_je_kent_me_toch", "nabil_waar_staat_het", "borden_slapen_nog", "een_slaapt_er_nog",
	"wie_heeft_twee_onder", "yara_hoe_heet_jij", "yara_maar_hoe_heet_je", "hij_heet_jaa", "hij_zegt_j", "roep_zijn_naam", "een_bocht_en_een_kom", "en_zijn_jojos", "stip_stip", "jaa_is_thuis",
	"jaa_maakt_zich_smal", "jaa_geeft_daal_een_hand", "jad_een_hand", "nabil_dag_hand", "nu_yaras_naam", "taa_en_jaa_even_smal", "nabil_nu_staat_het_er",
	"nabil_waar_moet_het_in", "er_mist_nog_een_streepje", "boven_ra_onder_ri", "nu_lang_jaa_erachter", "jaa_maakt_lang", "nabil_rie_niet_op_het_pakje", "baried_dat_is_post",
	"nabil_stop_jij_het_erin", "nabil_klopt_precies", "noera_een_lantaarn", "yara_er_mist_een_letter", "nabil_zelf_kiezen"]

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var gezegd: Array[String] = []
	var hoor := func(id: String) -> void:
		var zin := id.trim_prefix("nl/").get_slice("-", 0)
		if id.begins_with("nl/") and (gezegd.is_empty() or gezegd[-1] != zin): gezegd.append(zin)
	Geluid.stem_klaar.connect(hoor)
	var stappen := await _volgt_de_hints(9)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, ["nat", "nabil", "wekken", "hand", "jaa", "wijzer", "yara", "toeter", "baried", "pakje", "bus", "cadeau", "klaar"], "de stappen")
	var eerste := {}                                      # "Stip! Stip!" klinkt bij elke letter met twee lichtjes: hier telt de eerste keer
	var rij := gezegd.filter(func(z: String) -> bool:
		if not z in ZINNEN or eerste.has(z): return false
		eerste[z] = true
		return true)
	gelijk(rij, ZINNEN, "de zinnen, in de volgorde van het verhaal")
	gelijk(gezegd.filter(func(z: String) -> bool: return not z in ZINNEN and not z in ["en_zijn_lichtjes", "kijk_naar_hun_lichtjes", "nu_jij", "die_komt_later"]), [], "en meer zegt er niemand")
