# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 15 met een kind dat alles meteen goed roept: elke zin uit VERHAAL-3.md, in die volgorde, en niets dubbel. Over allebei de trappen.

const KIEST := ["het_is_nacht_naar_baba", "haan_dus_ik_draai", "haan_geen_jawm_meer", "bootjes_of_maan", "kies_een_trap"]
const DAN := ["kijk_eens_wie_daar_zit", "baba_met_mijn_ogen_dicht", "op_zee_nog_donker", "eerst_kaaf", "nu_laam", "nu_miem", "en_sien", "twaalf_bootjes_binnen", "licht_in_de_toren", "hij_hoorde_je", "wie_is_hij",
	"baba_hij_gaat_ook_slapen", "een_heel_klein_kussen", "baba_er_staat_nog_niets_op", "eindelijk_weer_een_lichtje", "baba_dus_woon_jij_hier", "slaap_lekker_arnab"]
const STAPPEN := ["wijzer", "welke_trap", "kies", "wijzer_lezen", "trap", "halverwege", "lucht", "ogen_dicht", "lucht_kaaf", "lucht_laam", "lucht_miem", "lucht_sien", "toren", "vraag", "vraag_lezen", "luik", "rana", "kast", "verf", "bord", "bord_lezen",
	"slapen", "kamer", "nacht", "klaar"]

var _letter := "miem"

## Op de wijzer passen er twee: deze kiest het kind.
func _schrijf(v: TekenVlak) -> void:
	if Hoofd.nu.regie._stap != "kies": return super(v)
	if v._fase != "schrijft" or v._pen or v._romp or not v._lijnen.is_empty(): return
	var zet := v._op_vlak()
	for l: PackedVector2Array in Schrijver.romp(_letter + "_midden"):
		_pen_neer(v, zet * l[0])
		for p in l: _pen_naar(v, zet * p)
		_pen_op(v)

func _van_begin_tot_eind(letter: String, haan: String, woord: String) -> void:
	oor = "goed"
	_letter = letter
	var gezegd: Array[String] = []
	var groet: Array[String] = []
	var hoor := func(id: String) -> void:
		var zin := id.trim_prefix("nl/").get_slice("-", 0)
		if id.begins_with("nl/") and (gezegd.is_empty() or gezegd[-1] != zin): gezegd.append(zin)
		if id.begins_with("ar/groet_") or id.begins_with("ar/woord_"): groet.append(id.trim_prefix("ar/"))
	Geluid.stem_klaar.connect(hoor)
	var stappen := await _volgt_de_hints(15)
	Geluid.stem_klaar.disconnect(hoor)
	gelijk(stappen, STAPPEN, "%s: elk stuk een keer" % letter)
	var hoort: Array = KIEST + [haan] + DAN
	gelijk(gezegd.filter(func(z: String) -> bool: return z in hoort), hoort, "%s: de zinnen, in de volgorde van het verhaal" % letter)
	gelijk(gezegd.filter(func(z: String) -> bool: return not z in hoort and not z in ["en_zijn_lichtje", "stip", "nu_jij", "te_donker_eerst_de_wijzer"]), [], "%s: en meer zegt er niemand" % letter)
	waar(not "stip" in gezegd.slice(0, gezegd.find("eindelijk_weer_een_lichtje")), "%s: bij het lichtje van Noen zegt ze het een keer, en anders dan anders" % letter)
	gelijk(groet.filter(func(g: String) -> bool: return g.begins_with("groet_")), ["groet_man_hoewa_baba", "groet_toesbihoena_alaa_chajr_baba"], "%s: Baba vraagt wie hij is, en zegt welterusten" % letter)
	waar(woord in groet and "woord_arnab" in groet, "%s: de haan roept om wat er staat, en Stip zegt je naam: %s" % [letter, groet])
	waar(not ("woord_jasaar" if woord == "woord_jamien" else "woord_jamien") in groet, "%s: en niet dat van de andere trap" % letter)
	gelijk([EigenBord.is_er("deur"), Staat.tas], [true, ["boekje", "kwast", "briefje", "leeuwenbord"]], "%s: je eigen bord hangt er, en in je tas is er niets weg" % letter)

func test_langs_de_bootjes() -> void: await _van_begin_tot_eind("miem", "haan_jamien", "woord_jamien")
func test_langs_de_maan() -> void: await _van_begin_tot_eind("sien", "haan_jasaar", "woord_jasaar")
