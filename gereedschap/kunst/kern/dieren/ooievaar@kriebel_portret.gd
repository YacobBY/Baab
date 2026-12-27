# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/ooievaar_portret.gd"
## De ooievaar met een kriebel in haar keel: haar kuif staat overeind, en ze kijkt er zielig bij. Verder is het haar gewone portret.
func lijf() -> void:
	if gevoel == "neutraal":
		gevoel = "sip"
		oor = "perk"
	super()
