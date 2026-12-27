# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 16: de strandpoort van begin tot eind, met alles wat het verhaal daar vraagt (docs/VERHAAL-4.md, hoofdstukje 1), maar zonder de fijne kneepjes. Loopt een kind hier
## doorheen, dan passen de borden, de letters, de plek en de stemmen in elkaar, en wie het echte schrijft ziet hier hoe een aanroep eruitziet. Wat er nog niet is slaat het over: een zin zonder
## tekst, een beeld dat nog niet getekend is; en voor de plek en de streken van Sjien staat er zolang iets anders (strandplekken.gd).
##   gereedschap/spel/nepbouw.sh tmp/uit-nep16 16   &&   node gereedschap/spel/speel.mjs tmp/uit-nep16 --hoofdstuk 16
## Let op, ook voor het echte: Sien en Sjien klinken bijna hetzelfde. Het oor krijgt ze nooit vlak na elkaar: na "sien" komt eerst Moenier.

const Strandplekken := preload("strandplekken.gd")
const PLEK := "strandpoort"
const PAN := ["tik:steelpan", "tik:vuurtje"]                                       ## "Waar Stip op wijst": een tik op alles wat ze noemde telt
const POORT := ["tik:strandpoort", "tik:poortbord"]
const SIEN := "sien"
const MIEM := "miem"
const SJIEN := "sjien"

var r: Regie
var _doet: GDScript                                          ## wat de plek zelf kan (plekken/strandpoort/strandpoort.gd); null = nog niet

func speel(regie: Regie) -> void:
	r = regie
	Strandplekken.zet_klaar()
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)       # in het echt gebeurt dat in het slot van het vorige hoofdstukje
	var pad := "res://plekken/strandpoort/strandpoort.gd"
	if ResourceLoader.exists(pad): _doet = load(pad)
	r.plekken = {PLEK: _poort}
	if r.van_voren():
		r.zet("baba", PLEK + "/baba")
		r.zet("nabil", PLEK + "/nabil")
	r.sluit("strand", "nog_niet_klaar")
	await r.begin(PLEK)
	await r.taken([
		r.taak("begin", PLEK, "vanzelf", _begin),
		r.taak("pan", PLEK, PAN, _pan, ["hint_kijk_bij_baba", "hint_de_pan_op_het_vuur"].filter(_kent)).na("begin").zegt("hoor_je_die_pan"),
		r.taak("moenier", PLEK, "vanzelf", _moenier).na("pan"),
		r.taak("druppels", PLEK, "tik:emmer", _druppels, ["hint_kijk_bij_baba", "hint_de_emmer_met_water"].filter(_kent)).na("moenier").anders_vanzelf(),
		r.taak("sjien", PLEK, "vanzelf", _sjien).na("druppels"),
		r.taak("thee", PLEK, "tik:theepot", _thee, ["hint_de_pot_weet_het", "hint_tik_op_de_theepot"].filter(_kent)).na("sjien"),
		r.taak("poort", PLEK, POORT, _open, ["hint_kijk_bij_nabil", "hint_de_grote_gele_deur"].filter(_kent)).na("thee"),
	])
	await r.slot("wie_zucht_daar" if _kent("wie_zucht_daar") else "")

# ------------------------------------------------------------------ hulpjes: wat er nog niet is

func _kent(zin: String) -> bool: return not Zinnen.van(zin).is_empty()
func _zeg(ids: Array) -> void: await r.zeg(ids.filter(_kent))
func _beeld(ding: String, naam: String, lus := false) -> void: if [naam, naam + "0"].any(func(n: String) -> bool: return Platen.heeft_ding(PLEK, n)): r.beeld(ding, naam, lus)
## De plek doet iets moois, als ze dat al kan.
func _laat(wat: String) -> void: if _doet != null and _doet.has_method(wat): await _doet.call(wat, r)

# ------------------------------------------------------------------ de plek

func _poort() -> void:
	r.opschrift("poort", "sjams", "alles" if r.is_af("poort") else [1, 2] if r.is_af("moenier") else [2] if r.is_af("pan") else [])
	r.opschrift("theepot", "sjaaj", "alles" if r.is_af("thee") else [])
	r.grapjes = {"poortbord": r.lees_bord.bind("sjams") if r.is_af("poort") else ["die_slapen_nog"]}
	if r.is_af("thee"): r.grapjes["theepot"] = r.lees_bord.bind("sjaaj")
	if not r.is_af("poort"): r.grapjes["strandpoort"] = ["dicht_eerst_het_bord"]

# ------------------------------------------------------------------ 1 en 2: goedemorgen, en wat er al is

