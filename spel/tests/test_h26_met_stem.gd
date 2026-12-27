# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 26 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-6.md, in die volgorde, en niets dubbel. In de spelletjes doet dit kind niets: daar hoort het dus de hints.

const STAPPEN := ["begin", "toren", "wakker", "poets", "haak", "adem", "haa", "schelpen", "poort", "open", "palm", "honing", "bijen", "rana", "zeil", "schaduw", "klaar"]
const ZINNEN := ["weet_je_nog_hoe_de_stad_heet", "vuurtoren_de_lamp_is_nog_uit", "wij_gaan_naar_de_toren", "baba_ik_zwaai_wel", "hij_zwaait_bijna_beneden", "eerst_het_bord_twee_ken_je_al", "en_die_in_het_midden",
	"baba_deze_haak_zit_vast", "hij_glimt_al_een_beetje", "dit_is_ook_een_haa", "eerst_de_haa_van_de_hut", "en_nu_de_diepe_haa", "je_keel_wordt_smal", "adem_maar_op_de_haak", "roep_zijn_naam",
	"een_streep_en_een_ronde_bocht", "geen_lichtje_nodig", "haa_dik_is_thuis", "schelpen_er_zit_een_klank_in", "twee_dezelfde_schelpen", "hint_een_bij_je_oor", "nu_jij", "bahr_dat_is_de_zee", "nabil_ik_breng_eten",
	"die_letters_ken_je_allemaal", "nachl_dat_zijn_palmbomen", "nabil_eentje_meer_kon_niet", "hier_zit_honing_in", "dat_lichtje_zit_los", "hint_kijk_naar_het_lichtje", "hint_zayn_wil_het_hebben", "nu_jij", "nahl_dat_zijn_bijen", "nabil_bijen_passen_beter",
	"rana_hier_een_zeil", "rana_ik_schreef_wie_er_vaart", "nu_jij", "nahnoe_hoenaa_wij_zijn_hier", "rana_ik_blijf_droog", "wie_klappert_daar_zo"]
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
	var stappen := await _volgt_de_hints(26)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, STAPPEN, "de stappen")
	gelijk(gezegd.filter(func(z: String) -> bool: return z != "die_komt_later"), ZINNEN, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk(groeten, ["groet:baba:sabaahoe_l_chajr"], "en de groet")
	gelijk([Staat.tas, Staat.gegevens["thuis"].slice(-1)], [Staat.BEGIN[27]["tas"], ["haa_dik"]], "de honingpot zit in de tas, zoals hoofdstukje 27 begint, en de diepe Haa is thuis")
	for w: String in Staat.LEEST[26]: waar(w in Staat.woorden(), "en het kind las %s: %s" % [w, Staat.woorden()])
