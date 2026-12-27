# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 30: de avond op het plein, de nacht op de kade en het laatste beeld op zee, met alles wat die plekken kunnen (docs/BOUW.md: "De avond van verhaal 6", "De nacht van
## verhaal 6" en "Op zee"), in de volgorde van het verhaal maar zonder de fijne kneepjes. Wie het echte schrijft ziet hier hoe een aanroep eruitziet.
##   gereedschap/spel/nepbouw.sh tmp/uit-nep28 28   &&   node gereedschap/spel/speel.mjs tmp/uit-nep28 --hoofdstuk 30

const Pleinavond := preload("res://plekken/plein/pleinavond.gd")
const Kadenacht6 := preload("res://plekken/kade/kadenacht6.gd")
const BOOTJES := ["haa_dik", "qaaf", "ajn", "ghajn"]
var r: Regie

static func vooruit() -> Array[Callable]:
	var uit := Reis.vooruit(["plein", "kade", "zee"], ["baba", "nabil"])
	uit.append_array(load("res://kern/regie/schelpen.gd").klaar())
	return uit

func speel(regie: Regie) -> void:
	r = regie
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)
	r.avond = true
	r.plekken = {"plein": _plein, "kade": _kade, "zee": _zee}
	r.sluit("werkplaats", "nog_niet_klaar")
	r.sluit("heuvel", "nog_niet_klaar")
	if r.van_voren():
		r.zet("baba", "plein/baba6", {"plaat": "baba@rand", "houding": "zit"})
		r.zet("nabil", "kade/nabil_kruk", {"plaat": "nabil@lijst", "houding": "schrijft"})
	await r.begin("plein", {"avond": true, "staplek": "speler6"})
	await r.taken([
		r.taak("fontein", "plein", ["tik:fontein"], _fontein).anders_vanzelf(),
		r.taak("ramen", "plein", "vanzelf", _ramen).na("fontein"),
		r.taak("bootjes", "kade", "vanzelf", _bootjes).na("ramen").brengt(),
		r.taak("lijst", "kade", "vanzelf", _lijst).na("bootjes"),
		r.taak("plank", "kade", "vanzelf", _plank).na("lijst"),
		r.taak("zakt", "zee", "vanzelf", _zakt).na("plank").brengt(),
	])
	await r.slot()

func _zinnen(ids: Array) -> Array: return ids.filter(func(id: String) -> bool: return not Zinnen.van(id).is_empty())
func _zeg(ids: Array) -> void: await r.zeg(_zinnen(ids))

func _plein() -> void:
	Pleinavond.zet(r)
	r.opschrift("fontein", "maa_hamza", "alles" if r.is_af("fontein") else [0, 1])
	r.grapjes["fontein"] = r.straal_vrij if r.is_af("fontein") and r.has_method("straal_vrij") else Pleinavond.gorgelt.bind(r)
	r.grapjes["bakkerluik"] = Pleinavond.chaira.bind(r)
	if r.is_af("fontein"): r.zet_straal()

func _kade() -> void:
	Kadenacht6.zet6(r, BOOTJES if r.is_af("bootjes") else [])
	r.grapjes["schelpenmand"] = r.schelpen_vrij
	if not r.is_af("plank"): r.opschrift("lijst", "djaa_a", "alles" if r.is_af("lijst") else "")
	if r.is_af("plank"): r.opschrift("plank", "marhaban", "alles")

func _zee() -> void: Zee.nacht(r)

func _fontein() -> void:
	await Pleinavond.gorgelt(r)
	await Pleinavond.kurk(r)
	if not await r.schrijf_bord("maa_hamza", {"al": 2, "hulp": "pijlen"}): return
	if await r.lees("maa_hamza", false) == "": return
	await _zeg(["maa_dat_is_water"])
	r.sluit_bord()
	Pleinavond.stroomt(r)
	r.opschrift("fontein", "maa_hamza", "alles")

func _ramen() -> void:
	r.zet("baba", "plein/baba6", {"plaat": "baba@fontein", "houding": "zit"})
	await Pleinavond.ramen_open(r)
	await r.straal()
	r.zet("baba", "plein/baba6", {"plaat": "baba@druipt", "houding": "zit"})
	Pleinavond.ketel(r, true)
	await _zeg(["baba_nat_maar_genoeg"])
	await Pleinavond.chaira(r)
	Pleinavond.ramen_dicht(r)

func _bootjes() -> void:
	for l: String in BOOTJES:
		await Kadenacht6.draait_bij6(r, l)
		if await r.roepen(l) == "": return                   # in het echt schrijft het kind hem eerst in de lucht
		await Kadenacht6.vaart_binnen6(r, l)
		await Kadenacht6.gaat_aan(r, l)

func _lijst() -> void:
	Kadenacht6.lijst(r, "licht")
	r.toon_bord("djaa_a", ["goud", "goud", "goud"])
	if await r.lees("djaa_a", false) == "": return
	await _zeg(["djaa_a_hij_kwam"])
	r.sluit_bord()

func _plank() -> void:
	Kadenacht6.potten6(r)
	await r.pauze(1.0)
	await Kadenacht6.zakt(r)
	if not await r.schrijf_bord("marhaban", {"al": 5, "hulp": "pijlen"}): return
	if await r.lees("marhaban", false) == "": return
	r.sluit_bord()
	Kadenacht6.potten6(r, false)
	await Kadenacht6.hijst(r)
	r.opschrift("plank", "marhaban", "alles")
	await Kadenacht6.plank_aan(r, "geel")
	Kadenacht6.slot6(r)
	await r.pauze(2.0)

func _zakt() -> void: await Zee.zakt(r)
