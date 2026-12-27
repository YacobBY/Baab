# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 23: het losse streepje, de twee halve bordjes, en de drie belletjes, in de winkel van de goudsmid (docs/BOUW.md, "De spelstukken van verhaal 5").
##   gereedschap/spel/nepbouw.sh tmp/uit-nep22 22   &&   node gereedschap/spel/speel.mjs tmp/uit-nep22 --hoofdstuk 23

const PLEK := "goudsmid"
var r: Regie

static func vooruit() -> Array[Callable]:
	var uit := Reis.vooruit([PLEK], ["goudsmid"])
	uit.append_array(load("res://kern/regie/luiden.gd").klaar(["chaa", "djiem", "dhaal"]))
	return uit

func speel(regie: Regie) -> void:
	r = regie
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)
	r.plekken = {PLEK: _winkel}
	if r.van_voren(): Staat.thuis("dhaal")                    # die leert het kind onderweg, in het echt
	await r.begin(PLEK)
	await r.taken([
		r.taak("streepje", PLEK, "vanzelf", _streepje),
		r.taak("helften", PLEK, "vanzelf", _helften).na("streepje"),
		r.taak("belletjes", PLEK, "vanzelf", _belletjes).na("helften"),
		r.taak("spelen", PLEK, "tik:lamp", func() -> void: await r.pauze(0.2), []).na("belletjes").anders_vanzelf(),
	])
	await r.slot()

func _zinnen(ids: Array) -> Array: return ids.filter(func(id: String) -> bool: return not Zinnen.van(id).is_empty())

func _winkel() -> void:
	r.opschrift("winkel", "dhahab", "alles")
	if r.is_af("streepje"): r.beeld("goudbord", "goudbord#licht")
	else: Goudsmidwinkel.streepje(r)
	if r.is_af("helften"): r.opschrift("wat", "maadhaa", "alles")
	if r.is_af("helften"): Goudsmidwinkel.luidt(r)

func _streepje() -> void:
	if not await r.veeg_streepje_weg("dhahaba", "dhahab", {"zinnen": _zinnen(["dat_streepje_is_te_veel"]), "hints": _zinnen(["hint_kijk_naar_het_bord", "hint_het_laatste_streepje"])}): return
	await r.lees("dhahab", false)
	r.sluit_bord()
	await Goudsmidwinkel.veeg(r)
	await Goudsmidwinkel.komt_op(r)

func _helften() -> void:
	await Goudsmidwinkel.krab_komt(r)
	Goudsmidwinkel.andere_helft(r)
	if not await r.halve_borden("maadhaa", {"na": 2, "zinnen": _zinnen(["dat_past_schuif_maar"])}): return
	await r.lees("maadhaa", false)
	r.sluit_bord()
	await Goudsmidwinkel.klik(r)
	r.opschrift("wat", "maadhaa", "alles")

func _belletjes() -> void:
	await Goudsmidwinkel.dicht(r)
	Goudsmidwinkel.luidt(r)
	await r.luiden({"zinnen": _zinnen(["trek_kort_en_dan_lang"])})
