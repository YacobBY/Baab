# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het nagemaakte hoofdstukje met drie plekken (tests/nep): in welke volgorde een kind ook doet wat het doet, het komt aan het eind.

const Nep := preload("res://tests/nep/nepplekken.gd")

func _nep() -> void: Hoofd.boek = {2: "res://tests/nep/hoofdstuk2.gd"}
func _weer_echt() -> void:
	Hoofd.boek = {}
	Nep.ruim_op()

## Wie doet waar Stip naar wijst komt er zonder omweg.
func test_wie_de_hints_volgt() -> void:
	_nep()
	for q: String in ["goed", "stil", "geen"]:
		oor = q
		var stappen := await _volgt_de_hints(2)
		for t: String in ["nabil", "pet", "deur", "ketel", "water", "lucifers", "thee", "klaar"]: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])
	_weer_echt()

func test_veertig_kinderen() -> void:
	_nep()
	var overal := {}
	var weg := 0
	for z in 40:
		await _zwerf(2, z)
		weg += weg_geweest
		for p: String in bezocht: overal[p] = int(overal.get(p, 0)) + int(bezocht[p])
	waar(weg > 40, "ze gingen vaak genoeg midden in het verhaal weg: %d keer" % weg)
	for p: String in ["kade", "nepplein", "nephuis"]: waar(int(overal.get(p, 0)) > 80, "en liepen vaak genoeg heen en weer: %s" % overal)
	waar(volgordes.size() > 10, "de stukken kwamen in heel wat volgordes af: %d" % volgordes.size())      # het zijn er 15 tot 21: op een drukke computer loopt het net iets anders
	print("%d volgordes, %d keer weg en terug, bezoeken: %s" % [volgordes.size(), weg, overal])
	_weer_echt()

## Een kind dat bijna alleen maar zomaar iets doet.
func test_vijf_druktemakers() -> void:
	_nep()
	grillig = 0.95
	for z in 5: await _zwerf(2, 100 + z)
	_weer_echt()
