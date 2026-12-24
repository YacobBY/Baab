# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de werkplaats staat en hangt: naam -> functie(p) die een plaat teruggeeft. Wat er in p mag staat boven elke functie.
const Kamer := preload("kamer.gd")
const Trap := preload("trap.gd")
const Wand := preload("wand.gd")
const Fornuis := preload("fornuis.gd")
const Spullen := preload("spullen.gd")

static func tabel() -> Dictionary:
	return {"trap": Trap.trap, "leuning": Trap.leuning, "wandbord": Wand.bord, "raam": Wand.raam, "wand": Wand.planken,
		"fornuis": Fornuis.fornuis, "fornuisbord": Fornuis.bord, "ketel": Fornuis.ketel, "ezel": Spullen.ezel, "verfkast": Spullen.verfkast,
		"verfpotten": Spullen.verfpotten, "mand": Spullen.mand, "werktafel": Spullen.werktafel, "glans_stof": Kamer.stofjes}
