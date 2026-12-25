# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 10 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-2.md, in die volgorde, en niets dubbel.

const EERST := ["lantaarn_mist_een_letter", "noera_allang_droog", "yara_ik_wil_een_vuurtje", "noera_ik_wil_licht", "vuur_of_licht"]
const DAN := ["op_zee_nog_donker", "eerst_taa", "nu_waaw", "rana_een_echte", "nu_daal", "en_yaras_letter", "acht_bootjes_binnen", "tuinman_dus_ook_water", "noera_doe_jij_de_luiken_dicht", "wie_staat_daar", "baba_daar_is_mijn_toeter",
	"baba_is_het_hier_hoog", "baba_welterusten_zeggen", "jullie_ook_zeggen_ze", "baba_bankje_heeft_geen_bord", "het_is_van_de_meisjes", "baba_dan_sta_ik_op", "yara_jullie_ook", "er_gloeit_iets", "er_is_er_een_wakker",
	"baba_waaw_in_het_midden", "baba_boek_met_alle_borden", "lees_jij_hem_nog"]
const LICHT := ["noer_dat_is_licht", "noera_lijkt_op_noera"]

func _wat_er_gezegd_wordt() -> Array[String]:
	var gezegd: Array[String] = []
	var hoor := func(id: String) -> void:
		var zin := id.trim_prefix("nl/").get_slice("-", 0)
		if id.begins_with("nl/") and (gezegd.is_empty() or gezegd[-1] != zin): gezegd.append(zin)
	Geluid.stem_klaar.connect(hoor)
	var stappen := await _volgt_de_hints(10)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, ["wens", "lantaarn", "gat", "licht_lezen", "vuurtje", "lucht", "lucht_taa", "lucht_waaw", "lucht_daal", "lucht_jaa", "gapen", "vuur_uit", "luiken", "rie", "baba", "welterusten", "verf", "bord", "bord_lezen", "meisjes", "briefje", "daar", "nacht", "klaar"], "")
	return gezegd

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var gezegd := await _wat_er_gezegd_wordt()
	var hoort: Array = EERST + LICHT + ["yara_en_mijn_vuurtje", "tuinman_vuur_komt_eraan"] + DAN
	gelijk(gezegd.filter(func(z: String) -> bool: return z in hoort), hoort, "de zinnen, in de volgorde van het verhaal")
	gelijk(gezegd.filter(func(z: String) -> bool: return not z in hoort and not z in ["en_zijn_lichtje", "en_zijn_lichtjes", "stip", "stip_stip", "nu_jij"]), [], "en meer zegt er niemand; bij het lezen alleen \"Nu jij.\"")