func _begin() -> void:
	await _zeg(["pff_heel_erg_warm"])
	await r.groet("baba", "sabaahoe_l_chajr")
	await r.groet("nabil", "sabaahoe_n_noer")
	await _zeg(["hoorde_je_dat_noer", "baba_zo_n_dorst"])
	r.zeg("hoor_je_die_pan")                                 # het kind mag al tikken

func _pan() -> void:
	r.zoom("steelpan")
	await r.verschijn(SIEN, "steelpan")
	await _zeg(["die_ken_je_roep_hem"])
	if await r.roepen(SIEN) == "": return
	r.weg_met_figuur()
	r.zoom("")
	await r.wek_op("poort", [2])

func _moenier() -> void:
	r.zoom("moenier")
	await r.verschijn(MIEM, "moenier")
	await _zeg(["wie_hoort_bij_moenier"])
	if await r.roepen(MIEM) == "": return
	r.weg_met_figuur()
	r.zoom("")
	await r.wek_op("poort", [1])
	await _zeg(["die_lijkt_op_sien", "baba_schep_jij_water"])

# ------------------------------------------------------------------ 3 en 4: zo wordt een oude letter een nieuwe

func _druppels() -> void:
	await _laat("druppels")
	r.zoom("steelpan")
	await r.pauze(0.4)
	_beeld("steelpan", "steelpan#leeg")                      # de druppels zijn even weg: anders telt een kind er straks zes
	await r.verschijn(SIEN, "steelpan")
	await _zeg(["dit_is_sien"])
	await r.klank("klank_sien")
	await r.verschijn(SJIEN, "steelpan", true)
	await _zeg(["met_drie_lichtjes_sjien"])
	await r.klank("klank_sjien")
	await _zeg(["roep_zijn_naam"])
	await r.nazeggen(SJIEN)
	r.zoom("")

func _sjien() -> void:
	await r.naar_het_vlak()
	if (await r.schrijf(SJIEN, "los", "gleuf", ["eerst_de_pan"].filter(_kent), ["en_nu_drie_lichtjes"].filter(_kent))).is_empty(): return
	if ResourceLoader.exists("res://geluid/letter_sjien.ogg"): r.hoor("letter_sjien")
	await _zeg(["oude_letter_nieuwe_lichtjes", "sjien_is_thuis"])
	await r.meeroepen(SJIEN)
	await r.thuis(SJIEN)
	await _laat("kookt")
	await _zeg(["baba_niets_op_mijn_pot", "baba_eerst_lezen", "tik_op_de_pot"])

# ------------------------------------------------------------------ 5: thee

func _thee() -> void:
	await r.fluister("sjaaj", "theepot")
	if not await r.schrijf_bord("sjaaj", {"wie": ["kind", "tas", "kind"], "hulp": "pijlen", "zinnen": [["de_pan_blijft_hier"].filter(_kent), [], ["alif_geen_hand_jaa_alleen"].filter(_kent)]}): return
	if await r.lees("sjaaj", false) == "": return
	await _zeg(["sjaaj_dat_is_thee"])
	r.sluit_bord()
	r.wakker("theepot")
	r.grapjes["theepot"] = r.lees_bord.bind("sjaaj")
	await _laat("schenk")
	await r.groet("baba", "jaa_salaam")
	await _zeg(["nabil_hete_thee", "baba_juist_koel"])
	if r.gestopt: return
	r.af("thee")                                             # hier kan een kind ook stoppen
	await _zeg(["nabil_ik_wil_naar_zee", "nabil_dus_wacht_ik", "dan_zetten_wij_het_erop"])

# ------------------------------------------------------------------ 6 en 7: de poort

func _open() -> void:
	await r.fluister("sjams", "strandpoort")
	if not await r.schrijf_bord("sjams", {"wie": ["kind", "er", "er"], "hulp": "hoofd", "zinnen": [["de_eerste_heeft_lichtjes"].filter(_kent)]}): return
	if await r.lees("sjams", false) == "": return
	await _zeg(["sjams_dat_is_de_zon"])
	r.sluit_bord()
	r.wakker("poort")
	r.grapjes.erase("strandpoort")
	r.grapjes["poortbord"] = r.lees_bord.bind("sjams")
	_beeld("poortbord", "poortbord#licht")
	await _laat("open")
	await _zeg(["nabil_dan_wil_ik_een_hoed"])
	await r.groet("nabil", "sjoekran")
	await _zeg(["au_heet_zand"])
	await _laat("zucht")

static func vooruit() -> Array[Callable]:
	Strandplekken.zet_klaar()
	return Reis.vooruit([PLEK], ["baba", "nabil"])
