# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 18: elk nieuw spelstuk van verhaal 4 een keer (docs/BOUW.md, "De spelstukken van verhaal 4"), op een plek die er al is. Zo zijn ze in een echte browser te spelen
## voor het hoofdstukje er is, en wie het echte schrijft ziet hier hoe een aanroep eruitziet.
##   gereedschap/spel/nepbouw.sh tmp/uit-nep18 18   &&   node gereedschap/spel/speel.mjs tmp/uit-nep18 --hoofdstuk 18

const PLEK := "beerhut"
const BED := {"baa": "boem", "jaa": "jawm", "thaa": "thoem"}

var r: Regie

static func vooruit() -> Array[Callable]:
	var uit: Array[Callable] = load("res://kern/regie/knikkerbaan.gd").klaar(["zaaj"])
	uit.append_array(load("res://kern/regie/puntwerk.gd").klaar(["nawm", "0", "boem", "jawm", "thoem"]))
	uit.append_array(load("res://kern/regie/puntwerk.gd").klaar(["kabier", "1", "kathier"]))
	return uit

func speel(regie: Regie) -> void:
	r = regie
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)       # in het echt gebeurt dat in het slot van het vorige hoofdstukje
	r.plekken = {PLEK: _hut}
	r.sluit("strand", "nog_niet_klaar")
	await r.begin(PLEK)
	await r.taken([
		r.taak("mond", PLEK, "vanzelf", _mond),
		r.taak("bed", PLEK, "vanzelf", _bed).na("mond"),
		r.taak("baan", PLEK, "vanzelf", _baan).na("bed"),
		r.taak("kar", PLEK, "vanzelf", _kar).na("baan"),
		r.taak("smaak", PLEK, "vanzelf", _smaak).na("kar"),
		r.taak("spelen", PLEK, "tik:boei", func() -> void: await r.pauze(0.2), []).na("smaak").anders_vanzelf(),
	])
	await r.slot()

func _hut() -> void: r.grapjes = {"tafeltje": r.knikker_vrij, "raampje": r.kies_puntjes.bind("kabier", 1, {"anders": {"thaa": "kathier"}, "zweven": 3, "vrij": true})}

func _mond() -> void:
	await r.snuit("th", {"tong": ["steek_je_tong_uit"], "blaast": ["en_nu_blazen"], "klank": "klank_thaa"})
	r.snuit_weg()

func _bed() -> void:
	if await r.kies_puntjes("nawm", 0, {"anders": BED, "zinnen": ["luister_naar_het_bed"], "zeg": func(_wie: String, _keer: int) -> void: await r.pauze(0.6)}) == "": return
	await r.lees("nawm", false)
	r.sluit_bord()

func _baan() -> void:
	if not await r.knikkerbaan_toon("raa"): return
	await r.pauze(0.6)
	if not await r.knikkerbaan("zaaj", {"zinnen": ["maak_een_baan"], "lichtje": ["lichtje_een_boven"]}): return
	await r.knikker_nog_eens()
	await r.zeg("zaaj_is_thuis")
	await r.thuis("zaaj")
	await r.meeroepen("zaaj")

func _kar() -> void:
	r.toon_bord("kathier", ["goud", "goud", "goud", "goud"])
	await r.pauze(0.6)
	if await r.kies_puntjes("kabier", 1, {"anders": {"thaa": "kathier"}, "zweven": 3, "zeg": func(_wie: String, _keer: int) -> void: await r.pauze(0.6)}) == "": return
	await r.lees("kabier", false)
	r.sluit_bord()

func _smaak() -> void:
	if await r.vul_het_gat("mawz", 0, {"ook": {"laam": "lawz"}, "hulp": "pijlen", "straks": [2], "kaal": [1], "zinnen": ["banaan_of_amandel"]}) == "": return
	var werd: String = r.bord.woord
	if not await r.schrijf_bord(werd, {"wie": ["er", "er", "kind"], "hulp": "pijlen", "zinnen": [[], [], ["daar_is_de_bij_weer"]]}): return
	await r.lees(werd, false)
	r.sluit_bord()
