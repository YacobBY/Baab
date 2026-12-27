# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 17 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-4.md, in die volgorde, en niets dubbel. Het zet op het bed meteen het lichtje van Noen.
## (In de rust-stand zet het zijn lichtje al voor het bed uitgefluisterd is: daarom klinkt "Stip!" daar voor "Luister naar het bed".)

const STAPPEN := ["begin", "wek", "boem", "uilen", "sjien", "lik", "ijsje", "thoem", "knoflook", "bed", "smelt", "bakje", "klaar"]
const ZINNEN := ["hier_zuchtte_iemand", "die_vraag_ken_je", "beer_ik_wil_slapen", "beer_op_mijn_bed_slaapt_alles", "roep_je_letters_wakker", "nu_jij", "boem_wie_valt_daar", "boem_dat_zijn_uilen", "beer_uilen_in_mijn_bed",
	"schrijf_sjien_dan_stil", "en_zijn_lichtjes", "stip_stip_stip", "roep_zijn_naam", "beer_eerst_een_ijsje", "wat_doet_zijn_tong", "twee_lichtjes_dat_is_taa", "met_drie_lichtjes_thaa", "sjien_hobbels_thaa_bakje", "steek_je_tong_uit", "en_nu_blazen", "roep_zijn_naam",
	"eerst_het_bakje", "en_zijn_lichtjes", "stip_stip_stip", "thaa_is_thuis", "beer_ze_zitten_er_nog", "zet_thaa_erop", "en_zijn_lichtjes", "stip_stip_stip", "nu_jij", "thoem_dat_is_knoflook", "beer_dan_hoort_dat_erin", "dat_ruikt_sterk", "weg_zijn_ze",
	"beer_bah", "stip", "luister_naar_het_bed", "nu_jij", "nawm_dat_is_slaap", "beer_eindelijk", "hij_snurkt_met_zijn_tong", "zijn_ijsje_is_gesmolten", "wij_halen_een_nieuw_ijsje"]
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
	var stappen := await _volgt_de_hints(17)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, STAPPEN, "de stappen")
	gelijk(gezegd.filter(func(z: String) -> bool: return z != "die_komt_later"), ZINNEN, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk(groeten, ["groet:beer:man_anta"], "en wat de beer vraagt")
	gelijk([Staat.tas, Staat.gegevens["thuis"].slice(-1)], [Staat.BEGIN[18]["tas"], ["thaa"]], "het lege bakje zit in de tas, en Thaa is thuis")
	for w: String in Staat.LEEST[17]: waar(w in Staat.woorden(), "en het kind las %s: %s" % [w, Staat.woorden()])
