# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 33 in de echte kamer van de wachter: alles wat de plek kan een keer achter elkaar (docs/BOUW.md, "De kamer van de wachter"), in de volgorde van VERHAAL-7.md, hoofdstukje 3.
## Er wordt niets geschreven of gelezen: dat doet het echte hoofdstukje. Wie dat schrijft ziet hier hoe een aanroep eruitziet.
##   gereedschap/spel/nepbouw.sh tmp/uit-kamer 33kamer   &&   node gereedschap/spel/speel.mjs tmp/uit-kamer --hoofdstuk 33
const PLEK := "wachterskamer"

var r: Regie
var hommel: Sprite2D

static func vooruit() -> Array[Callable]:
	var uit := Reis.vooruit([PLEK], ["baba", "wachter"])
	uit.append_array(load("res://kern/regie/druppels.gd").klaar("kamer"))
	return uit

func speel(regie: Regie) -> void:
	r = regie
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)
	r.plekken = {PLEK: _plek}
	r.sluit("trapgat", [])                                   # het echte hoofdstukje laat het kind hier heen en weer lopen
	if r.van_voren(): r.zet("baba", PLEK + "/baba_trommel", {"plaat": "baba@trommel"})
	await r.begin(PLEK)
	await r.taken([
		r.taak("mand", PLEK, "vanzelf", _mand),
		r.taak("schaduw", PLEK, "tik:raam", _schaduw, _zinnen(["hint_waar_de_zon_is", "hint_bij_de_vensterbank"])).na("mand"),
		r.taak("doos", PLEK, "tik:brillendoos", _doos, _zinnen(["hint_kijk_naast_het_bed", "hint_bij_het_haakje"])).na("schaduw"),
		r.taak("bril", PLEK, "dier:wachter", _bril, _zinnen(["hint_kijk_naar_de_wachter", "hint_op_zijn_kop"])).na("doos"),
		r.taak("plank", PLEK, "vanzelf", _plank).na("bril"),
		r.taak("snoep", PLEK, "tik:snoepdoos", _snoep).na("plank"),
		r.taak("spelen", PLEK, "tik:trommel", func() -> void: await r.druppels({"waar": "kamer"})).na("snoep"),
	])
	await r.slot()

func _plek() -> void:
	r.grapjes = {}
	r.opschrift("trommel", "tabl", "alles")
	r.opschrift("gordijn", "dhill", "alles" if r.is_af("schaduw") else [])
	r.opschrift("doos", "naddhaara", "alles" if r.is_af("doos") else [1, 2, 3])
	r.opschrift("plank", "alaa", "alles" if r.is_af("plank") else [])
	if r.is_af("schaduw"):
		r.grapjes["gordijn"] = Wachterskamer.gordijn_om.bind(r)
		hommel = Wachterskamer.zafir(r)
	if r.is_af("mand"): r.grapjes["trommel"] = r.druppels_vrij.bind("kamer")
	if r.is_af("plank"): r.opschrift("snoep", "halwaa", "alles")

func _zinnen(ids: Array) -> Array: return ids.filter(func(id: String) -> bool: return not Zinnen.van(id).is_empty())

func _mand() -> void:
	Wachterskamer.trommel_neer(r)
	r.zet("baba", PLEK + "/baba", {"plaat": "baba@rand", "houding": "zit"})
	await Wachterskamer.mand_komt(r)
	await r.zoom("raam")
	await Wachterskamer.mand_trekt(r)
	await r.zeg(_zinnen(["wachter_nabil_trekt_nog", "trommel_jij"]))
	await r.zoom("trommel")
	var f: LetterFiguur = await r.verschijn("taa_dik", "trommel")      # in het echt schrijft het kind hem
	await r.pauze(0.8)
	r.weg_met_figuur()
	r.beeld("trommel", "trommel#licht")
	await Wachterskamer.tok(r)
	await r.zoom("")
	await Wachterskamer.mand_zakt(r)
	await Wachterskamer.rolt_binnen(r)
	r.hoor("hommel_schaduw")
	Wachterskamer.schaduw(r)
	await r.zoom("schaduw")
	await r.zeg(_zinnen(["wat_is_dat_bij_het_raam"]))
	await r.zoom("")

func _schaduw() -> void:
	hommel = Wachterskamer.zafir(r)
	await r.zoom("raam")
	await r.zeg(_zinnen(["het_is_maar_een_hommel"]))
	await r.zoom("")
	r.hoor("hommel_zoemt")
	await hommel.vliegt(Wachterskamer.punt(r, "zafir_trommel"))
	await r.verschijn("dhaa_dik", "trommel", true)
	await r.pauze(0.8)
	r.weg_met_figuur()
	await hommel.vliegt(Wachterskamer.punt(r, "zafir"))
	hommel.zit()
	r.beeld("gordijn", "gordijn#licht")
	r.opschrift("gordijn", "dhill", "alles")
	await Wachterskamer.gordijn(r, true)
	await r.pauze(0.5)
	await Wachterskamer.gordijn(r, false)
	Wachterskamer.schaduw(r, false)
	Wachterskamer.zafir_bordje(r)
	r.opschrift("zafir", "dhaafir", "alles")
	r.grapjes["gordijn"] = Wachterskamer.gordijn_om.bind(r)

func _doos() -> void:
	await r.loopt("wachter", "wachter_baba")
	await r.zeg(_zinnen(["wachter_dag_kast", "baba_ik_ben_geen_kast"]))
	await r.zoom("doos")
	r.opschrift("doos", "naddhaara", "alles")
	r.beeld("brillendoos", "brillendoos#licht")
	await Wachterskamer.doos_open(r)
	await r.zeg(_zinnen(["wachter_leeg_al_heel_lang", "waar_is_hij_dan"]))
	await r.zoom("")

func _bril() -> void:
	Wachterskamer.bril(r)
	await r.zoom("wachter")
	await r.zeg(_zinnen(["wachter_daar_ben_je"]))
	await r.zoom("")

func _plank() -> void:
	await r.zoom("plank")
	await Wachterskamer.lichtjes(r)
	r.opschrift("plank", "alaa", "alles")
	r.beeld("plank", "plank#licht")
	await r.zoom("kussen")
	r.zet("baba", PLEK + "/baba_sta", {"plaat": "baba"})
	await Wachterskamer.van_het_kussen(r)
	await r.zoom("")
	await Wachterskamer.op_de_plank(r)
	r.opschrift("snoep", "halwaa", "alles")

func _snoep() -> void:
	r.beeld("snoepdoos", "snoepdoos#licht")
	await Wachterskamer.snoep(r)
	r.zet("maatje", "", {"plaat": "stip@snoep"})
	r.houding("wachter", "snoept")
	await r.zeg(_zinnen(["nu_heb_ik_echt_een_ei"]))
