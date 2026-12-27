# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 35 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-7.md, in die volgorde, en niets dubbel.

const HOORT := ["nu_het_bord_van_de_deur", "daw_dat_is_licht", "wachter_olie_en_vuur", "wachter_doe_jij_het_wiel", "baba_wat_is_het_hier_mooi", "op_zee_zoeken_er_nog_vier", "eerst_saad", "nu_taa_dik", "nu_dhaa_dik", "roep_zijn_naam",
	"en_de_laatste", "roep_zijn_naam", "rana_daar_is_oma", "achtentwintig_bootjes", "wachter_iemand_moet_zwaaien", "baba_weer_driehonderd_treden", "baba_niet_verder_vertellen", "de_leuning_tik_maar", "dajf_dat_is_een_gast",
	"baba_nog_een_keer", "baba_mijn_lievelingsbord", "ik_ben_heel_groot", "leeuw_op_een_naam_na", "baba_nu_jouw_eigen_naam", "schrijf_hem_zoals_jij_wilt", "leeuw_zo_zet_ik_hem_in_het_boek", "en_nu_hard_anaa",
	"daar_staat_het_zeg_jij_het", "jij_ook_zegt_hij", "slaap_lekker"]
const STAPPEN := ["deur", "bord", "bord_lezen", "erdoor", "olie", "wiel", "mooi", "bootjes", "lucht_saad", "lucht_taa_dik", "lucht_dhaa_dik", "lucht_daad", "zwaai", "trap", "leuning", "zomer", "wier", "grond", "walvis",
	"feest", "trommel", "dans", "naar_huis", "leeuw", "pot", "naam", "anaa", "bed", "welterusten", "toesbihoena_lezen", "chajr_lezen", "ookjij", "twee_borden", "nacht", "klaar"]

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var gezegd: Array[String] = []
	var was := [""]
	var kijk := func() -> void:                              # ook wat nog niet ingesproken is staat in de ballon
		var r: Regie = Hoofd.nu.regie if Hoofd.nu != null else null
		if r == null or not is_instance_valid(r) or r._spreekt == was[0]: return
		was[0] = r._spreekt
		if Zinnen.alle().has(was[0]) or was[0].begins_with("groet:"): gezegd.append(was[0])
	(Engine.get_main_loop() as SceneTree).process_frame.connect(kijk)
	var stappen := await _volgt_de_hints(35)
	(Engine.get_main_loop() as SceneTree).process_frame.disconnect(kijk)
	gelijk(stappen, STAPPEN, "elk stuk een keer")
	gelijk(gezegd.filter(func(z: String) -> bool: return z in HOORT), HOORT, "de zinnen, in de volgorde van het verhaal")
	gelijk(gezegd.filter(func(z: String) -> bool: return z.begins_with("groet:")), ["groet:wachter:daw", "groet:baba:toesbihoena", "groet:baba:wa_anta_bichajr"], "de groeten")
	gelijk(gezegd.filter(func(z: String) -> bool: return not z in HOORT and not z.begins_with("groet:") and not z in ["en_zijn_lichtje", "en_zijn_stok", "stip", "nu_jij", "hieronder_staat", "is_hij_af_tik_op_het_vinkje"]), [], "en meer zegt er niemand")
	gelijk(Staat.woorden().filter(func(q: String) -> bool: return q in Staat.LEEST[35]), Staat.LEEST[35], "de drie woorden van dit hoofdstukje staan in het grote boek")
	waar(not gezegd.any(func(z: String) -> bool: return z in ["die_komt_later", "tot_morgen"]), "er wordt niets beloofd: het verhaal is uit")

## Tegen een meisje zegt Baba wa'anti.
func test_tegen_een_meisje() -> void:
	oor = "goed"
	var groeten: Array[String] = []
	var was := [""]
	var kijk := func() -> void:
		var r: Regie = Hoofd.nu.regie if Hoofd.nu != null else null
		if r == null or not is_instance_valid(r): return
		if Staat.jij() != "anti": Staat.kies_jij("anti")
		if r._spreekt != was[0] and r._spreekt.begins_with("groet:baba"): groeten.append(r._spreekt)
		was[0] = r._spreekt
	(Engine.get_main_loop() as SceneTree).process_frame.connect(kijk)
	await _volgt_de_hints(35)
	(Engine.get_main_loop() as SceneTree).process_frame.disconnect(kijk)
	gelijk(groeten, ["groet:baba:toesbihoena", "groet:baba:wa_anti_bichajr"], "wa'anti")
