# SPDX-License-Identifier: GPL-3.0-or-later
class_name Bergtop
extends RefCounted
## Wat er boven op de berg beweegt (docs/VERHAAL-5.md, hoofdstukje 2). Alles wat blijft staan gaat met r.beeld, dus de reis onthoudt het: komt het kind terug, dan staat het weer zo.
## Het luiden zelf (de bel die zwaait, het touw, de duiven, de luikjes die opengaan) staat in kern/regie/luiden.gd; dat leest zijn punten uit berg.json.
##   Bergtop.wakker(r)                 de stad is wakker: er komt witte rook uit de schoorsteen van de bakker, en van alle kanten lopen er mensen heen
##   Bergtop.luidt(r, hoe)             de bel van het luiden hangt er (r.zet_bel(hoe)), en die stille van de plek is weg. In de functie van de plek, zodra het bord gelezen is
##   await Bergtop.hoopje_komt(r)      naast jouw voeten komt er een hoopje omhoog, en er steekt een roze neus uit: de mol, op staplek goudsmid (goudsmid@hoopje, houding neus)
##   await Bergtop.hij_gaat(r)         weg is hij: hij duikt, en zijn hoopje is leeg en heel diep
##   await Bergtop.spoor(r)            het spoor van hoopjes, van het winkeltje aan het water door de hele stad en weer terug, stukje voor stukje

const PLEK := "berg/"
const MOL := "goudsmid@hoopje"
const STUKKEN := 6                     ## in zoveel stukjes komt het spoor
const TEL := 0.42                      ## s per stukje

static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: if r.op_plek(): r.beeld(PLEK + ding, naam, lus)

static func luidt(r: Regie, hoe := {}) -> void:
	if not r.has_method("zet_bel"): return
	for d: String in ["bel", "touw"]: _zet(r, d, "niets")
	r.call("zet_bel", hoe)

static func wakker(r: Regie) -> void:
	_zet(r, "rook", "rook", true)
	_zet(r, "volk", "volk", true)

static func hoopje_komt(r: Regie) -> void:
	r.hoor("zand_schuift")
	for naam: String in ["komt0", "komt1", "schud0", "schud1", "0"]:
		_zet(r, "hoopje", "hoopje#" + naam)
		if naam == "komt1" and r.op_plek(): r.wereld.deeltjes().strooi("stof", r.wereld.ding_px("hoopje") + Vector2(0, -12), 6, 12.0)
		await r.pauze(0.16)

	if not Platen.heeft("dieren", MOL + "/rust/0"): return
	r.zet("goudsmid", PLEK + "goudsmid", {"plaat": MOL, "houding": "neus"})
	_zet(r, "hoopje", "niets")                                 # het hoopje zit in zijn plaatje

static func hij_gaat(r: Regie) -> void:
	r.hoor("zand_schuift")
	if r.op_plek() and r.wereld.dier("goudsmid") != null:
		r.houding("goudsmid", "duikt")
		await r.pauze(0.5)
		r.weg("goudsmid")
	_zet(r, "hoopje", "hoopje#gat")

static func spoor(r: Regie) -> void:
	_zet(r, "volk", "niets")                                   # iedereen is binnen, met zijn brood: nu zie je de straten
	for i in STUKKEN:
		if not r.op_plek(): return
		r.hoor("plop", -8.0)
		_zet(r, "spoor", "spoor#%d" % i)
		await r.pauze(TEL)
