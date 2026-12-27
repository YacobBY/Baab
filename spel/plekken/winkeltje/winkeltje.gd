# SPDX-License-Identifier: GPL-3.0-or-later
class_name Winkeltje
extends RefCounted
## Wat er in het winkeltje beweegt (docs/VERHAAL-4.md, hoofdstukje 3). Alles wat blijft staan gaat met r.beeld, dus de reis onthoudt het: komt het kind terug, dan staat het weer zo.
##   await Winkeltje.rolt_eraf(r)         de knikker rolt door de goot van Raa, en van de plank, in de pan: tok
##   Winkeltje.gaatje(r)                  er zit een gaatje boven de goot: nu is hij Zaaj
##   await Winkeltje.rolt_erin(r)         de knikker rolt, wipt omhoog, en blijft in het gaatje liggen: ting. Zo vaak als het kind wil
##   Winkeltje.knikker_terug(r)           hij ligt weer bovenaan
##   var bij := Winkeltje.zayn(r)         Zayn hangt boven de goot, waar het lichtje van Zaaj komt. Winkeltje.zayn(r, true): hij zit erop (ui/zayn.gd)
##   await Winkeltje.twintig(r)           twintig kleine ijsjes, overal, en het laatste op jouw hoofd. Nog een keer, en er staan er twee op elkaar
##   Winkeltje.ruim_ijsjes_op(r)
##   await Winkeltje.groot_ijs(r)         het deksel gaat open, het grootste ijsje van de stad komt omhoog, en dan staat het voor de toonbank
##   Winkeltje.lik(r)                     Stip heeft eraan gelikt; nog een keer, en er is meer weg
##   await Winkeltje.tweede_kruk(r)       er schuift een tweede kruk naast de eerste
##   await Winkeltje.potten_naar_voren(r) de banaan en de amandel komen voor op de toonbank. Alleen bananen? Haal "amandel" uit SMAKEN
##   Winkeltje.potten_terug(r)
##   await Winkeltje.vrucht(r, "kers")    er rolt een kers (of "olijf") uit zijn pot over de toonbank, tot voor de wasbeer; en dan blinkt hij
##   await Winkeltje.zeepbel(r)           er stijgt een zeepbel op uit de emmer. Plop

const SMAKEN: Array[String] = ["banaan", "amandel"]      ## waar het kind uit kiest in stap 6 (een keuze van de eigenaar)
const PLEK := "winkeltje/"
const TEL := 0.09                      ## s tussen twee kleine ijsjes

static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get(PLEK + ding, [""])[0])
static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: if r.op_plek(): r.beeld(PLEK + ding, naam, lus)
static func _valt(r: Regie, naam: String) -> Array: return Platen.punten("winkeltje")["valt"][naam]
## De letters op een bord liggen boven alles. Komt er iets groots voor te staan, dan zijn ze zolang weg.
static func _letters(r: Regie, borden: Array, te_zien: bool) -> void:
	for b: String in borden: if is_instance_valid(r._opschriften.get(b)): (r._opschriften[b] as Node2D).visible = te_zien

# ------------------------------------------------------------------ de knikkerbaan

static func rolt_eraf(r: Regie) -> void:
	if not r.op_plek(): return
	knikker_terug(r)
	r.hoor("knikker_rolt")
	await r.toon("knikker", _valt(r, "eraf"))
	r.hoor("knikker_tok")
	_zet(r, "knikker", "niets")
	_zet(r, "knikkerpan", "knikkerpan#in")

static func gaatje(r: Regie) -> void: _zet(r, "knikkerbaan", "knikkerbaan#gat")

static func rolt_erin(r: Regie) -> void:
	if not r.op_plek(): return
	knikker_terug(r)
	r.hoor("knikker_rolt")
	await r.toon("knikker", _valt(r, "erin"))
	r.hoor("knikker_ting")
	_zet(r, "knikker", "knikker#erin")

static func knikker_terug(r: Regie) -> void:
	_zet(r, "knikkerpan", "knikkerpan")
	_zet(r, "knikker", "knikker")

## Hij zit of hangt voor de plank langs: die staat vooraan op de toonbank.
static func zayn(r: Regie, zit := false) -> Sprite2D:
	var hier: Array = r.wereld.plek["staan"]["zayn_zit" if zit else "zayn"]
	var punt := Platen.op_plek(r.wereld.plek, hier[0], hier[1])
	var bij: Sprite2D = load("res://ui/zayn.gd").maak(r.wereld, punt, punt.y + hier[4] + 1.0)
	if zit: bij.zit()
	return bij

# ------------------------------------------------------------------ ijs

static func _ijsje(r: Regie, i: int, dubbel := false) -> void: _zet(r, "ijsje_%d" % i, "ijsje#%d%s" % [(i * 3 + i / 4) % 4, "_dubbel" if dubbel else ""])

static func twintig(r: Regie) -> void:
	var dubbel := _nu(r, "ijsje_0").begins_with("ijsje#")
	_zet(r, "ijskar", "ijskar#open", true)
	r.hoor("deksel_op")
	for i in 20:
		_ijsje(r, i, dubbel)
		if i % 2 == 0: r.hoor("plop")
		await r.pauze(TEL)
	_zet(r, "ijskar", "ijskar#dicht")
	r.hoor("deksel_dicht")

static func ruim_ijsjes_op(r: Regie) -> void: for i in 20: _zet(r, "ijsje_%d" % i, "niets")

static func groot_ijs(r: Regie) -> void:
	r.hoor("deksel_op")
	_zet(r, "ijskar", "ijskar#open", true)
	_letters(r, ["suiker", "winkel"], false)
	for i in 3:
		await r.pauze(0.22)
		if r.op_plek(): r.wereld.zet_beeld("grootijs", "grootijs#komt%d" % i)
	r.hoor("vondst")
	await r.pauze(0.9)
	_zet(r, "grootijs", "grootijs#staat")
	_letters(r, ["suiker", "winkel"], true)
	r.hoor("plof")
	_zet(r, "ijskar", "ijskar#dicht")

static func lik(r: Regie) -> void:
	r.hoor("slok")
	_zet(r, "grootijs", "grootijs#gelikt2" if _nu(r, "grootijs") == "grootijs#gelikt" else "grootijs#gelikt")

# ------------------------------------------------------------------ de krukken en de potten

static func tweede_kruk(r: Regie) -> void:
	_zet(r, "krukken", "krukken#een")
	r.hoor("krak")
	await r.toon("kruk2", _valt(r, "kruk2"))
	_zet(r, "kruk2", "kruk2")

static func potten_naar_voren(r: Regie) -> void:
	_letters(r, ["ijskar"], false)
	for wat in SMAKEN:
		_zet(r, "pot_" + wat, "niets")
		await r.toon("voor_" + wat, [{"beeld": "voor_" + wat, "ms": 1}, {"geluid": "klop"}, {"hop": 7}])
		_zet(r, "voor_" + wat, "voor_" + wat)
		await r.pauze(0.15)

static func potten_terug(r: Regie) -> void:
	for wat in SMAKEN:
		_zet(r, "voor_" + wat, "niets")
		_zet(r, "pot_" + wat, "pot_" + wat)
	_letters(r, ["ijskar"], true)

static func vrucht(r: Regie, wat: String) -> void:
	if not r.op_plek(): return
	r.hoor("pit_rolt")
	await r.toon("rolt", _valt(r, wat))

static func zeepbel(r: Regie) -> void:
	if not r.op_plek(): return
	r.hoor("blub")
	await r.toon("zeepbel", _valt(r, "zeepbel"))
