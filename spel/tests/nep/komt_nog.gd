# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De plaatjes van licht die nog getekend worden, en bij welk hoofdstukje ze horen. Zolang dat er niet is mag het plaatje missen; staat het script er, dan niet meer. Is een plaatje er, haal het hier dan weg.
##   KomtNog.mag_missen("kater")

const LICHT := {}      # alle plaatjes van licht zijn er

static func mag_missen(plaatje: String) -> bool:
	for nr: int in LICHT: if plaatje in LICHT[nr].split(" "): return not ResourceLoader.exists("res://verhaal/hoofdstuk%d.gd" % nr)
	return false
