# SPDX-License-Identifier: GPL-3.0-or-later
class_name Beerhut
extends RefCounted
## Wat er in het hutje van de beer beweegt (docs/VERHAAL-4.md, hoofdstukje 2). Alles wat blijft staan gaat met r.beeld, dus de reis onthoudt het: komt het kind terug, dan staat het weer zo.
## Waar de beer is zegt het hoofdstukje zelf (r.zet("beer", "beerhut/beer_bed", ...)): hier staan alleen de dingen.
##   await Beerhut.uilen_komen(r)         de deken gaat plat, en drie uilen komen er een voor een onder vandaan
##   await Beerhut.oehoe(r)               ze roepen, door elkaar;   Beerhut.uilen(r, "scheef")   zo kijken ze: kijkt, scheef, snavel
##   await Beerhut.knoflook_in_bed(r)     de streng gaat van de spijker, in het bed, en de uilen steken hun snavel onder hun vleugel
##   await Beerhut.uilen_weg(r)           het luik open, en ze vliegen achter elkaar het raampje uit; dan valt het weer dicht
##   Beerhut.in_bed(r, "slaapt")          de deken over de beer heen: "slaapt" (hij ademt), "overeind" (alleen over zijn benen), "" (niemand)
##   await Beerhut.gebeurt(r, "jawm")     wat er op het bord staat gebeurt: boem, thoem, jawm of nawm, met de beer overeind in bed
##   Beerhut.weer_gewoon(r)               en alles is weer zoals het was
##   await Beerhut.smelt(r)               het ijsje smelt, tot het bakje leeg is
## Wil de eigenaar geen uilen of knoflook in bed, dan veranderen alleen uilen_komen, knoflook_in_bed en gebeurt.

const PLEK := "beerhut/"

static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get(PLEK + ding, [""])[0])
static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: if r.op_plek(): r.beeld(PLEK + ding, naam, lus)
static func er_zijn_uilen(r: Regie) -> bool: return _nu(r, "uil_0").begins_with("uil_0#")

static func uilen(r: Regie, stand: String) -> void: for i in 3: _zet(r, "uil_%d" % i, "uil_%d#%s" % [i, stand])

static func uilen_komen(r: Regie) -> void:
	if not Hoofd.rust: for i: int in [2, 0, 1]:
		if not r.op_plek(): return
		r.wereld.zet_beeld("deken", "deken#bobbel%d" % i)
		await r.pauze(0.18)
	_zet(r, "deken", "deken#plat")
	r.hoor("doek")
	for i: int in [1, 0, 2]:
		r.hoor("plop")
		_zet(r, "uil_%d" % i, "uil_%d#kijkt" % i)
		await r.pauze(0.24)

static func oehoe(r: Regie) -> void:
	for keer in 2:
		if er_zijn_uilen(r): r.hoor("uil_oehoe")
		for i in 3:
			if not r.op_plek() or not er_zijn_uilen(r): return
			r.wereld.zet_beeld("uil_%d" % i, "uil_%d#oehoe" % i)
			await r.pauze(0.16)
		await r.pauze(0.2)
		uilen(r, "kijkt")
		await r.pauze(0.12)

static func knoflook_in_bed(r: Regie) -> void:
	r.hoor("touw")
	_zet(r, "knoflook", "knoflook#weg")
	await r.pauze(0.5)
	r.hoor("plof")
	_zet(r, "knoflook_bed", "knoflook_bed#0")
	if not er_zijn_uilen(r): return
	await r.pauze(0.5)
	for i in 3:
		_zet(r, "uil_%d" % i, "uil_%d#snavel" % i)
		await r.pauze(0.2)

static func uilen_weg(r: Regie) -> void:
	r.hoor("luikje_open")
	_zet(r, "raampje", "raampje#open")
	await r.pauze(0.3)
	var over := [3]
	for i: int in [2, 1, 0]:
		var vliegt := func() -> void:
			if not Hoofd.rust and r.op_plek(): await r.toon("uil_%d" % i, r.kade["valt"]["uil_%d" % i])
			_zet(r, "uil_%d" % i, "niets")
			over[0] -= 1
		vliegt.call()
		await r.pauze(0.5)                                   # de volgende gaat al als deze nog vliegt: achter elkaar aan
	await r.tot(func() -> bool: return over[0] <= 0, 4.0)
	await r.pauze(0.2)
	r.hoor("luikje_dicht")
	_zet(r, "raampje", "raampje#dicht")

static func in_bed(r: Regie, hoe: String) -> void:
	_zet(r, "kussen", "kussen#0" if hoe != "" else "niets")
	if hoe == "slaapt":
		_zet(r, "deken", "deken#slaapt", true)
		r.hoor("snurk_th")
	else: _zet(r, "deken", "deken#overeind" if hoe == "overeind" else "deken#plat")

static func gebeurt(r: Regie, woord: String) -> void:
	weer_gewoon(r)
	match woord:
		"boem":                                                 # daar zijn ze weer: drie koppen door het raampje
			r.hoor("luikje_open")
			_zet(r, "raampje", "raampje#uilen")
		"thoem": await knoflook_in_bed(r)
		"jawm":                                                 # klap: het is dag
			r.hoor("luiken_open")
			_zet(r, "raampje", "raampje#open")
			_zet(r, "zonlicht", "zonlicht#open")
		"nawm": in_bed(r, "slaapt")
	await r.pauze(0.4)

## De streng hangt weer aan zijn spijker, het luik is dicht, en de sloffen staan bij de deur.
static func weer_gewoon(r: Regie) -> void:
	_zet(r, "raampje", "raampje#dicht")
	_zet(r, "zonlicht", "niets")
	_zet(r, "knoflook_bed", "niets")
	_zet(r, "knoflook", "knoflook")
	_zet(r, "sloffen", "sloffen")

static func smelt(r: Regie) -> void:
	for stand: String in ["smelt0", "smelt1", "leeg"]:
		_zet(r, "ijsje", "ijsje#" + stand)
		r.hoor("druppel")
		await r.pauze(0.6)
