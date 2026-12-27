# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 32 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-7.md, in die volgorde, en niets dubbel. (Dit kind raakt de plank niet aan: dan zegt Stip dat hij kan rijden.)

const STAPPEN := ["regen", "spoor", "tik", "trommel", "duet", "dik", "druppels", "roep", "matar", "nat", "luikje", "qitt", "droog", "zon", "klaar"]
const ZINNEN := ["het_regent_het_raam_staat_open", "baba_nu_ben_ik_wakker", "wachter_daar_ben_ik_weer", "sabir_hoe_kom_jij_hier", "zijn_spoor_gaat_weg", "roep_zijn_naam", "tik_dat_is_taa", "roep_hem_naar_boven", "wie_doet_daar_tok",
	"hij_heet_ook_taa", "weer_met_een_ei", "roep_zijn_naam", "eerst_de_trommel_dan_de_stok", "en_zijn_stok", "geen_lichtjes_wel_een_stok", "taa_dik_is_thuis", "op_het_glas_wordt_alles_dun", "op_de_trommel_wordt_alles_dik",
	"hint_rijd_met_de_plank", "wachter_dan_trommel_ik", "baba_het_weet_niet_dat_het_regent", "er_slapen_letters_op_zijn_bord", "hij_houdt_er_twee_vast", "nu_jij", "matar_dat_is_regen", "baba_daar_wil_ik_in", "tt_dat_klinkt_dik", "en_zijn_lichtjes",
	"stip_stip", "nu_jij", "qitt_dat_is_een_kat", "baba_een_kat_dat_ben_ik", "baba_drie_borden_heb_ik_nu", "wie_zoemt_daar_zo_dik"]

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var gezegd: Array[String] = []
	var hoor := func(id: String) -> void:
		var zin := id.trim_prefix("nl/").get_slice("-", 0)
		if id.begins_with("nl/") and (gezegd.is_empty() or gezegd[-1] != zin): gezegd.append(zin)
	Geluid.stem_klaar.connect(hoor)
	var stappen := await _volgt_de_hints(32)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, STAPPEN, "de stappen")
	gelijk(gezegd.filter(func(z: String) -> bool: return z != "die_komt_later"), ZINNEN, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk([Staat.tas, Staat.gegevens["thuis"].slice(-1)], [Staat.BEGIN[32]["tas"], ["taa_dik"]], "de tas is zoals hij was, en de dikke Taa is thuis")
	for w: String in ["matar", "qitt"]: waar(w in Staat.woorden(), "en het kind las %s: %s" % [w, Staat.woorden()])
