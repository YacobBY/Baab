# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Plaatsvervanger: onthoudt alleen zolang het spel open is. Later kern/staat.gd.
var plek := ""
var tas: Array[String] = []
var instellingen := {}
func pak(ding: String) -> void: if not ding in tas: tas.append(ding)
func instelling(naam: String, anders: Variant = null) -> Variant: return instellingen.get(naam, anders)
