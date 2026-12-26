# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 12 met een kind dat alles meteen goed roept, en doet wat Stip aanwijst: elke zin uit VERHAAL-3.md, in die volgorde, en niets dubbel.

const STAPPEN := ["boek", "licht", "kasten", "laars", "rana", "toeter", "rondje", "leeg", "trommel", "koekjes", "bord", "nacht", "briefje", "deksel", "klaar"]
const ZINNEN := ["een_leeuw_fluistert", "hallo_zegt_hij", "leeuw_elk_bord_van_de_stad", "nu_jij", "leeuw_elke_bladzijde_slaapt", "roep_je_letters_wakker", "leeuw_letters_mogen_hard", "leeuw_hoera",
	"overal_houten_steunen", "leeuw_zonder_steun", "leeuw_sst", "hij_heet_laam", "hij_zegt_l", "roep_zijn_naam", "lang_omlaag_dan_zijn_voet", "kaaf_krul_laam_voet", "laam_is_thuis", "roep_zijn_naam",
	"rana_ik_heb_de_toeter_mee", "rana_zet_laam_erop", "leeuw_sst_rondje", "een_rondje_ga_eroverheen", "met_een_rondje", "leeuw_wat_klinkt_dat_mooi",
	"leeuw_een_koekje_leeg", "rana_dan_mag_het", "dan_zetten_we_er_iets_op", "laam_en_alif_knuffelen", "nu_jij", "laa_dat_is_nee", "rana_dat_is_mijn_woord", "leeuw_ik_dus_ook_niet",
	"leeuw_drie_nachten", "achteraan_mag_zijn_staart", "er_mist_alleen_een_rondje", "nu_jij", "lajl_dat_is_nacht", "leeuw_nacht_eindelijk", "rana_dus_wel_hard",
	"en_ons_briefje_dan", "rana_dus_slaapt_hij", "slaap_maar_lekker_leeuw", "wie_maakt_er_weer_dag", "rana_de_haan_op_de_markt", "nee_is_handig"]

var gevraagd: Array = []

func _eind(h: Hoofd) -> void:
	gevraagd = Oor.gevraagd.duplicate()
	await super(h)

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var gezegd: Array[String] = []
	var hoor := func(id: String) -> void:
		var zin := id.trim_prefix("nl/").get_slice("-", 0)
		if id.begins_with("nl/") and (gezegd.is_empty() or gezegd[-1] != zin or zin == "roep_zijn_naam"): gezegd.append(zin)
	Geluid.stem_klaar.connect(hoor)
	var stappen := await _volgt_de_hints(12)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, STAPPEN, "van begin tot eind, op volgorde")
	gelijk(gezegd.filter(func(z: String) -> bool: return z != "die_komt_later"), ZINNEN, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")      # die zegt Stip in het slot, zolang hoofdstukje 13 er niet is
	gelijk(gevraagd, [["woord_kitaab"], ["naam_noen"], ["naam_waaw"], ["naam_raa"], ["naam_laam"], ["naam_laam"], ["woord_laa"], ["woord_lajl"]], "acht keer hardop: drie woorden, drie letters voor het boek, en twee keer Laam")

func test_wat_er_bewaard_is() -> void:
	oor = "goed"
	await _volgt_de_hints(12)
	gelijk(["laam", "alif", "rondje", "noen", "jaa"].map(func(l: String) -> Dictionary: return Staat.gegevens["geschreven"].get(l, {})),
		[{"gleuf": 1, "pijlen": 2, "hoofd": 0}, {"gleuf": 1, "pijlen": 0, "hoofd": 0}, {"gleuf": 1, "pijlen": 1, "hoofd": 0}, {}, {}], "dit schreef het kind, en met deze hulp")
	gelijk([Staat.gegevens["thuis"][-1], Staat.tas], ["laam", ["boekje", "kwast", "briefje", "deksel"]], "Laam is thuis, en het deksel zit in de tas")
	waar(["kitaab", "laa", "lajl"].all(func(w: String) -> bool: return w in Staat.woorden()), "drie bladzijden in het grote boek: %s" % [Staat.woorden()])
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[12], {}], "het hoofdstukje is uit")
