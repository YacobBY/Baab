# SPDX-License-Identifier: GPL-3.0-or-later
class_name Marktdag
extends RefCounted
## De markt gaat open en weer dicht: luiken, zonneschermen, slingers en het geroezemoes. Alles gaat met r.beeld, dus de reis onthoudt het: komt het kind terug, dan staat het weer zo.
##   Marktdag.geluid(r)               in de functie van de plek: klinkt het hier dicht of open? Hij kijkt zelf hoe het erbij staat
##   await Marktdag.open(r)           klap! Het luik van de viskraam, en dan de andere, een voor een: zonneschermen, het roze huis, de slingers. (Tikte het kind het luik zelf open,
##                                    dan is dat het eerste.) De dadelkraam blijft onder zijn doek
##   await Marktdag.dicht(r)          klap, klap: alle luiken vlug weer dicht. De zonneschermen en de slingers blijven hangen
##   await Marktdag.doek_eraf(r)      het doek glijdt van de dadelkraam, en zijn luik gaat open. `f` als laatste woord: dat gebeurt op het moment dat je erin kijkt (Rana zit er)
##   Marktdag.is_open(r) -> bool

const TEL := 0.19                      ## s tussen twee luiken

static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get("markt/" + ding, [""])[0])
static func is_open(r: Regie) -> bool: return _nu(r, "luik") == "luik#open"
static func _doek_ligt(r: Regie) -> bool: return not _nu(r, "doek") in ["niets"]

static func geluid(r: Regie) -> void: if r.op_plek(): Geluid.sfeer("markt_open" if is_open(r) else "markt")

static func open(r: Regie) -> void:
	if _nu(r, "luik") != "luik#open": r.hoor("marktluik_open")
	_zet(r, "luik", "luik#open")
	await r.pauze(TEL)
	r.hoor("luiken_open")
	if not _doek_ligt(r): _zet(r, "luik_dadel", "luik_dadel#open")
	for q: Array in [["huisluiken", "huisluiken#een"], ["huisluiken", "huisluiken#open"]]:
		_zet(r, q[0], q[1])
		await r.pauze(TEL)
	if _nu(r, "scherm_vis") != "scherm_vis#uit":
		for kraam: String in ["scherm_vis", "scherm_dadel"]:
			r.hoor("zonnescherm")
			_zet(r, kraam, kraam + "#half")
			await r.pauze(TEL)
			_zet(r, kraam, kraam + "#uit")
			await r.pauze(TEL)
		_zet(r, "slingers", "slingers#waai", true)
	geluid(r)

static func dicht(r: Regie) -> void:
	r.hoor("luiken_dicht")
	_zet(r, "luik", "luik#dicht")
	await r.pauze(TEL * 0.8)
	_zet(r, "huisluiken", "huisluiken#een")
	if not _doek_ligt(r): _zet(r, "luik_dadel", "luik_dadel#dicht")
	await r.pauze(TEL * 0.8)
	_zet(r, "huisluiken", "huisluiken#dicht")
	geluid(r)

static func doek_eraf(r: Regie, f := Callable()) -> void:
	r.hoor("doek")
	for i in 3:
		if r.op_plek(): r.wereld.zet_beeld("doek", "doek#glijdt%d" % i)
		if i == 1:
			_zet(r, "luik_dadel", "luik_dadel#open")
			if f.is_valid(): f.call()
		await r.pauze(0.13)
	_zet(r, "doek", "niets")

static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: if r.op_plek(): r.beeld("markt/" + ding, naam, lus)
