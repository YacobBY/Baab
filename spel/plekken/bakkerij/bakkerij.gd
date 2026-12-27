# SPDX-License-Identifier: GPL-3.0-or-later
class_name Bakkerij
extends RefCounted
## Wat er in de bakkerij beweegt (docs/VERHAAL-5.md, hoofdstukje 4). Alles wat blijft staan gaat met r.beeld, dus de reis onthoudt het: komt het kind terug, dan staat het weer zo.
## Wie waar staat zegt het hoofdstukje zelf (r.zet("nabil", "bakkerij/nabil_kist", {"plaat": "nabil@broodkist"})): hier staan alleen de dingen.
##   Bakkerij.oven(r, "open")             het deurtje: dicht, open, of na (hij gloeit alleen nog)
##   await Bakkerij.bakt(r, f)            de schep erin, het wordt dik en bruin achter het ruitje, en het deurtje gaat open. f() gebeurt als het brood er net uit is; dan hangt de schep er weer
##   await Bakkerij.fff(r)                het deksel van de kist wipt op, en er blaast iemand
##   Bakkerij.kist_open(r)                het deksel leunt erachter. Zet daarna Nabil erin. Met Bakkerij.kist_vol(r) zitten er broden in, en kist_weg(r): Nabil draagt hem
##   Bakkerij.pet_zweeft(r)               de pet blijft boven zijn kop hangen, op de wind. Met false is hij weg
##   Bakkerij.plop(r)                     Nabil schiet eruit, als een kurk, en het deksel valt dicht. Zet hem daarna op `nabil`: achter de kist, want op de voorkant staat zijn bord
##   await Bakkerij.rolt_op(r)            de bakker rolt een sliertje deeg op tot een rond broodje. De bakplaat gaat daarvoor van de tafel
##   await Bakkerij.wordt_donker(r)       alleen de oven gloeit nog, en buiten is het nacht. Met wordt_licht(r) brandt het vuur weer, en buiten blijft het donker

const PLEK := "bakkerij/"

static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get(PLEK + ding, [""])[0])
static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: if r.op_plek(): r.beeld(PLEK + ding, naam, lus)

static func oven(r: Regie, stand: String) -> void:
	if stand == "open": r.hoor("oven_open")
	elif stand == "dicht" and _nu(r, "oven").begins_with("oven#open"): r.hoor("oven_dicht")
	_zet(r, "oven", "oven#" + stand, true)

static func bakt(r: Regie, f := Callable()) -> void:
	oven(r, "open")
	_zet(r, "schep", "schep#weg")
	r.hoor("schep_steen")
	await r.pauze(0.5)
	oven(r, "dicht")
	r.hoor("vuur_gloeit")
	for stand: String in ["rauw", "dik", "bruin"]:
		_zet(r, "oven", "oven#" + stand)
		await r.pauze(0.7)
	oven(r, "open")
	_zet(r, "ovenbrood", "ovenbrood#0")
	r.hoor("plof")
	for i in 4:
		if not r.op_plek(): break
		r.wereld.zet_beeld("ovenbrood", "ovenbrood#%d" % (i % 2))
		await r.pauze(0.14)
	if f.is_valid(): f.call()
	_zet(r, "ovenbrood", "niets")
	await r.pauze(0.3)
	oven(r, "dicht")
	_zet(r, "schep", "schep#0")

static func fff(r: Regie) -> void:
	if not _nu(r, "kist") in ["", "kist#dicht"]: return
	r.hoor("slurf_fff")
	if Hoofd.rust: return
	for stand: String in ["wip0", "wip1", "wip0", "wip1", "wip1", "wip0", "dicht"]:
		if not r.op_plek() or not _nu(r, "kist") in ["", "kist#dicht"]: return
		r.wereld.zet_beeld("kist", "kist#" + stand)
		await r.pauze(0.16)
	r.hoor("kist_wipt")

static func kist_open(r: Regie) -> void:
	r.hoor("kist_open")
	r.geen_grapje("kist")                                   # het deksel kan niet meer wippen
	_zet(r, "kist", "kist#open")
static func kist_vol(r: Regie) -> void:
	r.geen_grapje("kist")
	_zet(r, "kist", "kist#vol")
	_zet(r, "kistbord", "niets")
static func kist_weg(r: Regie) -> void:
	r.geen_grapje("kist")
	for d: String in ["kist", "kistbord"]: _zet(r, d, "niets")

static func pet_zweeft(r: Regie, ja := true) -> void:
	if ja: r.hoor("slurf_fff", -4.0)
	_zet(r, "pet", "pet" if ja else "niets", ja)

static func plop(r: Regie) -> void:
	pet_zweeft(r, false)
	r.hoor("kurk")
	_zet(r, "kist", "kist#toe")

static func rolt_op(r: Regie) -> void:
	_zet(r, "bakplaat", "niets")
	r.hoor("deeg_rolt")
	for stand: String in ["sliert", "half", "rond"]:
		_zet(r, "rolbrood", "rolbrood#" + stand)
		await r.pauze(0.7)

static func wordt_donker(r: Regie, s := 2.6) -> void:
	oven(r, "na")
	_zet(r, "raam", "raam#avond")
	_zet(r, "deur", "deur#avond")
	if r.op_plek(): await Ovenlicht.naar(r.wereld, 1.0, s)

static func wordt_licht(r: Regie, s := 1.6) -> void:
	oven(r, "dicht")
	if r.op_plek(): await Ovenlicht.naar(r.wereld, 0.35, s)
