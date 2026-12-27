# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 21 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-5.md, in die volgorde, en niets dubbel.

const STAPPEN := ["begin", "luik", "vinger", "opbord", "inkt", "baa", "zaaj", "slaap", "gans", "bord", "brood", "deur", "prik", "vlaggetje", "goed", "stuk", "dag", "mand", "klaar"]
const ZINNEN := ["ruik_jij_dat_ook", "het_ruikt_naar_verf", "nabil_ik_ben_de_eerste", "bakker_vers_brood", "nabil_dit_schrijft", "bakker_ik_bak_wat_er_staat", "hibr_dat_is_inkt", "bakker_legde_het_binnen", "lichtjes_konden_het_niet_vinden",
	"een_ken_je_roep_hem", "wie_hoort_bij_zayn", "bakker_ach", "er_ligt_iets_op_haar_kop", "hij_heet_chaa", "hij_zegt_ch", "achter_in_je_keel", "roep_zijn_naam", "eerst_zijn_kop_dan_zijn_buik", "en_zijn_lichtje", "stip", "chaa_is_thuis",
	"nu_het_bord_het_fluistert", "zijn_buik_blijft_lichtje_gaat_mee", "en_zijn_lichtje", "stip", "en_zijn_lichtje", "stip", "nu_jij", "choebz_dat_is_brood", "nabil_eerst_lezen_dan_happen", "bakker_er_hoort_een_vlaggetje_in",
	"stip_stip", "waar_hoort_dit_lichtje", "nu_jij", "chajr_dat_is_goed", "dat_zit_ook_in_goedemorgen", "nabil_dan_is_het_goed", "lekker_zegt_hij", "bakker_zoveel_brood", "bakker_vroeger_luidde_de_bel", "bakker_ik_hoor_hem_niet_meer", "wij_gaan_de_bel_luiden"]
const GROETEN := ["groet:bakker:sabaahoe_l_chajr", "groet:bakker:sabaahoe_l_chajr", "groet:nabil:ladhiedh"]
var groeten: Array[String] = []
var _was := ""

func _kijk_na(r: Regie) -> void:
	super(r)
	if r._spreekt.begins_with("groet:") and r._spreekt != _was: groeten.append(r._spreekt)
	_was = r._spreekt

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var gezegd: Array[String] = []
	var hoor := func(id: String) -> void:
		var zin := id.trim_prefix("nl/").get_slice("-", 0)
		if id.begins_with("nl/") and (gezegd.is_empty() or gezegd[-1] != zin): gezegd.append(zin)
	Geluid.stem_klaar.connect(hoor)
	var stappen := await _volgt_de_hints(21)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, STAPPEN, "de stappen")
	gelijk(gezegd.filter(func(z: String) -> bool: return z != "die_komt_later"), ZINNEN, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk(groeten, GROETEN, "en de groeten")
	gelijk([Staat.tas, Staat.gegevens["thuis"].slice(-1)], [Staat.BEGIN[22]["tas"], ["chaa"]], "de broodmand zit in de tas, en Chaa is thuis")
	for w: String in ["choebz", "chajr"]: waar(w in Staat.woorden(), "en het kind las %s: %s" % [w, Staat.woorden()])
