# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 33: de spelletjes van verhaal 7 een keer (docs/BOUW.md, "De spelletjes van verhaal 7"), allemaal bij de grote trap van verhaal 3. Zo zijn ze in een echte browser te spelen voor
## de plekken en de hoofdstukjes er zijn, en wie een echt hoofdstukje schrijft ziet hier hoe een aanroep eruitziet.
##   gereedschap/spel/nepbouw.sh tmp/uit-nep33 33   &&   node gereedschap/spel/speel.mjs tmp/uit-nep33 --hoofdstuk 33
## In het echt begint het kind met vierentwintig letters (31); hier kent het er 26, dus mogen er meteen twee paren mee met de druppels.

const PLEK := "grotetrap"
const GAT := "wijzer"                                        ## in het echt: het ding `trapgat`

var r: Regie

static func vooruit() -> Array[Callable]:
	var uit := Reis.vooruit([PLEK], ["baba"])
	for wat: String in ["lampje", "druppels", "trapgat"]: uit.append_array(load("res://kern/regie/%s.gd" % wat).klaar())
	return uit

func speel(regie: Regie) -> void:
	r = regie
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)       # in het echt gebeurt dat in het slot van het vorige hoofdstukje
	r.plekken = {PLEK: _plek}
	if r.van_voren(): r.zet("baba", PLEK + "/baba")
	await r.begin(PLEK)
	await r.taken([
		r.taak("lampje", PLEK, "vanzelf", _lampje),
		r.taak("terug", PLEK, "vanzelf", _terug).na("lampje"),
		r.taak("snuiten", PLEK, "vanzelf", _snuiten).na("terug"),
		r.taak("druppels", PLEK, "vanzelf", _druppels).na("snuiten"),
		r.taak("mand", PLEK, "vanzelf", _mand).na("druppels"),
		r.taak("donker", PLEK, "vanzelf", _donker).na("mand"),
		r.taak("lamp", PLEK, "vanzelf", _lamp).na("donker"),
		r.taak("glas", PLEK, "vanzelf", _glas).na("lamp"),
		r.taak("leuning", PLEK, "vanzelf", _leuning).na("glas"),
		r.taak("naam", PLEK, "vanzelf", _naam).na("leuning"),
		r.taak("spelen", PLEK, "tik:kar", func() -> void: await r.pauze(0.2), []).na("naam").anders_vanzelf(),
	])
	await r.slot()

func _zinnen(ids: Array) -> Array: return ids.filter(func(id: String) -> bool: return not Zinnen.van(id).is_empty())

func _plek() -> void:
	r.grapjes = {}
	if r.is_af("terug"): r.grapjes[GAT] = r.trapgat_vrij       # in het echt: r.grapjes["trapgat"]
	if r.is_af("druppels"): r.grapjes["luikje"] = r.druppels_vrij      # in het echt: r.grapjes["trommel"]
	if r.is_af("lamp"): r.grapjes["boekdeur"] = r.lampje_vrij.bind(true)      # in het echt: r.grapjes["wiel"], in de lamp
	if r.is_af("naam"): r.zet_eigen_naam("wijzer")
	if r.is_af("glas"): r.grapjes["krab"] = r.glas_vrij        # in het echt: r.grapjes["glas"]
	# het lampje in de tas doet het vanzelf

func _lampje() -> void:
	if not await r.lampje({"zinnen": _zinnen(["hint_een_rondje_met_je_vinger"]), "blijft": true}): return
	await r.zeg(_zinnen(["het_liedje_is_nog_niet_af"]))
	r.lampje_weg()

func _terug() -> void:
	await r.zeg(_zinnen(["hallo_in_de_toren"]))
	if not await r.trapgat_zegt("hallo_in_de_toren"): return
	if await r.roepen("sien", null, ["saad"]) == "": return
	await r.trapgat("sien")
	r.weg_met_figuur()

func _snuiten() -> void: await r.snuiten("saad", {"zinnen": _zinnen(["een_ei_in_je_mond"])})

func _druppels() -> void: await r.druppels({"zinnen": _zinnen(["op_het_glas_wordt_alles_dun", "op_de_trommel_wordt_alles_dik"]), "bij": func(_dik: bool, _nr: int) -> void: pass})

func _mand() -> void: await r.mand_voorbij([88, 40, 94, 92], {"zinnen": _zinnen(["wachter_daar_ben_ik_weer"])})

## Zaa is al eerder thuisgekomen; hier in een keer door. Dan Daad, en er komt geen lichtje.
func _donker() -> void:
	await r.thuis("dhaa_dik")
	await r.ruitje_aan("dhaa_dik")
	await r.schrijf_donker("daad", "gleuf", [], func(_stip: Stipje) -> void: await r.zeg(_zinnen(["er_komt_geen_lichtje", "ik_ben_een_puntje"])))
	await r.thuis("daad")
	await r.ruitje_aan("daad")

func _lamp() -> void: await r.lampje({"groot": true, "bij": func(_letter: String, _nr: int) -> void: pass})

func _glas() -> void:
	var wie: String = await r.schrijf_een_van(["saad", "taa_dik", "dhaa_dik", "daad"], "hoofd", "lucht", _zinnen(["eerst_saad"]))
	if wie == "": return
	await r.over_zee(wie, [60, 90])
	await r.klank("naam_" + wie)

func _leuning() -> void: await r.roetsj(["baba", "speler", "maatje"], {"baan": [[232, 96], [214, 150], [190, 196], [160, 236], [128, 262]]})

func _naam() -> void:
	await r.eigen_naam({"kleur": "blauw", "zinnen": _zinnen(["schrijf_hem_zoals_jij_wilt"])})
	r.zet_eigen_naam("wijzer")
