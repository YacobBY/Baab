# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 33 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-7.md, in die volgorde, en niets dubbel. In de spelletjes doet dit kind niets: daar hoort het dus de hints.

const STAPPEN := ["begin", "tok", "zoemt", "raam", "dun", "zaa", "thuis", "kast", "doos", "bril", "ajn", "op", "baba", "halwaa", "snoep", "verder", "klaar"]
const ZINNEN := ["wachter_nabil_trekt_nog", "trommel_jij", "schrijf_de_dikke_taa", "wat_is_dat_bij_het_raam", "het_is_maar_een_hommel", "hij_zoemt_net_als_dhaal", "roep_dhaal_naar_beneden",
	"kijk_dit_is_taa_dik", "een_lichtje_erboven_dhaa_dik", "tong_tussen_je_tanden", "roep_zijn_naam", "en_zijn_stok", "lichtje_een_boven", "stip", "dhaa_dik_is_thuis", "wachter_dag_kast", "baba_ik_ben_geen_kast",
	"en_zijn_lichtje", "stip", "nu_jij", "naddhaara_dat_is_een_bril", "wachter_leeg_al_heel_lang", "waar_is_hij_dan", "wachter_daar_ben_je", "wachter_jij_schreef_dat_bord", "wachter_waar_is_mijn_snoepdoos", "roep_de_eerste_maar_wakker",
	"dit_is_jaa_lichtjes_slapen", "nu_zegt_hij_aa", "nu_jij", "alaa_dat_is_op", "baba_waar_zit_jij_op", "weer_zo_eentje", "nu_jij", "halwaa_dat_is_snoep", "nu_heb_ik_echt_een_ei", "wachter_nu_de_laatste_trap"]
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
	var stappen := await _volgt_de_hints(33)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, STAPPEN, "de stappen")
	gelijk(gezegd.filter(func(z: String) -> bool: return z != "die_komt_later"), ZINNEN, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk(groeten, ["groet:wachter:sjoekran"], "en de groet")
	gelijk([Staat.tas, Staat.gegevens["thuis"].slice(-1)], [Staat.BEGIN[34]["tas"], ["dhaa_dik"]], "de tas is zoals hoofdstukje 34 begint, en Zaa is thuis")
	for w: String in Staat.LEEST[33]: waar(w in Staat.woorden(), "en het kind las %s: %s" % [w, Staat.woorden()])
