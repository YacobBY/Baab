# SPDX-License-Identifier: GPL-3.0-or-later
extends H14zwerf
## Hoofdstukje 14 met een kind dat alles meteen goed zegt: elke zin uit VERHAAL-3.md, in die volgorde, en niets dubbel. En wat de dieren in het Arabisch zeggen.

const STAPPEN := ["ism", "man", "diek", "vogeltje", "nabil", "jij", "ik", "konijn", "jouw_bladzijde", "leeuw", "koekjes", "jullie", "meeuw", "krab", "kikker", "opgeschreven", "briefje", "klaar"]
const ZINNEN := ["de_leeuw_is_wakker", "goedemorgen_middag", "leeuw_iedereen_in_het_boek", "schrijf_sien_maar", "alif_op_een_streepje", "ism_dat_is_een_naam", "leeuw_van_wie", "haan_een_man", "man_dat_is_wie",
	"haan_maak_mij_wakker", "haan_ik_sta_erin", "ze_blijft_zitten", "ga_over_het_vogeltje", "twee_woorden_begin_hier", "mananta_wie_ben_jij", "nabil_nabil_nu_staat_het_er", "leeuw_nu_jij", "anta_aan_een_jongen",
	"anti_aan_een_meisje", "leeuw_jongen_of_meisje", "zet_het_streepje_zelf", "hoe_zeg_je_dat_ook_weer", "anaa_dat_is_ik", "anaaarnab_een_konijn", "nu_met_je_eigen_naam", "leeuw_wat_klinkt_dat_mooi",
	"leeuw_schrijf_jij_er_later_bij", "leeuw_nu_sta_jij_erin", "haan_vers_konijn", "niet_vers_nieuw", "nu_vraag_jij_het", "leeuw_dat_vroeg_nog_niemand", "leeuw_hoera", "rana_nu_mag_het", "leeuw_jij_dat_is_er_een",
	"zet_miem_erachter", "antoem_dat_is_jullie", "leeuw_hoe_heten_jullie", "leeuw_precies_op", "leeuw_nog_maar_een", "er_gloeit_iets", "leeuw_bord_hangt_hoog", "wie_woont_daar_toch", "leeuw_vraag_het_hem"]
const GROETEN := ["sabaahoe_l_chajr_leeuw", "anaa_diek_haan", "anaa_nabiel_nabil", "man_anta_leeuw", "anaa_hoenaa_rana", "anaa_asad_leeuw", "salaam_leeuw"]
const VRAAGT := ["nu_jij", "roep_ze_wakker"]      ## wat Stip erbij zegt als het kind mag roepen of lezen, en niemand het nog vroeg

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var stappen := []
	var alles := (await _hoort(func() -> void: stappen.append_array(await _volgt_de_hints(14)))).map(func(q: Array) -> String: return q[1])
	gelijk(stappen, STAPPEN, "de stappen")
	var eerste := {}                                      # zit er een letter midden in een zin, dan klinkt die in stukken: hier telt de eerste keer
	var rij := alles.filter(func(z: String) -> bool:
		if not z in ZINNEN or eerste.has(z): return false
		eerste[z] = true
		return true)
	gelijk(rij, ZINNEN, "de zinnen, in de volgorde van het verhaal")
	gelijk(alles.filter(func(z: String) -> bool: return not z.begins_with("ar/") and not z in ZINNEN + VRAAGT + ["die_komt_later"]), [], "en meer zegt er niemand")
	gelijk(alles.filter(func(z: String) -> bool: return z.begins_with("ar/groet_")).map(func(z: String) -> String: return z.trim_prefix("ar/groet_")), GROETEN, "en wat ze in het Arabisch zeggen")
	gelijk(["boekje" in Staat.tas, "briefje" in Staat.tas, "leeuwenbord" in Staat.tas], [true, true, true], "het bord van de leeuw gaat mee")
	gelijk(Staat.woorden().slice(-7), ["ism", "man", "diek", "man_anta", "nabiel", "anaa_arnab", "asad"], "en dit staat er nu in het grote boek")
