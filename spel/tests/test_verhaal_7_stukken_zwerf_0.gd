# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Twee kinderen (zo zijn er drie bestanden, die naast elkaar draaien) die alles door elkaar doen in het nagemaakte hoofdstukje met de spelletjes van verhaal 7 (tests/nep/hoofdstuk33.gd), ook weglopen midden in een spelletje.

func test_door_elkaar() -> void:
	Hoofd.boek = {33: "res://tests/nep/hoofdstuk33.gd"}
	for z in [0, 1]: await _zwerf(33, z)
	Hoofd.boek = {}
