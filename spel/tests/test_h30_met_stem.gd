# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 30 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-6.md, in die volgorde, en niets dubbel.

const HOORT := ["we_zijn_weer_thuis", "baba_ze_doet_zo_raar", "dat_geluid_ken_je", "roep_zijn_naam", "dit_bord_slaapt_al_sinds", "wat_mist_er_nog_tik_maar", "maa_dat_is_water", "baba_nat_maar_genoeg",
	"nabil_nog_acht_buiten", "op_zee_nog_donker", "nu_haa_dik", "nu_qaaf", "nu_ajn", "en_nu_ghajn", "vierentwintig_bootjes_binnen", "nabil_klopt_dit", "die_letters_ken_je_allemaal", "djaa_a_hij_kwam", "nabil_vierentwintig_keer",
	"waaw_en_dan_het_vogeltje", "de_eerste_letter_slaapt_nog", "nabil_straks_komen_de_laatste", "er_moet_iets_aardigs_hangen", "wat_zei_nabil_eerste_dag", "raa_geeft_geen_hand_opnieuw", "marhaban_hallo_en_welkom",
	"tik_op_je_bord_dan_gaat_het_aan", "baba_dat_hangt_daar_goed", "slaap_lekker_arnab"]
const STAPPEN := ["pijp", "bord", "fontein_lezen", "straal", "bootjes", "lucht_haa_dik", "lucht_qaaf", "lucht_ajn", "lucht_ghajn", "lijst", "lijst_lezen", "briefje", "welkom", "verf", "plank", "plank_lezen", "omhoog", "aan", "slapen", "haven", "nacht", "klaar"]

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var gezegd: Array[String] = []
	var groet: Array[String] = []
	var hoor := func(id: String) -> void:
		var zin := id.trim_prefix("nl/").get_slice("-", 0)
		if id.begins_with("ar/groet_") or id.begins_with("ar/woord_"): groet.append(id.trim_prefix("ar/"))
	var was := [""]
	var kijk := func() -> void:                              # ook wat nog niet ingesproken is staat in de ballon
		var r: Regie = Hoofd.nu.regie if Hoofd.nu != null else null
		if r == null or not is_instance_valid(r) or r._spreekt == was[0]: return
		was[0] = r._spreekt
		if Zinnen.alle().has(was[0]): gezegd.append(was[0])
	Geluid.stem_klaar.connect(hoor)
	(Engine.get_main_loop() as SceneTree).process_frame.connect(kijk)
	var stappen := await _volgt_de_hints(30)
	(Engine.get_main_loop() as SceneTree).process_frame.disconnect(kijk)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, STAPPEN, "elk stuk een keer")
	gelijk(gezegd.filter(func(z: String) -> bool: return z in HOORT), HOORT, "de zinnen, in de volgorde van het verhaal")
	gelijk(gezegd.filter(func(z: String) -> bool: return not z in HOORT and not z in ["en_zijn_lichtje", "en_zijn_lichtjes", "stip", "stip_stip", "nu_jij", "hint_op_de_kade"]), [], "en meer zegt er niemand")
	gelijk([EigenBord.is_er("welkom"), Staat.tas], [true, ["boekje", "kwast", "briefje_hamza"]], "je eigen bord hangt er, en het briefje is anders")
	gelijk(Staat.woorden().filter(func(q: String) -> bool: return q in Staat.LEEST[30]), Staat.LEEST[30], "de drie woorden van dit hoofdstukje staan in het grote boek")
