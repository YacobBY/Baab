# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 12: een rondje langs de drie plekken van verhaal 3, met de borden, de dieren en wat er aan spelstukken bij kwam. Het is geen verhaal: loopt een kind hierdoorheen,
## dan passen de stukken in elkaar, en wie een hoofdstukje schrijft ziet hier hoe een aanroep eruitziet. Het boek heeft zijn eigen: hoofdstuk11.gd.
##   gereedschap/spel/nepbouw.sh tmp/uit-nep12 12   &&   node gereedschap/spel/speel.mjs tmp/uit-nep12 --hoofdstuk 12
## Het begint op de markt, want daar is maar een kant op: naar de grote trap, en dan de leeszaal in.

var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)       # in het echt gebeurt dat in het slot van het vorige hoofdstukje
	r.plekken = {"markt": _markt, "grotetrap": _trap, "leeszaal": _zaal}
	if r.van_voren():
		for l: String in ["laam", "miem", "sien"]: Staat.thuis(l)      # die leert het kind onderweg, in het echt
		r.zet("haan", "markt/haan", {"houding": "open"})
		r.zet("leeuw", "leeszaal/leeuw_balie")
		r.sluit("grotetrap", "dicht_eerst_het_bord")
		r.sluit("leeszaal", "dicht_eerst_het_bord")
	await r.begin("markt")
	await r.taken([
		r.taak("dag", "markt", "tik:kratten", _dag, ["hint_bij_de_kramen", "hint_tik_op_het_ding"]),
		r.taak("vis", "markt", "tik:viskraam", _vis, ["hint_bij_de_kramen", "hint_iets_dat_sist"]).na("dag"),
		r.taak("klop", "grotetrap", "tik:boekdeur", _klop, ["hint_kijk_bij_de_trap", "hint_bij_de_grote_deur"]).na("vis"),
		r.taak("deur", "grotetrap", "tik:boekdeur", _deur, ["hint_kijk_bij_de_trap", "hint_bij_de_grote_deur"]).na("klop"),
		r.taak("trommel", "leeszaal", "tik:koektrommel", _trommel, ["hint_het_ding_weet_het", "hint_tik_op_de_trommel"]).na("deur"),
		r.taak("nacht", "leeszaal", "tik:gordijn", _nacht, ["hint_het_ding_weet_het", "hint_tik_op_het_ding"]).na("trommel"),
		r.taak("wie", "leeszaal", "tik:baliebord", _wie, ["hint_het_ding_weet_het", "hint_tik_op_het_ding"]).na("nacht")])
	await r.slot()

# ------------------------------------------------------------------ de markt

func _markt() -> void:
	r.opschrift("haan", "jawm", "alles" if r.is_af("dag") else [0, 1])
	r.opschrift("viskraam", "samak", "alles" if r.is_af("vis") else [1])
	r.opschrift("dadelkraam", "tamr", [0, 2])

## Het rondje op Waaw, en dan Miem. De haan roept om wat er staat.
func _dag() -> void:
	await r.zeg(["haan_is_het_al_dag", "kijk_dan_de_zon_schijnt", "haan_ik_lees"])
	if not await r.schrijf_bord("jawm", {"wie": ["er", "teken", "kind"], "hulp": "pijlen", "streepje": "gleuf"}): return
	if await r.lees("jawm", false) == "": return
	r.sluit_bord()
	r.wakker("haan")
	await r.groet("haan", "jaa_naas")
	await r.zeg("haan_kukelekuuu")
	for ding: String in ["luik", "luik_dadel", "huisluiken"]: r.beeld("markt/" + ding, ding + "#open")

## Eerst schrijft het kind de laatste letter, en dan springt er een van je tas vooraan bij: andersom staat er even een naar woord.
func _vis() -> void:
	if not await r.schrijf_bord("samak", {"wie": ["tas", "er", "kind"], "volgorde": [2, 0], "hulp": "pijlen"}): return
	if await r.lees("samak", false) == "": return
	r.sluit_bord()
	r.wakker("viskraam")
	for groet: String in ["tamr", "wasamak"]: await r.groet("haan", groet)
	r.open("grotetrap")

# ------------------------------------------------------------------ de grote trap

func _trap() -> void:
	r.opschrift("boekdeur", "kitaab", "alles" if r.is_af("deur") else [2, 3])
	if r.is_af("deur"): r.beeld("boekdeur", "boekdeur#open")

## Een stemmetje vraagt wie je bent, en het kind zegt wat het wil.
func _klop() -> void:
	r.beeld("luikje", "luikje#open")
	await r.groet("leeuw", "man_anta")
	await r.zeg("wie_ben_jij_vraagt_hij")
	await r.zeg("leeuw_dat_wil_ik_opschrijven" if await r.antwoorden() else "leeuw_zo_stil")
	r.beeld("luikje", "luikje#dicht")

## Kaaf vooraan met zijn i-streepje, en Taa in het midden; de andere twee staan er al.
func _deur() -> void:
	if not await r.schrijf_bord("kitaab", {"wie": ["kind", "kind", "er", "er"], "hulp": ["gleuf", "pijlen"], "streepje": ["hoofd", ""]}): return
	if await r.lees("kitaab", false) == "": return
	r.sluit_bord()
	r.wakker("boekdeur")
	r.beeld("luikje", "")
	r.beeld("boekdeur", "boekdeur#open")
	r.open("leeszaal")

# ------------------------------------------------------------------ de leeszaal

func _zaal() -> void:
	r.opschrift("trommel", "laa", "alles" if r.is_af("trommel") else [])
	r.opschrift("gordijn", "lajl", "alles" if r.is_af("nacht") else [0, 2])
	r.opschrift("balie", "man_anta", "alles" if r.is_af("wie") else [0, 1, 3, 4])

## Laam en Alif vallen elkaar in de armen.
func _trommel() -> void:
	await r.groet("leeuw", "salaam")
	if not await r.schrijf_bord("laa", {"wie": "kind", "hulp": ["pijlen", "gleuf"]}): return
	if await r.lees("laa", false) == "": return
	r.sluit_bord()
	r.wakker("trommel")
	await r.zeg("laa_dat_is_nee")

## Alleen het rondje mist nog. Daarna leest het kind het zelf, en blijft het stil, dan hoeft het geen letter meer te schrijven.
func _nacht() -> void:
	if not await r.schrijf_bord("lajl", {"wie": ["er", "teken", "er"], "streepje": "pijlen"}): return
	if await r.lees("lajl", false) == "": return
	r.sluit_bord()
	r.wakker("gordijn")
	await r.zeg("lajl_dat_is_nacht")

## Twee woorden op een bord: eerst de vraag, en dan het antwoord. Ertussen zet het kind zelf het laatste streepje, en vraagt de leeuw het zo.
func _wie() -> void:
	for q: Array in [["man_anta", "mananta_wie_ben_jij"], ["anaa_arnab", "anaaarnab_een_konijn"]]:
		await r.toon_bord(q[0], Woorden.woord(q[0])["letters"].map(func(_l: Dictionary) -> String: return "goud"))
		if await r.lees_twee(q[0], 1) == "": return
		r.sluit_bord()
		await r.zeg(q[1])
		if q[0] != "man_anta": continue
		if await r.vraag_jij() == "": return
		r.sluit_bord()
		await r.groet("leeuw", r.jij("man_anta", "man_anti"))
	r.wakker("balie")
	await r.groet("leeuw", "anaa_asad")

static func vooruit() -> Array[Callable]: return Reis.vooruit(["markt", "grotetrap", "leeszaal"], ["haan", "leeuw"])
