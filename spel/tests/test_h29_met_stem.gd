# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 29 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-6.md, in die volgorde, en niets dubbel.
## Vegen doet dit kind niet: daarom zegt Stip twee keer dat het de wolken weg mag vegen. (Een kind dat wel veegt: test_zee_verhaal.gd.)

const STAPPEN := ["grijs", "varen", "oog", "gorgel", "wolk", "schaap", "vegen", "meeuw", "lucht", "nest", "thuis", "zeil", "dag", "klaar"]
const ZINNEN := ["alles_is_grijs", "en_waar_is_de_lucht", "qamar_zo_was_het_elke_nacht", "daar_twee_bootjes", "vaar_er_maar_naartoe", "waar_is_onze_walvis", "hij_gorgelt", "kijk_dit_is_ajn", "een_lichtje_erboven_ghajn",
	"doe_maar_of_je_gorgelt", "roep_zijn_naam", "eerst_ajn_dan_een_druppel", "en_zijn_lichtje", "stip", "stip_ghajn_is_thuis", "en_zijn_lichtje", "stip", "nu_jij", "ghajm_dat_zijn_wolken", "qamar_het_staat_er", "zei_die_wolk_iets",
	"stip", "wie_hoor_je_in_het_midden", "nu_jij", "ghanam_dat_zijn_schapen", "veeg_de_wolken_weg", "veeg_de_wolken_weg", "qamar_die_leken_er_ook_zo_op", "daar_mist_nog_iets_de_meeuw", "ze_zit_nergens_op", "het_vogeltje_helemaal_alleen", "nu_jij", "samaa_dat_is_de_lucht",
	"qamar_daar_helemaal_boven", "nu_jij", "oessj_dat_is_een_nest", "hij_leest_het_wij_zijn_hier", "de_trap_staat_onder_water", "qamar_vannacht_zakt_de_zee", "dan_kunnen_we_naar_binnen"]
var zei: Array[String] = []
var _was := ""

func _kijk_na(r: Regie) -> void:
	super(r)
	if r._spreekt != _was and r._spreekt != "" and not r._spreekt.contains("klank_") and not r._spreekt.contains("naam_"): zei.append(r._spreekt)
	_was = r._spreekt

func test_van_begin_tot_eind() -> void:
	oor = "goed"
	var stappen := await _volgt_de_hints(29)
	gelijk(stappen, STAPPEN, "de stappen")
	gelijk(zei.filter(func(z: String) -> bool: return not ":" in z and not z.begins_with("stuk_")), ZINNEN, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk(zei.filter(func(z: String) -> bool: return z.begins_with("groet:")), ["groet:ooievaar:sjoekran"], "en de groet")
	gelijk([Staat.tas, Staat.gegevens["thuis"].slice(-1)], [Staat.BEGIN[29]["tas"], ["ghajn"]], "de tas is zoals hij was, en Ghajn is thuis")
	for w: String in ["ghajm", "ghanam", "samaa", "oessj"]: waar(w in Staat.woorden(), "en het kind las %s: %s" % [w, Staat.woorden()])
