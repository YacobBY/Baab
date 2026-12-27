# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 16 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-4.md, in die volgorde, en niets dubbel.

const STAPPEN := ["begin", "pan", "moenier", "schep", "druppels", "water", "pot", "thee", "schenk", "zee", "poort", "zon", "open", "hoed", "klaar"]
const ZINNEN := ["pff_heel_erg_warm", "hoorde_je_dat_noer", "baba_zo_n_dorst", "hoor_je_die_pan", "die_ken_je_roep_hem", "wie_hoort_bij_moenier", "die_lijkt_op_sien", "baba_schep_jij_water", "dit_is_sien",
	"met_drie_lichtjes_sjien", "roep_zijn_naam", "eerst_de_pan", "en_nu_drie_lichtjes", "stip_stip_stip", "oude_letter_nieuwe_lichtjes", "sjien_is_thuis", "baba_niets_op_mijn_pot", "baba_eerst_lezen", "tik_op_de_pot",
	"de_pan_blijft_hier", "en_zijn_lichtjes", "stip_stip_stip", "alif_geen_hand_jaa_alleen", "en_zijn_lichtjes", "stip_stip", "nu_jij", "sjaaj_dat_is_thee", "nabil_hete_thee", "baba_juist_koel", "nabil_ik_wil_naar_zee",
	"nabil_dus_wacht_ik", "dan_zetten_wij_het_erop", "de_eerste_heeft_lichtjes", "en_zijn_lichtjes", "stip_stip_stip", "nu_jij", "sjams_dat_is_de_zon", "nabil_dan_wil_ik_een_hoed", "au_heet_zand", "wie_zucht_daar"]
const GROETEN := ["groet:baba:sabaahoe_l_chajr", "groet:nabil:sabaahoe_n_noer", "groet:baba:jaa_salaam", "groet:nabil:sjoekran"]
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
	var stappen := await _volgt_de_hints(16)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, STAPPEN, "de stappen")
	gelijk(gezegd.filter(func(z: String) -> bool: return z != "die_komt_later"), ZINNEN, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk(groeten, GROETEN, "en de groeten")
	gelijk([Staat.tas, Staat.gegevens["thuis"].slice(-1)], [Staat.BEGIN[16]["tas"], ["sjien"]], "de tas is zoals hij was, en Sjien is thuis")
	for w: String in ["sjaaj", "sjams"]: waar(w in Staat.woorden(), "en het kind las %s: %s" % [w, Staat.woorden()])
