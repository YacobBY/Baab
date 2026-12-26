# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 13 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-3.md, in die volgorde, en niets dubbel. Een keer met de dadels eerst, en een keer met de vis.

const EERST := ["begin", "haan", "boten", "laden", "grom", "masker", "jawm", "dag"]
const DADELS := ["luipaard", "nee", "lichtjes", "dadels"]
const VIS := ["pan", "samak"]
const TOT_DE_DAG := ["waar_is_de_haan", "haan_is_het_al_dag", "kijk_dan_de_zon_schijnt", "haan_ik_lees", "twee_letters_van_zijn_bord", "daar_gromt_iets", "maar_een_masker", "wie_zegt_daar_mmm", "dat_is_moenier", "hij_heet_miem", "hij_zegt_m",
	"roep_zijn_naam", "eerst_rond_dan_zijn_staart", "miem_is_thuis", "haan_maak_het_af", "waaw_krom_miem_recht", "nu_jij", "haan_kukelekuuu", "de_leeuw_is_uitgeslapen", "haan_wat_verkopen_we"]
const Z_DADELS := ["haan_verse_luipaard", "zeg_maar_nee", "haan_verse_nee", "luipaarden_eten_geen_pitten", "een_of_twee_lichtjes", "stip_stip", "nu_jij", "tamr_dat_zijn_dadels", "haan_verse_dadels", "rana_dus_gromde_ik"]
const Z_SIEN := ["hij_heet_sien", "hij_zegt_s", "roep_zijn_naam", "drie_hobbels_diepe_pan", "niet_een_lichtje", "sien_is_thuis", "kaaf_heeft_zijn_krul_weer", "nu_jij", "nabil_samak_vis"]
const HET_EIND := ["maa_dat_is_wat", "haan_verse_wat"]
var groeten: Array[String] = []

func _kijk_na(r: Regie) -> void:
	super(r)
	if r._spreekt.begins_with("groet:") and (groeten.is_empty() or groeten[-1] != r._spreekt): groeten.append(r._spreekt)

## Het verhaal vraagt eerst om de dadels. Dit kind begint bij de pan.
class Vis:
	static func eerst(r: Regie, wat: String) -> String: return "pan" if wat == "doek" and r.is_af("dag") and not r.is_af("samak") else wat

var vis_eerst := false
func _tik_op_knop(r: Regie, wat: String) -> void: super(r, Vis.eerst(r, wat) if vis_eerst else wat)

func _hoor(f: Callable) -> Array:
	var gezegd: Array[String] = []
	var hoor := func(id: String) -> void:
		var zin := id.trim_prefix("nl/").get_slice("-", 0)
		if id.begins_with("nl/") and (gezegd.is_empty() or gezegd[-1] != zin): gezegd.append(zin)
	Geluid.stem_klaar.connect(hoor)
	var stappen: Array = await f.call()
	Geluid.stem_klaar.disconnect(hoor)
	return [stappen, gezegd]

func test_eerst_de_dadels() -> void:
	oor = "goed"
	var u := await _hoor(_volgt_de_hints.bind(13))
	gelijk(u[0], EERST + DADELS + VIS + ["allebei", "mand", "klaar"], "de stappen")
	gelijk(u[1].filter(func(z: String) -> bool: return z != "die_komt_later"), TOT_DE_DAG + Z_DADELS + ["hoor_je_die_pan"] + Z_SIEN + HET_EIND, "de zinnen, in de volgorde van het verhaal, en meer zegt er niemand")
	gelijk(groeten, ["groet:haan:jaa_naas", "groet:rana@vol:anaa_hoenaa", "groet:haan:tamr", "groet:haan:wasamak"], "en de groeten")
	gelijk([Staat.tas, Staat.gegevens["thuis"].slice(-3)], [["boekje", "kwast", "briefje", "deksel"], ["laam", "miem", "sien"]], "Miem en Sien zijn thuis")

func test_eerst_de_vis() -> void:
	oor = "goed"
	vis_eerst = true
	var u := await _hoor(_volgt_de_hints.bind(13))
	gelijk(u[0], EERST + ["luipaard"] + VIS + DADELS + ["allebei", "mand", "klaar"], "de stappen")
	gelijk(u[1].filter(func(z: String) -> bool: return z != "die_komt_later"), TOT_DE_DAG + ["hoor_je_die_pan"] + Z_SIEN + ["haan_wat_verkopen_we"] + Z_DADELS + HET_EIND, "de zinnen als het kind bij de pan begint")
	gelijk(groeten, ["groet:haan:jaa_naas", "groet:rana@vol:anaa_hoenaa", "groet:haan:tamr", "groet:haan:wasamak"], "en de groeten")
