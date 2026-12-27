# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 23 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-5.md, in die volgorde, en niets dubbel.

const STAPPEN := ["begin", "winkel", "spons", "trapje", "plons", "dana", "bord", "streepje", "op", "kaartje", "goud", "bril", "wat", "thuis", "potje", "pet", "klaar"]
const ZINNEN := ["het_spoor_begint_hier", "hallo_is_er_iemand", "zijn_lamp_brandt_nog", "een_bootje_is_dichtbij", "een_spons_die_neem_ik_mee", "de_andere_is_ver", "en_zijn_lichtje", "stip", "roep_zijn_naam", "o_nee_zijn_gouden_bal", "dana_heeft_zij_hem",
	"dit_is_daal", "met_een_lichtje_dhaal", "steek_je_tong_uit", "en_nu_zoemen", "roep_zijn_naam", "en_de_gouden_bal", "stip", "dhaal_is_thuis", "nu_is_het_bord_wakker", "dhahaba_hij_ging_weg", "goudsmid_dus_ga_ik", "daarom_blijft_hij_nooit_thuis",
	"hij_stopt_bij_b", "dat_streepje_is_te_veel", "nu_jij", "dhahab_dat_is_goud", "waar_ben_ik_vraagt_hij", "goudsmid_alleen_maar_zand", "goudsmid_aan_alles_een_kaartje", "een_heel_klein_alifje", "klein_is_niet_niks", "dhaal_geen_hand",
	"en_zijn_lichtje", "stip", "haadhaa_dat_is_dit", "goudsmid_dit_en_dit", "maar_wat_is_dit_dan", "goudsmid_dit_is_goud", "mag_jouw_bril_schoon", "dat_past_schuif_maar", "nu_jij", "maadhaa_dat_is_wat",
	"goudsmid_wat_een_mooie_winkel", "goudsmid_een_potje_gouden_verf", "goudsmid_bewaar_het", "de_pet_van_nabil"]
const GROETEN := ["groet:goudsmid:ajna_anaa", "groet:goudsmid:maadhaa", "groet:goudsmid:sjoekran"]
var groeten: Array[String] = []
var gezegd: Array[String] = []
var _was := ""

func _kijk_na(r: Regie) -> void:
	super(r)
	if r._spreekt != _was and r._spreekt.begins_with("groet:"): groeten.append(r._spreekt)
	elif r._spreekt != _was and Zinnen.alle().has(r._spreekt): gezegd.append(r._spreekt)
	_was = r._spreekt

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var stappen := await _volgt_de_hints(23)
	gelijk(stappen, STAPPEN, "de stappen")
	gelijk(gezegd.filter(func(z: String) -> bool: return not z in ["hint_kijk_naar_het_bord", "hint_het_laatste_streepje"]), ZINNEN, "de zinnen (vegen doet dit kind niet: dan komt de hint), in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk(groeten, GROETEN, "en de groeten")
	gelijk([Staat.tas, Staat.gegevens["thuis"].slice(-1)], [Staat.BEGIN[24]["tas"], ["dhaal"]], "de spons is bij de goudsmid, de gouden verf is van jou, en Dhaal is thuis")
	for w: String in ["dhahaba", "dhahab", "haadhaa_dhahab", "maadhaa"]: waar(w in Staat.woorden(), "en het kind las %s: %s" % [w, Staat.woorden()])
