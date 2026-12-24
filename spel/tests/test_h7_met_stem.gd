# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 7 met een kind dat alles meteen goed roept, en doet wat Stip aanwijst: elke zin uit VERHAAL-2.md, in die volgorde, en niets dubbel. Erbij komt alleen "Roep zijn naam!", bij
## elke plant: dat staat niet in het verhaal, en zonder weet een kind niet dat het mag roepen.

const STAPPEN := ["zusjes", "zoek", "noen", "baa", "taa", "waaw", "bloemen", "banaat", "koppen", "dorst", "ruilen", "plons", "blad", "boom", "bessen", "paadje", "klaar"]
const ZINNEN := ["zusjes_in_de_tuin", "waar_ik_zie_niks", "tuinman_alleen_bloemen", "tuinman_zaadjes_doen_niets", "tuinman_geen_naam_geen_water", "een_zaadje_weet_niet", "schrijf_er_een_letter_op",
	"tuinman_gieter_is_leeg", "vol_niet_morsen", "roep_zijn_naam", "roep_zijn_naam", "roep_zijn_naam", "roep_zijn_naam", "tuinman_ze_weten_wie_ze_zijn", "en_de_bloemen", "die_geeft_twee_handen", "hieronder_staat", "nu_jij", "banaat_dat_zijn_meisjes", "noera_er_staat_meisjes",
	"yara_dat_zijn_wij", "tuinman_meisjes_geen_water", "tuinman_die_worden_nat", "bloemen_hebben_dorst", "twee_lichtjes_geruild", "de_bloemen_weten_het", "een_boven_een_onder", "wie_hoor_je_hier", "nu_jij",
	"nabaat_dat_zijn_planten", "tuinman_planten_krijgen_water", "tuinman_daar_waren_ze", "yara_allemaal_even_nat", "rana_ik_haal_handdoeken", "en_deze_boom", "tuinman_geen_naam_geen_water", "nu_jij",
	"toet_net_als_op_de_deur", "niemand_thuis_hap", "noera_tong_is_paars", "yara_hoe_heet_jij_tuinman", "tuinman_dus_drink_ik_thee", "wat_is_dat_daar", "tuinman_dat_weet_niemand"]
const LICHTJES := ["en_zijn_lichtje", "en_zijn_lichtjes", "stip", "stip_stip"]      ## die zegt Stip bij het schrijven. (En "Die komt later" zegt ze in het slot, zolang hoofdstukje 8 er niet is)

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
	var stappen := await _volgt_de_hints(7)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, STAPPEN, "van begin tot eind, op volgorde")
	gelijk(gezegd.filter(func(z: String) -> bool: return not z in LICHTJES + ["die_komt_later"]), ZINNEN, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk(gevraagd, [["naam_noen"], ["naam_baa"], ["naam_taa"], ["naam_waaw"], ["woord_banaat"], ["woord_nabaat"], ["woord_toet"]], "zeven keer hardop: vier planten en drie woorden")

func test_wat_er_bewaard_is() -> void:
	oor = "goed"
	await _volgt_de_hints(7)
	var p: Dictionary = Staat.gegevens["planten"]
	gelijk(["1", "2", "3", "4"].map(func(nr: String) -> String: return p.get(nr, {}).get("wie", "")), ["noen", "baa", "taa", "waaw"], "de vier planten, van de poort af")
	waar(not p.has("los"), "op het losse stokje groeit alleen wat het kind er zelf bij schrijft")
	gelijk(["noen", "baa", "taa", "waaw", "krul"].map(func(l: String) -> Dictionary: return Staat.gegevens["geschreven"].get(l, {})),
		[{"gleuf": 0, "pijlen": 0, "hoofd": 1}, {"gleuf": 0, "pijlen": 0, "hoofd": 1}, {"gleuf": 0, "pijlen": 2, "hoofd": 0}, {"gleuf": 0, "pijlen": 1, "hoofd": 0}, {"gleuf": 0, "pijlen": 1, "hoofd": 0}], "met deze hulp: Taa twee keer, want hij staat ook op het bord van de boom")
	gelijk([Staat.gegevens["thuis"].size(), Staat.tas], [6, ["kwast", "briefje", "koffer"]], "zes letters, en de koffer zit nog in de tas")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[7], {}], "het hoofdstukje is uit")
