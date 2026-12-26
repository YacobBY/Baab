# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 6 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-2.md, in die volgorde, en niets dubbel.

const STAPPEN := ["boot_1", "koffer", "boot_2", "doek", "hut", "staart", "karretje", "rana", "raam", "tak", "toeter", "deur", "bord", "open", "thee", "rennen", "klaar"]
const ZINNEN := ["goedemorgen_nabil", "zusjes_komen_vandaag", "zie_je_die_bootjes", "noera_ik_ben_noera", "yara_ik_ben_yara", "noera_bij_oma", "yara_onze_koffer", "nabil_baba_komt_vanavond", "daar_wacht_er_nog_een",
	"wat_zit_eronder", "nabil_bankje_op_een_boot", "yara_voor_onze_hut", "nabil_waar_is_die_hut", "noera_die_zoeken_we_nog", "hoor_je_dat_rana", "wie_staat_daar", "rana_toeter_mee", "weet_baba_dat", "rana_niet_verder_vertellen",
	"rana_een_tuin", "er_is_iemand_thuis", "veeg_het_raam", "begin_groene_pijl", "een_theeblad", "stip_stip_twee_glazen", "die_ken_ik", "hij_heet_taa", "hij_zegt_t", "roep_zijn_naam", "taa_is_thuis",
	"iemand_in_die_bes", "hij_heet_waaw", "hij_zegt_w", "mond_rond", "roep_zijn_naam", "eerst_zijn_dikke_kop", "waaw_is_thuis", "roep_zijn_naam", "kijk_een_kleintje", "rana_alleen_maar_pfff",
	"kleintje_krult_zich_op", "krul_is_de_oe", "rana_net_een_koe", "waaw_maakt_lang", "nu_de_deur", "waaw_geen_hand", "en_zijn_lichtjes", "stip_stip", "nu_jij", "toet_moerbeien", "rana_ik_dacht_een_toeter",
	"wie_zijn_jullie_vraagt_hij", "tuinman_bezoek", "tuinman_niet_rennen", "waar_zijn_ze_nou"]
const GROETEN := ["groet:nabil:sabaahoe_l_chajr", "groet:zusjes:marhaban", "groet:zusjes:hajjaa", "groet:rana:anaa_hoenaa", "groet:tuinman:man_antoem", "groet:rana:anaa_ranaa", "groet:tuinman:ahlan_wasahlan"]
var groeten: Array[String] = []

func _kijk_na(r: Regie) -> void:
	super(r)
	if r._spreekt.begins_with("groet:") and (groeten.is_empty() or groeten[-1] != r._spreekt): groeten.append(r._spreekt)

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var gezegd: Array[String] = []
	var hoor := func(id: String) -> void:
		var zin := id.trim_prefix("nl/").get_slice("-", 0)
		if id.begins_with("nl/") and (gezegd.is_empty() or gezegd[-1] != zin): gezegd.append(zin)
	Geluid.stem_klaar.connect(hoor)
	var stappen := await _volgt_de_hints(6)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, STAPPEN, "de stappen")
	gelijk(gezegd.filter(func(z: String) -> bool: return z != "die_komt_later"), ZINNEN, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk(groeten, GROETEN, "en de groeten")
	gelijk([Staat.tas, Staat.gegevens["thuis"].slice(-2)], [["kwast", "briefje", "koffer"], ["taa", "waaw"]], "de koffer zit in de tas, en Taa en Waaw zijn thuis")
	gelijk(Staat.tekens(), ["streepje", "krul"], "en het kind kent de oe-krul")
