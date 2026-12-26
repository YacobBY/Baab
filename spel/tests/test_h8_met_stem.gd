# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 8 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-2.md, in die volgorde, en niets dubbel.

const ZINNEN := ["nu_slaapt_iedereen", "roep_je_planten_wakker", "tuinman_ik_sliep_niet", "noera_hier_staat_iets", "noera_een_berg", "yara_een_boot_op_zijn_kop", "tuinman_grote_bloempot", "er_springt_iets_uit_zee", "dat_is_dana",
	"hij_heet_daal", "hij_zegt_d", "roep_zijn_naam", "van_neus_over_rug", "plat_tot_haar_staart", "daal_is_thuis", "roep_zijn_naam", "tuinman_bloempot_met_ramen", "tuinman_zijn_bord_water", "het_ding_weet_het",
	"raa_zakt_daal_niet", "drie_letters_geen_hand", "nu_jij", "tuinman_daar_waar_dan", "niet_daar_een_huis", "tuinman_ik_zit_vast", "trek_hem_los", "tuinman_te_klein", "yara_mogen_wij_erin", "tuinman_jullie_passen", "noera_een_huis",
	"noera_waar_is_onze_koffer", "yara_mijn_jojos", "noera_geen_handdoek", "yara_twee_ramen", "noera_mag_mijn_naam", "waaw_heeft_een_kop", "noera_raa_allebei", "nu_jij", "yara_en_mijn_naam",
	"jouw_eerste_letter_slaapt", "tuinman_huis_heeft_een_naam", "nee_niet_het_huis", "tuinman_nu_groeit_het"]
const STAPPEN := ["wakker", "roepen", "ding", "punt", "daal_gieten", "klimop", "fluistert", "daar", "daar_lezen", "billen", "plop", "koffer", "ramen", "naam", "noeraa", "noeraa_lezen", "yara", "nat", "klaar"]

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var gezegd: Array[String] = []
	var hoor := func(id: String) -> void:
		var zin := id.trim_prefix("nl/").get_slice("-", 0)
		if id.begins_with("nl/") and (gezegd.is_empty() or gezegd[-1] != zin): gezegd.append(zin)
	Geluid.stem_klaar.connect(hoor)
	var stappen := await _volgt_de_hints(8)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, STAPPEN, "de stappen")
	gelijk(gezegd.filter(func(z: String) -> bool: return z in ZINNEN), ZINNEN, "de zinnen, in de volgorde van het verhaal")
	var erbij := gezegd.filter(func(z: String) -> bool: return not z in ZINNEN)
	gelijk(erbij.slice(0, 2), ["en_zijn_lichtje", "stip"], "bij Noen vraagt Stip naar zijn lichtje")
	waar(erbij.slice(2).all(func(z: String) -> bool: return z == "die_komt_later"), "en meer zegt er niemand: %s" % [erbij])
