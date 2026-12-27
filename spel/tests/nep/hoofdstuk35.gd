# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 35: alles wat er in de lamp gebeurt een keer (docs/BOUW.md, "De lamp"), in de volgorde van het verhaal. Zo is de plek in een echte browser te zien voor het echte er is, en wie
## het echte schrijft ziet hier hoe elke aanroep eruitziet.
##   gereedschap/spel/nepbouw.sh tmp/uit-nep35 35   &&   node gereedschap/spel/speel.mjs tmp/uit-nep35 --hoofdstuk 35

const PLEK := "lamp"
const VIER := ["saad", "taa_dik", "dhaa_dik", "daad"]
const VRAAG := {"saad": "eerst_saad", "taa_dik": "nu_taa_dik", "dhaa_dik": "nu_dhaa_dik", "daad": "en_de_laatste"}

var r: Regie

static func vooruit() -> Array[Callable]:
	var uit := Reis.vooruit([PLEK], ["baba", "wachter@bril"])
	uit.append_array(load("res://kern/regie/lampje.gd").klaar(true))
	return uit

func speel(regie: Regie) -> void:
	r = regie
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)
	r.avond = true                                           # het is er altijd nacht
	r.plekken = {PLEK: _lamp}
	if r.van_voren(): r.zet("baba", PLEK + "/baba", {"plaat": "baba@wachter"})
	await r.begin(PLEK, {"avond": true, "maatje": "stip@bordje"})
	var taken: Array = [
		r.taak("aansteken", PLEK, "vanzelf", _aansteken),
		r.taak("wiel", PLEK, "tik:wiel", _wiel, _zinnen(["hint_kijk_bij_de_lamp", "hint_het_grote_wiel"])).na("aansteken"),
		r.taak("glas", PLEK, "vanzelf", _glas).na("wiel")]
	for i in 4: taken.append(r.taak("bootje_%d" % i, PLEK, "vanzelf", _bootje).na("glas" if i == 0 else "bootje_%d" % (i - 1)))
	taken.append(r.taak("leuning", PLEK, "tik:leuning", _leuning, _zinnen(["hint_kijk_bij_baba", "hint_de_lange_leuning"])).na("bootje_3").anders_vanzelf())
	await r.taken(taken)
	await r.slot()

func _zinnen(ids: Array) -> Array: return ids.filter(func(id: String) -> bool: return not Zinnen.van(id).is_empty())
func _thuis() -> Array: return VIER.filter(func(l: String) -> bool: return r.reis.haven.binnen.has("lamp/" + l))

func _lamp() -> void:
	Lampkamer.zet(r, _thuis())
	if r.is_af("wiel"): r.grapjes["wiel"] = r.lampje_vrij.bind(true)
	if r.is_af("bootje_3"): r.grapjes["glas"] = r.glas_vrij

func _aansteken() -> void:
	await Lampkamer.wachter_eraf(r)
	r.zeg(_zinnen(["wachter_olie_en_vuur"]))
	await Lampkamer.olie(r)
	await Lampkamer.vlam(r)
	await r.loopt("wachter", "wachter_wiel")
	await r.zeg(_zinnen(["wachter_doe_jij_het_wiel"]))

func _wiel() -> void:
	await Lampkamer.gaat_aan(r)
	await r.lampje({"groot": true, "bij": Lampkamer.straat.bind(r)})
	Lampkamer.stad_aan(r)
	await r.zeg(_zinnen(["baba_wat_is_het_hier_mooi"]))

func _glas() -> void:
	await Lampkamer.aan_het_glas(r)
	r.zet("baba", "lamp/glas_baba")
	r.zet("wachter", "lamp/glas_wachter")
	await r.zeg(_zinnen(["op_zee_zoeken_er_nog_vier"]))

func _bootje() -> void:
	var nog := VIER.filter(func(l: String) -> bool: return not l in _thuis())
	var l := await r.schrijf_een_van(nog, "hoofd", "lucht", _zinnen([VRAAG[nog[0]]]))
	if l == "": return
	await r.over_zee(l, r.kade["letters"][l])
	await Lampkamer.draait_bij(r, l)
	r.zoom("boot_" + l)
	await r.pauze(1.6)
	r.zoom("")
	await Lampkamer.vaart_binnen(r, l)

func _leuning() -> void:
	await Lampkamer.terug(r)
	r.weg("wachter")
	r.zet("baba", "lamp/baba_trap")
	await r.zeg(_zinnen(["de_leuning_tik_maar"]))
	Lampkamer.leuning(r)
	await r.roetsj(["baba", "speler", "maatje"])
