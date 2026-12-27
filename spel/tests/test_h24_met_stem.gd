# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 24 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-5.md, in die volgorde, en niets dubbel.

const STAPPEN := ["begin", "dhaal", "lekker", "strooien", "fff", "kist", "pet", "slurf", "faa", "bord", "fie", "fiel", "moe", "slaapt", "vraag", "vlag", "naam", "winkel", "avond", "klaar"]
const ZINNEN := ["bakker_daar_is_mijn_schrijver", "bakker_er_mist_nog_een_brood", "dana_schrijf_hem_maar", "en_zijn_lichtje", "stip", "bakker_deze_is_om_te_lezen", "ladhiedh_dat_is_lekker",
	"bakker_strooi_jij_de_lichtjes", "boven_onder_of_in_zijn_buik", "bakker_wie_is_dat_nou", "wie_blaast_daar", "nabil_wat_doe_jij_daarin", "nabil_een_nieuw_bord", "nabil_maar_er_staat_iets", "nabil_heet_dit_brood", "kijk_goed_naar_zijn_slurf",
	"hij_heet_faa", "hij_zegt_f", "blaas_maar_mee", "roep_zijn_naam", "eerst_zijn_kop_dan_zijn_slurf", "lichtje_een_boven", "stip", "faa_is_thuis", "en_zijn_lichtje", "stip", "nu_jij", "fie_dat_is_in",
	"nabil_dus_ging_ik_ergens_in", "bakker_in_mijn_kist", "dit_bord_is_nog_niet_af", "nu_jij", "fiel_dat_is_een_olifant", "nabil_ik_heb_drie_borden", "wie_is_dat_roep_hem", "taa_is_moe", "nu_slaapt_hij",
	"zo_heet_hij_als_hij_slaapt", "zeg_het_heel_zachtjes", "een_rondje_twee_lichtjes", "nog_twee_lichtjes_erboven", "stip_stip_ssst", "nabil_waar_is_jouw_bord", "bakker_alleen_mijn_brood",
	"hij_slaapt_altijd_achteraan", "chajra_wie_is_dat", "bakker_chaira_zo_heet_ik", "bakker_bijna_vergeten", "chaa_de_eerste_van_jouw_naam", "bakker_pas_jij_op_de_winkel", "hoor_je_de_bel", "bakker_alles_verkocht", "bakker_deze_is_voor_jou", "bakker_vanavond_op_de_kade", "op_de_kade_hangt_nog_een_bord", "weet_je_het_nog_dat_grote"]
const GROETEN := ["groet:bakker:marhaban", "groet:noera:sjoekran", "groet:goudsmid:sjoekran"]      # en twee van de drie klanten hebben een dankjewel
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
	var stappen := await _volgt_de_hints(24)
	gelijk(stappen, STAPPEN, "de stappen")
	for z: String in ZINNEN: waar(z in gezegd, "%s wordt gezegd: %s" % [z, gezegd])
	gelijk(gezegd.filter(func(z: String) -> bool: return not z in ZINNEN), [], "en meer zegt er niemand")
	var rij := gezegd.duplicate()
	for z: String in ZINNEN:
		var i := rij.find(z)
		if i < 0: fout("%s komt te vroeg of te laat" % z)
		else: rij = rij.slice(i + 1)
	gelijk(groeten, GROETEN, "en de groet")
	gelijk([Staat.tas, Staat.gegevens["thuis"].slice(-1)], [Staat.BEGIN[24]["tas"], ["faa"]], "de tas is zoals hij was, en Faa is thuis")
	waar("marboeta" in Staat.tekens(), "het kind kent de opgerolde Taa")
	for w: String in ["fie", "fiel", "chajra"]: waar(w in Staat.woorden(), "en het kind las %s: %s" % [w, Staat.woorden()])
	waar(Staat.gegevens["broden"].any(func(q: Dictionary) -> bool: return q["wie"] == "dhaal"), "Dhaal staat als brood voor het raam")
