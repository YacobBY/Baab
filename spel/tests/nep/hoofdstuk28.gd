# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 28: de spelletjes van verhaal 6 een keer (docs/BOUW.md, "De spelletjes van verhaal 6"), allemaal op zee. Zo zijn ze in een echte browser te spelen voor de
## hoofdstukjes er zijn, en wie een echt hoofdstukje schrijft ziet hier hoe een aanroep eruitziet.
##   gereedschap/spel/nepbouw.sh tmp/uit-nep28 28   &&   node gereedschap/spel/speel.mjs tmp/uit-nep28 --hoofdstuk 28

const PLEK := "zee"
const STRAAL := {"van": [60, 246], "hoog": 120, "bak": [60, 262, 20]}      ## in het echt staat dat in plein.json; hier spuit hij uit de boot

var r: Regie

static func vooruit() -> Array[Callable]:
	var uit := Reis.vooruit([PLEK], ["ooievaar"])
	uit.append_array(load("res://kern/regie/sleep.gd").klaar())
	uit.append_array(load("res://kern/regie/schelpen.gd").klaar())
	return uit

func speel(regie: Regie) -> void:
	r = regie
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)       # in het echt gebeurt dat in het slot van het vorige hoofdstukje
	r.plekken = {PLEK: _zee}
	if r.van_voren(): r.zet("ooievaar", PLEK + "/qamar_rand")
	await r.begin(PLEK)
	await r.taken([
		r.taak("lichtje", PLEK, "vanzelf", _lichtje),
		r.taak("keel", PLEK, "vanzelf", _keel).na("lichtje"),
		r.taak("schelpen", PLEK, "vanzelf", _schelpen).na("keel"),
		r.taak("sleep", PLEK, "vanzelf", _sleep).na("schelpen"),
		r.taak("mist", PLEK, "vanzelf", _mist).na("sleep"),
		r.taak("straal", PLEK, "vanzelf", _straal).na("mist"),
		r.taak("spelen", PLEK, "tik:zeil", func() -> void: await r.pauze(0.2), []).na("straal").anders_vanzelf(),
	])
	await r.slot()

func _zinnen(ids: Array) -> Array: return ids.filter(func(id: String) -> bool: return not Zinnen.van(id).is_empty())

func _zee() -> void:
	Zee.open_zee(r)
	r.kade["straal"] = STRAAL
	r.grapjes = {"zee": r.sleep_vrij, "boot": r.schelpen_vrij}      # in het echt: water, en schelpenmand
	if r.is_af("straal"): r.zet_straal()

## De honingpot van hoofdstukje 26: het lichtje eraf, en er staan bijen.
func _lichtje() -> void:
	if not await r.lichtje_los("nahl", 1, {"boven": "nachl", "buik": "djiem", "zinnen": _zinnen(["dat_lichtje_zit_los"])}): return
	await r.lees("nahl", false)
	r.sluit_bord()

func _keel() -> void:
	await r.snuit("keel_haa_dik", {"klank": "klank_haa_dik", "naast": "keel_haa"})
	await r.pauze(1.5)
	r.snuit_weg()

func _schelpen() -> void: await r.schelpen({"zinnen": _zinnen(["twee_dezelfde_schelpen"]), "pot": "glas"})

func _sleep() -> void: await r.sleep({"zinnen": _zinnen(["jij_mag_sturen"]), "hand": _zinnen(["ze_geven_elkaar_een_hand"])})

func _mist() -> void: await r.sleep({"mist": true, "lantaarns": ["faa", "qaaf"], "letters": ["noen"], "zinnen": _zinnen(["vaar_er_maar_naartoe"])})

func _straal() -> void: await r.straal()
