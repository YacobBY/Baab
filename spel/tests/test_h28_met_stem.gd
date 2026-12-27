# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 28 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-6.md, in die volgorde, en niets dubbel.

const STAPPEN := ["begin", "kist", "letters", "berg", "luister", "haa", "habl", "sleutel", "fataha", "touw", "boot", "zwaai", "bult", "oog", "woord", "slap", "bordje", "met", "sleep", "spelen", "grijs", "klaar"]
const ZINNEN := ["nabil_iets_heel_groots", "nabil_achter_de_lijn_blijven", "nabil_lees_het_maar_zachtjes", "wie_staat_erop", "roep_zijn_naam", "nu_is_het_bord_wakker", "djabal_die_ken_je_al", "nabil_een_hele_berg", "nabil_laat_je_hem_eruit",
	"de_kist_zegt_iets_anders", "wie_hoor_je_schrijf_hem", "habl_dat_is_touw", "nabil_een_touw_kan_ik_tillen", "die_letters_ken_je_allemaal", "fataha_hij_deed_open", "nabil_met_mijn_ogen_dicht", "qamar_en_wie_trekt_er_nu",
	"een_oog_er_kijkt_iemand", "hij_heet_ajn", "knijp_even_in_je_keel", "zeg_eens_aaa", "roep_zijn_naam", "een_klein_boogje_dan_een_groot", "geen_lichtje_ajn_is_thuis", "zijn_naam_is_ook_een_woord", "vooraan_alleen_kleine_boogje",
	"nu_jij", "ajn_dat_is_een_oog", "qamar_of_hij_mee_mag", "dan_zetten_wij_met_erop", "achteraan_is_hij_dicht", "nu_jij", "ma_a_met_ons_mee", "jij_mag_sturen", "hint_kijk_naar_het_water", "hint_je_vinger_voor_de_walvis", "ze_geven_elkaar_een_hand", "waar_is_de_toren_gebleven"]
var groeten: Array[String] = []
var zei: Array[String] = []
var _was := ""

func _kijk_na(r: Regie) -> void:
	super(r)
	if r._spreekt != _was:
		if r._spreekt.begins_with("groet:"): groeten.append(r._spreekt)
		elif Zinnen.alle().has(r._spreekt): zei.append(r._spreekt)
	_was = r._spreekt

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var stappen := await _volgt_de_hints(28)
	gelijk(stappen, STAPPEN, "de stappen")
	gelijk(zei, ZINNEN, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk(groeten, ["groet:ooievaar:hajjaa"], "en de groet van Qamar")
	gelijk([Staat.tas, Staat.gegevens["thuis"].slice(-1)], [Staat.BEGIN[28]["tas"], ["ajn"]], "de tas is zoals hij was, en Ajn is thuis")
	for w: String in ["djabal", "habl", "fataha", "ajn_oog", "ma_a"]: waar(Staat.woorden().any(func(q: Variant) -> bool: return str(q[0] if q is Array else q) == w), "en het kind las %s" % w)
