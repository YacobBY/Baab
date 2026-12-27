# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 34 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-7.md, in die volgorde, en niets dubbel.

const STAPPEN := ["donker", "lijn", "pijl", "trap", "boven", "muur", "briefje", "haken", "haakje", "aai", "wie", "noeqta", "deur", "daad", "goud", "klaar"]
const ZINNEN := ["zafir_geeft_licht", "schrijf_dhaa_dik_dan_komt_hij", "en_zijn_lichtje", "stip", "roep_zijn_naam", "wachter_er_loopt_iets_mee", "nu_jij", "chatt_dat_is_een_lijn", "baba_zo_durf_ik_wel",
	"nu_jij", "vogeltje_onder_alif", "ilaa_dat_is_naar", "wachter_de_deur_van_de_lamp", "wachter_een_letter_ging_eraf", "wachter_de_lamp_ging_uit", "wachter_het_woord_weet_ik_nog",
	"wachter_een_lichtje_of_niet", "hint_op_je_tas", "wachter_mijn_papiertje", "wachter_toen_durfde_ik_niet", "dat_vergeet_iedereen_weleens", "wachter_hangt_zijn_bordje_op", "ik_heb_geen_bordje",
	"nog_nooit_een_gehad", "gewoon_een_stip", "wachter_dan_weet_ik_jouw_woord", "en_zijn_lichtje", "stip", "en_zijn_lichtjes", "stip_stip", "en_zijn_lichtjes", "stip_stip", "nu_jij",
	"noeqta_dat_ben_ik", "dicht_er_mist_een_letter", "klinkt_als_daal_maar_dik", "daar_is_de_laatste_letter", "dit_is_saad", "een_lichtje_erboven_daad", "roep_zijn_naam", "lichtje_een_boven",
	"er_komt_geen_lichtje", "er_staat_wat_ik_ben", "ik_ben_een_puntje", "stip", "klein_is_niet_niks", "daad_is_thuis", "wachter_met_een_lichtje"]
var zei: Array[String] = []
var _was := ""

func _kijk_na(r: Regie) -> void:
	super(r)
	if r._spreekt != _was and r._spreekt != "" and not r._spreekt.contains("klank_") and not r._spreekt.contains("naam_"): zei.append(r._spreekt)
	_was = r._spreekt

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var stappen := await _volgt_de_hints(34)
	gelijk(stappen, STAPPEN, "de stappen")
	gelijk(zei.filter(func(z: String) -> bool: return not ":" in z and not z.begins_with("stuk_")), ZINNEN, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk(zei.filter(func(z: String) -> bool: return ":" in z), ["groet:wachter:man_anti", "fluister:noeqta:"], "de vraag van de wachter, en het lege bordje")
	gelijk([Staat.tas, Staat.gegevens["thuis"].size(), Staat.gegevens["thuis"].slice(-1)], [["boekje", "kwast", "briefje_daad", "lampje"], 28, ["daad"]], "het briefje is helemaal van goud, en alle achtentwintig letters zijn thuis")
	for w: String in ["chatt", "ilaa", "noeqta"]: waar(w in Staat.woorden(), "en het kind las %s: %s" % [w, Staat.woorden()])
