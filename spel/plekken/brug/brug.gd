# SPDX-License-Identifier: GPL-3.0-or-later
class_name Ophaalbrug
extends RefCounted
## Wat er bij de brug beweegt (docs/VERHAAL-5.md, hoofdstukje 2). Alles wat blijft staan gaat met r.beeld, dus de reis onthoudt het: komt het kind terug, dan staat het weer zo.  (`Brug` is iets anders: kern/brug.gd.)
##   await Ophaalbrug.mand_open(r)        het deksel vliegt open, en Rana zit erin (rana@broodmand: haar mand zit in haar plaatje, dus die van de plek is dan weg)
##   Ophaalbrug.mand_leeg(r)              de mand staat er weer, open en leeg. Zet Rana dan zelf ergens neer: r.zet("rana", "brug/rana", {"plaat": "rana"})
##   await Ophaalbrug.zakt(r)             krrr, de kettingen; de brug zakt, en valt met een plof op de rand. Nu kan iedereen eroverheen
##   Ophaalbrug.ligt(r) -> bool
##   await Ophaalbrug.veert(r)            iemand springt in het midden: hij veert
##   Ophaalbrug.hoopje(r)                 het hoopje staat er, met het bordje er scheef in; met true erachter staat Rana erop (rana@hoopje, trots)
##   await Ophaalbrug.bord_bij_het_pad(r) jij zet het bordje recht bij het pad. De letters: r.opschrift("pad", "djabal", "alles")
##   await Ophaalbrug.hoopje_loopt_weg(r) het hoopje schudt en schuift opzij, met Rana er nog op (op rana_hoop, en daarna op rana_hoop_opzij). hoopje_leeg(r): ze is eraf
##   await Ophaalbrug.meer_hoopjes(r)     er komt er een naast, en nog een
##   await Ophaalbrug.wind(r)             het waait over de berg: de bel wiebelt, heel in de verte. Dj... dj...
##   var b := await Ophaalbrug.bel(r)     de bel van dichtbij, en verder in belplaat.gd: await b.waait(), r.verschijn("djiem", "bel"), await b.dicht()

const PLEK := "brug/"
const Belplaat := preload("res://plekken/brug/belplaat.gd")

static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get(PLEK + ding, [""])[0])
static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: if r.op_plek(): r.beeld(PLEK + ding, naam, lus)
static func ligt(r: Regie) -> bool: return _nu(r, "brug") == "brug#neer"

static func mand_open(r: Regie) -> void:
	r.hoor("mand_kraakt")
	for naam: String in ["kraakt", "dicht", "staart", "kraakt"]:
		if r.op_plek(): r.wereld.zet_beeld("broodmand", "broodmand#" + naam)
		await r.pauze(0.16)
	r.hoor("deksel_op")
	_zet(r, "broodmand", "broodmand#open")
	if _is_er("rana@broodmand"):
		r.zet("rana", "brug/rana_mand", {"plaat": "rana@broodmand"})
		_zet(r, "broodmand", "niets")
static func mand_leeg(r: Regie) -> void: _zet(r, "broodmand", "broodmand#leeg")
static func _is_er(plaat: String) -> bool: return Platen.heeft("dieren", plaat + "/rust/0")

static func zakt(r: Regie) -> void:
	if not r.op_plek(): return
	r.hoor("brug_zakt")
	await r.toon("brug", Platen.punten("brug")["valt"]["zakt"])
	if not r.op_plek(): return
	_zet(r, "brug", "brug#neer")
	_zet(r, "kloof", "")                                       # nu kun je er lopen
	r.wereld.deeltjes().strooi("stof", Vector2(175, 286), 14, 44.0)

static func veert(r: Regie) -> void:
	if not ligt(r) or not r.op_plek(): return
	r.hoor("krak")
	for naam: String in ["veer", "neer", "veer", "neer"]:
		if r.op_plek(): r.wereld.zet_beeld("brug", "brug#" + naam)
		await r.pauze(0.1)

# ------------------------------------------------------------------ de hoopjes

static func hoopje(r: Regie, met_rana := false) -> void:
	var erop := met_rana and _is_er("rana@hoopje")
	if met_rana: r.zet("rana", "brug/rana_hoop", {"plaat": "rana@hoopje", "houding": "trots"} if erop else {})
	_zet(r, "hoopje_0", "niets" if erop else "hoopje_0#0")
	_zet(r, "hoopbord", "hoopbord")

static func bord_bij_het_pad(r: Regie) -> void:
	_letters_weg(r, "hoop")
	_zet(r, "hoopbord", "niets")
	await r.toon("padbord", [{"beeld": "padbord", "ms": 1}, {"hop": 8}, {"geluid": "klop"}])
	_zet(r, "padbord", "padbord")

static func _letters_weg(r: Regie, bord: String) -> void: if is_instance_valid(r._opschriften.get(bord)): (r._opschriften[bord] as Node2D).queue_free()

static func hoopje_loopt_weg(r: Regie) -> void:
	r.hoor("zand_schuift")
	if not r.op_plek(): return
	var rana: Node2D = r.wereld.dier("rana")
	var erop := rana != null and _nu(r, "hoopje_0") == "niets"      # het hoopje zit in haar plaatje
	if erop: r.houding("rana", "schuift")
	else: for i in 4:
		if r.op_plek(): r.wereld.zet_beeld("hoopje_0", "hoopje_0#schud%d" % (i % 2))
		await r.pauze(0.13)
	if not r.op_plek(): return
	var t: Tween = null
	if rana != null and not Hoofd.rust:                        # zij staat erop, en schuift mee
		t = rana.create_tween()
		t.tween_property(rana, "position:x", rana.position.x - 14.0, 0.7).set_trans(Tween.TRANS_SINE)
	if erop: await r.pauze(0.75)
	else: await r.toon("hoopje_0", [{"beeld": "hoopje_0#schud1", "schuif": [-14, 0], "ms": 700}, {"beeld": "hoopje_0#opzij", "schuif": [14, 0], "ms": 1}])
	if t != null: t.kill()
	if is_instance_valid(rana) and r.op_plek(): r.zet("rana", "brug/rana_hoop_opzij", {"plaat": "rana@hoopje", "houding": "trots"} if erop else {})
	if not erop: _zet(r, "hoopje_0", "hoopje_0#opzij")

static func hoopje_leeg(r: Regie) -> void: _zet(r, "hoopje_0", "hoopje_0#opzij")

static func meer_hoopjes(r: Regie) -> void:
	for i: int in [1, 2]:
		r.hoor("zand_schuift")
		for naam: String in ["komt0", "komt1", "schud0", "schud1", "0"]:
			_zet(r, "hoopje_%d" % i, "hoopje_%d#%s" % [i, naam])
			if naam == "komt1" and r.op_plek(): r.wereld.deeltjes().strooi("stof", r.wereld.ding_px("hoopje_%d" % i) + Vector2(0, -10), 5, 9.0)
			await r.pauze(0.14)
		await r.pauze(0.35)

# ------------------------------------------------------------------ de bel

static func wind(r: Regie) -> void:
	r.hoor("wind_berg")
	for keer in 2:
		r.hoor("bel_dof")
		for naam: String in ["links", "0", "rechts", "0"]:
			if r.op_plek(): r.wereld.zet_beeld("verrebel", "verrebel#" + naam)
			await r.pauze(0.15)

static func bel(r: Regie) -> Control: return await Belplaat.open(r)
