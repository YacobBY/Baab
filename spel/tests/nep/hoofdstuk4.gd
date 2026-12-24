# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje waar van alles niet aan klopt. Voor de proeven: elk van deze fouten wordt gemeld, en toch komt een kind aan het eind.

const Nep := preload("nepplekken.gd")

func speel(r: Regie) -> void:
	Nep.zet_klaar()
	r.plekken = {"kade": func() -> void: pass, "nepplein": func() -> void: pass, "nephuis": func() -> void: pass}
	r.sluit("nephuis")
	r.zet("nabil", "kade/op_de_maan", {"plaat": "olifant"})                                        # 1. die staplek is er niet
	await r.begin("kade")
	await r.taken([
		r.taak("een", "kade", "tik:paal", func() -> void: pass).na("nooit"),                        # 2. daar wacht hij op, en dat komt niet
		r.taak("twee", "kade", "geef:pet>nabil", func() -> void: await r.geef("pet", "nabil")),     #    (die pet heeft het kind niet: dan toch)
		r.taak("drie", "kade", "tik:paal", func() -> void: r.toon_bord("baab", ["dof", "dof", "dof"])).na("vier"),      # 3. en 4. die twee wachten op elkaar; en het bord blijft hangen
		r.taak("vier", "nepplein", "tik:fontein", func() -> void: pass).na("drie"),
		r.taak("vijf", "nephuis", "tik:fornuis", func() -> void: pass).na(["een", "twee", "drie", "vier"]),      # 5. en daar kan het kind niet komen
		r.taak("zes", "nephuis", "dier:niemand", func() -> void: pass).na("vijf"),                  # 6. die is er niet
		r.taak("zeven", "nephuis", "vanzelf", _steekt).na("zes"),                                   # 7. dit houdt nooit op
		r.taak("acht", "nephuis", "tik:fornuis", func() -> void: pass).na("zeven")])
	await r.slot()

signal nooit()
func _steekt() -> void: await nooit
