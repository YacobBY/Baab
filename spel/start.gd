# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Het eerste wat er loopt. In de browser haalt het de scripts en het beeld van het begin in stukken binnen, met steeds een beeld ertussen, en zet dan hoofd.tscn neer.
## In een keer kan de pagina op een trage telefoon vijf tellen lang niets, en juist dan speelt een kind op het wachtvel (web/wachtspel.js). Samen duurt het even lang.

## Van klein naar groot: wat een stuk zelf nodig heeft staat ervoor, want anders komt dat in een keer mee. Een nieuw script hoeft hier niet bij: dan is het stuk
## dat erom vraagt alleen wat groter. Wat hoofdstukje 1 niet nodig heeft hoort hier niet: dat laadt Hoofd.laad_vooruit (DAARNA).
const STUKKEN: Array[String] = [
	"res://ui/stijl.gd", "res://kern/scherm.gd", "res://hoofd.gd", "res://kern/schrijver.gd", "res://kern/schrift.gd", "res://ui/tekenlicht.gd", "res://ui/tekenvlak.gd",
	"res://ui/bord.gd", "res://ui/letterfiguur.gd", "res://ui/bootje.gd", "res://ui/opschrift.gd", "res://ui/paneel.gd", "res://kern/regie/haven.gd", "res://kern/regie/reis.gd", "res://kern/regie/wachten.gd", "res://kern/regie/slot.gd", "res://kern/regie/praten.gd", "res://kern/regie/roepen.gd", "res://kern/regie.gd",
	"res://beeld/titel.png", "res://beeld/dieren/konijn.png", "res://beeld/dieren/muis.png", "res://schermen/titel/titel.tscn",
	"res://plekken/kade/dingen.png", "res://schermen/wereld/deeltjes.gd", "res://schermen/wereld/dier.gd", "res://schermen/wereld/wereld.tscn", "res://verhaal/hoofdstuk1.gd"]
const EVEN_MS := 30                    ## zo lang mag een stuk duren voor er weer een beeld tussen komt

var _vast: Array = []                  ## houdt alles vast: anders gaat het weer weg voor het nodig is

func _ready() -> void:
	if OS.has_feature("web"):
		var sinds := Time.get_ticks_msec()
		for pad in STUKKEN:
			_vast.append(load(pad))
			if Time.get_ticks_msec() - sinds < EVEN_MS: continue
			await get_tree().process_frame
			sinds = Time.get_ticks_msec()
	var h: Node = load("res://hoofd.tscn").instantiate()
	get_tree().root.add_child.call_deferred(h)
	get_tree().set_deferred("current_scene", h)
