# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 22 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-5.md, in die volgorde, en niets dubbel.

const STAPPEN := ["begin", "mand", "letters", "chaa", "bel", "brug", "djisr", "zakt", "over", "hoop", "pad", "boven", "djaras", "touw", "mol", "spoor", "klaar"]
const ZINNEN := ["daar_boven_hangt_de_bel", "maar_de_brug_staat_omhoog", "rana_wie_zegt_mij_na", "de_berg_praat_terug", "de_berg_roept_mee", "die_kop_ken_je", "schrijf_hem_eens_op",
	"en_zijn_lichtje", "stip", "roep_zijn_naam", "hij_is_het_niet_wie_dan", "kijk_eens_naar_de_bel", "hij_heet_djiem", "hij_zegt_dj", "maak_je_lippen_rond", "roep_zijn_naam", "net_als_chaa", "lichtje_in_zijn_buik",
	"stip", "roep_zijn_naam", "chaa_boven_zijn_kop", "djiem_in_zijn_buik", "nu_weet_je_wie_hier_slaapt", "zijn_buik_blijft_lichtje_eronder", "en_zijn_lichtje", "stip", "nu_jij", "djisr_dat_is_een_brug",
	"rana_ik_sta_op_de_berg", "rana_het_staat_er", "djabal_dat_is_een_berg", "dit_is_een_hoopje", "rana_mijn_berg_loopt_weg", "er_graaft_daar_iemand", "daar_boven_hangt_de_bel", "en_zijn_lichtje",
	"stip", "raa_geen_hand_sien_alleen", "nu_jij", "djaras_dat_is_een_bel", "trek_maar_aan_het_touw", "trek_kort_en_dan_lang", "rana_ze_worden_wakker", "goudsmid_is_dit_mijn_winkel",
	"nee_dit_is_een_berg", "goudsmid_dan_ga_ik_weer", "waarom_gaat_hij_steeds_weg"]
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
	var stappen := await _volgt_de_hints(22)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, STAPPEN, "de stappen")
	gelijk(gezegd.filter(func(z: String) -> bool: return z != "die_komt_later"), ZINNEN, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk(groeten, ["groet:rana:anaa_hoenaa"], "en de groet")
	gelijk([Staat.tas, Staat.gegevens["thuis"].slice(-1)], [Staat.BEGIN[23]["tas"], ["djiem"]], "de broodmand is uit de tas, en Djiem is thuis")
	for w: String in ["djisr", "djabal", "djaras"]: waar(w in Staat.woorden(), "en het kind las %s: %s" % [w, Staat.woorden()])
