# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Praten en roepen op de echte plekken, in een hoofdstukje waar het kind zelf rondloopt (kern/regie/wachten.gd): bootjes kiezen, letters wekken op het plein, op de wand en op
## het roepbord, een bord dat het fornuis fluistert, groeten, en vier bootjes ver weg. Voor test_samen_roepen.gd.

const BOOTJES := ["baa", "alif"]
var r: Regie
var geroepen: Array = []

func speel(regie: Regie) -> void:
	r = regie
	r.plekken = {"kade": _kade, "plein": _plein, "werkplaats": _werk, "dak": _dak}
	if r.van_voren():
		Staat.gegevens["thuis"] = ["baa", "alif", "noen", "raa"]
		r.zet("nabil", "plein/nabil_deur", {"plaat": "nabil@kaal", "houding": "leest", "kijkt": 2})
		r.zet("baba", "werkplaats/baba")
		r.zet("rana", "dak/rana")
	await r.begin("kade")
	await r.taken([
		r.taak("roep", "kade", "vanzelf", _roep, ["hint_bootjes_op_zee"]).los(),
		r.taak("nabil", "plein", "dier:nabil", _nabil, ["hint_bij_de_deur"]),
		r.taak("wekken", "plein", "vanzelf", _wekken).na("nabil").los(),
		r.taak("noen", "plein", "vanzelf", _noen).na("nabil"),
		r.taak("wand", "werkplaats", "vanzelf", _wand).na("noen").los(),
		r.taak("fornuis", "werkplaats", "tik:fornuis", _fornuis, ["hint_bij_het_fornuis"]).na("noen").gloeit(),
		r.taak("rana", "dak", "dier:rana", _rana, ["hint_op_het_dak"]).na("fornuis"),
		r.taak("roepbord", "dak", "vanzelf", _roepbord).na("rana"),
		r.taak("ver", "dak", "vanzelf", _ver).na("roepbord"),
	])
	await r.slot()

# ------------------------------------------------------------------ de plekken

func _kade() -> void:
	r.grapjes = {"kruk": ["he_zijn_pet"]}
	r.beeld("poort", "poort#open")
	r.opschrift("poort", "baab", "alles")
	for i in 2: r.zet_bootje(BOOTJES[i], ["bananen", "leeg"][i], i)

func _plein() -> void:
	r.opschrift("deur", "naab", "alles")
	r.opschrift("raam", "naafidha")
	r.opschrift("bakker", "choebz")
	r.opschrift("fontein", "maa_hamza")

func _werk() -> void:
	for i in range(1, 9): r.opschrift("wand_%d" % i, r.kade["borden"]["wand_%d" % i]["woord"])
	r.opschrift("fornuis", "naar", "zelf")

func _dak() -> void:
	r.opschrift("hut", "ranaa", "zelf")
	r.opschrift("roepbord", "baabaa")
	for i in 4: r.zet_bootje(["alif", "raa", "baa", "noen"][i], "nacht", i)

# ------------------------------------------------------------------ wat er gebeurt

func _roep() -> void:
	await r.zeg("roep_eerst_de_bootjes")
	var over := BOOTJES.filter(func(l: String) -> bool: return not l in geroepen)
	while not over.is_empty() and not r.gestopt:
		var l: String = await r.roep_bootjes(over)
		if r.gestopt: return
		over.erase(l)
		geroepen.append(l)
		await r.vaart_binnen(l, BOOTJES.find(l))

func _nabil() -> void:
	await r.zeg(["nabil_de_bootjes", "groet:nabil:marhaban", "hallo_nabil", "nabil_kan_niet_weg", "nabil_kijk_wat_hier_staat"])
	await r.groet("nabil", "aasif")

func _wekken() -> void:
	await r.zeg(["overal_slapen_letters", "roep_ze_wakker"])
	await r.wek(["baa", "alif"])

func _noen() -> void:
	await r.schrijf("noen", "los", "pijlen", ["noen_schrijf_je_groot"])
	await r.wek(["noen"], true)

## Niet inzoomen in een losse taak: het fornuis moet te tikken blijven.
func _wand() -> void:
	await r.zeg("roep_je_letters_wakker")
	await r.wek(["baa", "alif", "noen"])
	await r.groet("baba", "jaa_salaam")
	await r.zeg("tjonge_zegt_baba")

func _fornuis() -> void:
	await r.fluister("naar", "fornuis")
	await r.schrijf("raa", "los", "pijlen")
	r.sluit_vlak()
	await r.maak_wakker("raa")

func _rana() -> void:
	await r.fluister("ranaa", "rana")
	await r.groet("rana", "anaa_ranaa")

func _roepbord() -> void:
	await r.wek(["baa", "alif"])
	await r.roepen("raa")

func _ver() -> void:
	var rij := ["alif", "raa", "baa", "noen"]
	var over := rij.duplicate()
	while not over.is_empty() and not r.gestopt:
		var l: String = await r.roep_bootjes(over)
		if r.gestopt: return
		over.erase(l)
		await r.vaart_binnen(l, rij.find(l))
