# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 19 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-4.md, in die volgorde, en niets dubbel.

const STAPPEN := ["begin", "boten", "mand", "kleren", "puft", "hut", "hier", "rana", "zwem", "vraag", "eerste", "tweede", "wieishet", "om", "kater", "teen", "spetter", "avond", "toren", "klaar"]
const ZINNEN := ["rana_riep_hier", "letters_van_vandaag", "de_was", "en_zijn_lichtjes", "stip_stip_stip", "nu_jij", "thiejaab_dat_zijn_kleren", "wie_puft_daar", "hij_heet_haa", "hij_zegt_h", "blaas_op_je_hand", "roep_zijn_naam",
	"een_rondje_helemaal_dicht", "geen_lichtjes_helemaal_nieuw", "haa_is_thuis", "een_hand_dan_twee_rondjes", "nu_jij", "ik_ben_hier_dat_riep_ze", "rana_dat_is_mijn_zin", "rana_laat_maar_staan", "rana_ik_ga_zwemmen",
	"dat_vroeg_baba_ook_al", "nu_jij", "man_hoewa_wie_is_het", "waaw_of_jaa", "wie_er_eerst_uit_komt", "nu_jij", "hoewa_dat_is_hij", "daar_wacht_er_nog_een", "en_zijn_lichtjes", "stip_stip", "nu_jij", "hieja_dat_is_zij", "baba_ik_ben_het",
	"rana_dan_moet_het_er_staan", "twee_kuiltjes_rollen", "nu_jij", "hij_is_een_kater", "rana_katers_en_water", "baba_een_teen", "baba_het_valt_mee", "baba_binnen_te_warm", "baba_we_slapen_op_het_dak", "rana_jij_ook_baba",
	"hij_is_altijd_alleen", "weet_hij_waar_wij_zijn"]
const GROETEN := ["groet:rana:anaa_hoenaa", "groet:rana:man_hoewa"]
const WOORDEN := ["thiejaab", "anaa_hoenaa", "man_hoewa", "hoewa", "hieja", "hoewa_hirr"]
var groeten: Array[String] = []
var gezegd: Array[String] = []
var _was := ""

func _kijk_na(r: Regie) -> void:
	super(r)
	if r._spreekt != _was:
		if r._spreekt.begins_with("groet:"): groeten.append(r._spreekt)
		elif Zinnen.alle().has(r._spreekt): gezegd.append(r._spreekt)
	_was = r._spreekt

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var stappen := await _volgt_de_hints(19)
	gelijk(stappen, STAPPEN, "de stappen")
	gelijk(gezegd, ZINNEN, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk(groeten, GROETEN, "en wat Rana zelf in het Arabisch zegt")
	gelijk([Staat.tas, Staat.gegevens["thuis"].slice(-1)], [Staat.BEGIN[19]["tas"], ["haa"]], "de tas is zoals hij was, en Haa is thuis")
	for w: String in WOORDEN: waar(w in Staat.woorden(), "en het kind las %s: %s" % [w, Staat.woorden()])
