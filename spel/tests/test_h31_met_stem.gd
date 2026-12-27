# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 31 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-7.md, in die volgorde, en niets dubbel. In de spelletjes doet dit kind niets.

const STAPPEN := ["begin", "bootjes", "deur", "open", "hij", "tree", "duwtje", "mand", "mee", "lampje", "dun", "slak", "saad", "daad", "zomer", "sajf", "kamer", "boven", "klaar"]
const ZINNEN := ["wat_een_mist", "baba_is_mee", "baba_zijn_we_er_al", "daar_zijn_twee_bootjes", "dicht_eerst_het_bord", "geen_nieuwe_letter", "boerdj_dat_is_een_toren", "wachter_ik_kwam_hulp_halen", "jij_zwaaide_naar_ons",
	"wachter_jij_riep_wie_ben_jij", "wachter_nu_weet_ik_het_antwoord", "hij_is_de_wachter", "waarom_is_de_lamp_uit", "wachter_dat_moet_je_boven_zien", "nabil_dit_duurt_te_lang", "wachter_neem_mijn_lampje_mee",
	"hint_een_rondje_met_je_vinger", "het_liedje_is_nog_niet_af", "nog_vier_ruitjes_donker", "hallo_in_de_toren", "de_toren_praat_terug", "roep_sien_naar_boven", "dat_klonk_niet_als_sien", "kijk_een_slak", "hij_heet_saad",
	"hij_zegt_ook_s", "een_ei_in_je_mond", "roep_zijn_naam", "eerst_zijn_huisje", "geen_lichtjes_saad_is_thuis", "dat_is_sabir", "hij_is_de_laatste", "en_zijn_lichtje", "stip", "nu_jij", "sajf_dat_is_de_zomer", "baba_lekker_warm",
	"wachter_mijn_zomerkamer", "regent_het_binnen"]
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
	var stappen := await _volgt_de_hints(31)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, STAPPEN, "de stappen")
	gelijk(gezegd.filter(func(z: String) -> bool: return z != "die_komt_later"), ZINNEN, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk(groeten, ["groet:nabil:sabaahoe_l_chajr", "groet:wachter:marhaban", "groet:wachter:anaa_haaris"], "en de groeten")
	gelijk([Staat.tas, Staat.gegevens["thuis"].slice(-1)], [Staat.BEGIN[32]["tas"], ["saad"]], "het lampje zit in de tas, zoals hoofdstukje 32 begint, en Saad is thuis")
	for w: String in Staat.LEEST[31]: waar(w in Staat.woorden(), "en het kind las %s: %s" % [w, Staat.woorden()])
