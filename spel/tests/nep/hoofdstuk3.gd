# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Bijna het kleinste hoofdstukje dat kan: een tik op de kade, en dan brengt het verhaal het kind zelf naar een plek waar het niet heen kan lopen. Daar is het nacht, en
## komt het slot. Voor de proeven van het ene hoofdstukje naar het volgende.

const Nep := preload("nepplekken.gd")

func speel(r: Regie) -> void:
	Nep.zet_klaar()
	r.plekken = {"kade": func() -> void: pass, "nephuis": func() -> void: pass}
	await r.begin("kade")
	await r.taken([
		r.taak("paal", "kade", "tik:paal", func() -> void: await r.zeg("stip"), ["hint_midden_kade", "hint_meeuw"]).gloeit(),
		r.taak("nacht", "nephuis", "vanzelf", func() -> void: await r.zeg("de_lamp_is_uit")).na("paal").brengt()])
	await r.slot("klein_is_niet_niks")

static func vooruit() -> Array[Callable]:
	return [func(bij: Control) -> void:
		var w := Hoofd._maak("wereld")
		w.size = bij.size
		bij.add_child(w)
		w.begin({"plek": "kade", "speler": "konijn", "maatje": Stipje.PLAAT})]
