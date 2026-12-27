# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 20 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-4.md, in die volgorde, en niets dubbel.

const STAPPEN := ["wand", "winkel", "trap", "boven", "lucht", "lucht_sjien", "lucht_thaa", "lucht_zaaj", "lucht_haa", "zoekt", "verf", "bord", "bord_lezen", "hangt", "aan", "zwaait", "slapen", "nacht", "klaar"]
const ZINNEN := ["nacht_en_nog_steeds_warm", "baba_bijna_wakker", "een_bord_mist_nog_haa", "daar_slaapt_een_tekentje", "tik_maar_op_dat_bord", "dit_teken_twee_kuiltjes", "nu_jij", "doekkaan_een_winkeltje", "baba_naar_het_dak", "baba_ik_slaap_hier",
	"op_zee_nog_donker", "nu_sjien", "en_zijn_lichtjes", "stip_stip_stip", "nu_thaa", "en_zijn_lichtjes", "stip_stip_stip", "nu_zaaj", "en_zijn_lichtje", "stip", "en_nu_haa", "zestien_bootjes_binnen", "misschien_zoekt_hij_ons",
	"baba_er_moet_een_bord_komen", "wat_roept_rana_altijd", "baba_kies_een_kleur", "en_zijn_lichtje", "stip", "nu_jij", "hoenaa_dat_is_hier", "baba_jij_loopt_op_het_dak", "baba_niet_verder_vertellen",
	"tik_op_je_bord_dan_gaat_het_aan", "hij_zwaait_naar_ons", "maar_hij_is_lief", "slaap_lekker_arnab"]
const GROETEN := ["groet:baba:jaa_salaam", "groet:rana:anaa_hoenaa", "groet:baba:man_hoewa", "groet:baba:toesbihoena_alaa_chajr"]
var groeten: Array[String] = []
var gezegd: Array[String] = []
var _was := ""

## Niet elke zin van deze nacht was al ingesproken toen dit geschreven werd: daarom telt wat er gezegd wordt, en niet wat er klinkt.
func _kijk_na(r: Regie) -> void:
	super(r)
	if r._spreekt == _was: return
	_was = r._spreekt
	if _was.begins_with("groet:"): groeten.append(_was)
	elif not Zinnen.van(_was).is_empty() and (gezegd.is_empty() or gezegd[-1] != _was): gezegd.append(_was)

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var stappen := await _volgt_de_hints(20)
	gelijk(stappen, STAPPEN, "de stappen")
	gelijk(gezegd, ZINNEN, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk(groeten, GROETEN, "en de groeten")
	gelijk([Staat.tas, Staat.gegevens["thuis"].size()], [Staat.BEGIN[20]["tas"], 16], "de tas is zoals hij was, en zestien letters zijn thuis")
	gelijk([EigenBord.is_er("hier"), EigenBord.woord("hier")], [true, "hoenaa"], "het bord dat het kind schilderde is bewaard")
	for w: String in ["doekkaan", "hoenaa"]: waar(w in Staat.woorden(), "en het kind las %s: %s" % [w, Staat.woorden()])
