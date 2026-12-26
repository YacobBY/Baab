# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de werkplaats staat en hangt: naam -> functie(p) die een plaat teruggeeft. Wat er in p mag staat boven elke functie.
const Kamer := preload("kamer.gd")
const Trap := preload("trap.gd")
const Wand := preload("wand.gd")
const Fornuis := preload("fornuis.gd")
const Spullen := preload("spullen.gd")
const Bed := preload("bed.gd")
const Muis := preload("res://plekken/markt/muis.gd")
const Dakspul := preload("res://plekken/dak/spullen.gd")

static func tabel() -> Dictionary:
	return {"trap": Trap.trap, "leuning": Trap.leuning, "wandbord": Wand.bord, "raam": Wand.raam, "wand": Wand.planken,
		"fornuis": Fornuis.fornuis, "fornuisbord": Fornuis.bord, "ketel": Fornuis.ketel, "ezel": Spullen.ezel, "verfkast": Spullen.verfkast,
		"verfpotten": Spullen.verfpotten, "mand": Spullen.mand, "bedstee": Bed.kast, "bedbord": Bed.bord, "bed": Bed.nis, "bedhout": Bed.hout, "beddek": Bed.dek, "bedlamp": Bed.lantaarntje, "bedveer": Bed.veer, "verfpot": Dakspul.verfpot, "moenier": Muis.moenier,
		"niets": func(_p := {}) -> Kamer.Art.Plaat: return Kamer.Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0), "werktafel": Spullen.werktafel, "glans_stof": Kamer.stofjes}
