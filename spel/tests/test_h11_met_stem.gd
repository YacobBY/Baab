# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 11 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-3.md, in die volgorde, en niets dubbel.

const STAPPEN := ["boekje", "baba_klopt", "klop", "wakker", "timmeren", "kar", "in_je_boekje", "deur", "bord", "open", "klaar"]
const ZINNEN := ["vandaag_zoeken_we_het_boek", "staat_ons_briefje_erin", "baba_het_ligt_hier_binnen", "baba_hier_een_boekje", "een_heel_klein_boek", "baba_klop_jij_maar", "baba_van_de_borden", "leeuw_eerst_lezen",
	"wat_een_klein_stemmetje", "klop_nog_eens", "wie_ben_jij_vraagt_hij", "leeuw_dat_wil_ik_opschrijven", "leeuw_in_mijn_boek_slaapt_alles", "dan_maken_wij_het_wakker", "twee_slapen_er_nog", "baba_nog_iets_timmeren",
	"die_kar_krult", "hij_heet_kaaf", "hij_zegt_k", "roep_zijn_naam", "rana_die_krul_is_van_mij", "omlaag_langs_de_vloer", "en_zijn_krul", "kaaf_geen_lichtje", "kaaf_is_thuis", "nu_in_je_boekje", "nu_de_deur",
	"kaaf_laat_zijn_krul_thuis", "en_zijn_lichtjes", "stip_stip", "nu_jij", "kitaab_dat_is_een_boek", "rana_die_deur_een_boek", "daar_is_die_muis_weer", "dat_is_geen_muis", "leeuw_kom_maar_binnen"]
const GROETEN := ["groet:leeuw:man_anta", "groet:leeuw:man_anta", "groet:rana:anaa_hoenaa"]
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
	var stappen := await _volgt_de_hints(11)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, STAPPEN, "de stappen")
	gelijk(gezegd.filter(func(z: String) -> bool: return z != "die_komt_later"), ZINNEN, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk(groeten, GROETEN, "en de groeten")
	gelijk([Staat.tas, Staat.gegevens["thuis"].slice(-1)], [["kwast", "briefje", "boekje"], ["kaaf"]], "het boekje zit in de tas, en Kaaf is thuis")
	waar(WOORD in Staat.woorden(), "en het kind las wat er op de deur staat: %s" % [Staat.woorden()])

const WOORD := "kitaab"
