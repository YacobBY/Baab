# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 24 dat meteen in het bakspel begint (docs/BOUW.md, "Letterbroden bakken"): een ronde met een oven, en daarna zo vaak het kind wil, met twee. Is het kind klaar, dan staat het in
## de bakkerij, en begint een tik op de oven weer van voren af aan.
##   gereedschap/spel/nepbouw.sh tmp/uit-bakken bakken   &&   node gereedschap/spel/speel.mjs tmp/uit-bakken --hoofdstuk 24 --adres "rondes=1"

const PLEK := "bakkerij"
const Ovenlicht := preload("res://plekken/bakkerij/ovenlicht.gd")
## De eerste ronde ligt vast: zes klanten die er leuk naast elkaar uitzien, letters die niet op elkaar lijken, en aan het eind een woord.
const EERSTE := [["beer", "baa"], ["noera", "daal"], ["goudsmid", "noen"], ["baba", "raa"], ["yara", "sien"], ["wasbeer", "choebz", true]]
## Wat een kind bij dit hoofdstukje al schreef: zo is er bij de ene letter meer hulp dan bij de andere, net als in het echt.
const SCHREEF := {"gleuf": ["djiem", "dhaal", "chaa"], "pijlen": ["noen", "raa", "daal", "sien", "taa", "miem", "kaaf", "laam", "haa", "sjien", "zaaj", "thaa"], "hoofd": ["baa", "alif", "waaw", "jaa"]}

var r: Regie

static func vooruit() -> Array[Callable]:
	var uit := Reis.vooruit([PLEK], ["bakker"])
	uit.append_array(load("res://kern/regie/bakken.gd").klaar())
	return uit

func speel(regie: Regie) -> void:
	r = regie
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)       # in het echt gebeurt dat in het slot van het vorige hoofdstukje
	for hulp: String in SCHREEF: for l: String in SCHREEF[hulp]: if not Staat.gegevens["geschreven"].has(l): Staat.schreef(l, hulp)
	r.plekken = {PLEK: _plek}
	r.sluit("bakker", "nog_niet_klaar")
	if r.van_voren(): r.zet("bakker", PLEK + "/bakker")
	await r.begin(PLEK)
	await r.taken([
		r.taak("bakken", PLEK, "vanzelf", _bakken),
		r.taak("nog", PLEK, "tik:oven", r.pauze.bind(0.2)).na("bakken").gloeit(),
		r.taak("weer", PLEK, "vanzelf", _weer).na("nog"),
	])
	await r.slot()

func _plek() -> void:
	Ovenlicht.zet(r.wereld, 0.0)
	r.opschrift("raam", "ladhiedh", "alles")
	r.opschrift("kist", "fiel", "alles")
	r.opschrift("vlag", "chajr", "alles")

func _bakken() -> void: await r.bakken({"bestellingen": EERSTE} if not Staat.heeft("bakken_ronde") else {})

var _keer := 0
## Tikt het kind op de oven, dan begint het weer: zo vaak het wil. Voor de proefspeler: --adres "rondes=1" = nog een ronde, en dan is het hoofdstukje uit.
func _weer() -> void:
	var rondes := Brug.uit_adres("rondes")
	while r.op_plek() and _keer < (int(rondes) if rondes != "" else 100):
		_keer += 1
		if not await r.bakken({"opening": _keer < 2}): return
		if _keer == int(rondes) and rondes != "": return
		if await r.tik("oven", [], "") == "" or r.gestopt: return
