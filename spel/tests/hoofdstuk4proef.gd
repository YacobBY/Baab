# SPDX-License-Identifier: GPL-3.0-or-later
class_name Hoofdstuk4Proef
extends Zwerfproef
## Hoofdstukje 4 van begin tot eind, zonder wachten: het kind tikt waar het verhaal om vraagt en schrijft wat er moet staan.
##   var u := await _speelt("goed")                  wat het oor steeds hoort: goed stem stil geen. Nog een lijst erachter: eerst dat, na elkaar
## Geeft wat er gebeurde: {stappen, gevraagd (waar het oor op wachtte), geteld, geschreven, klaar, beelden, dieren, avond}.
const STUKKEN := ["hallo", "bootje", "nog_een_bootje", "van_wie", "toeter", "toeter_lang", "hutbord", "geheim", "wekken", "roepbord", "baba", "thee", "donker"]

var slaap := 1000                      ## us per beeld: zonder scherm slaapt de motor er anders 6900. Het tekenvlak rekent in tellen en deze proeven in beelden, dus veel korter kan niet

func _begin(zaad: int) -> Hoofd:
	OS.low_processor_usage_mode_sleep_usec = slaap
	return await super(zaad)

func _eind(h: Hoofd) -> void:
	await super(h)
	OS.low_processor_usage_mode_sleep_usec = 6900

func _speelt(oor_: String, eerst: Array = [], maat := 1) -> Dictionary:
	oor = oor_
	grillig = 0.0
	var h := await _begin(maat)
	if oor != "geen":
		Oor.antwoorden = eerst.duplicate()
		Oor.daarna = oor
	h.speel(4)
	for i in 6000:
		await beelden()
		var r: Regie = h.regie
		if r.paneel == null or h._wisselt: continue
		if r._stap == "klaar": break
		_kijk_na(r)
		_doe_iets(h, r, 0.0)
	var r: Regie = h.regie
	if r._stap != "klaar": fout("het kind komt er niet uit: %s" % [r.stand()])
	var uit := {"stappen": r.stappen.duplicate(), "gevraagd": Oor.gevraagd.duplicate() if oor != "geen" else [], "geteld": Staat.gegevens["geteld"].duplicate(), "geschreven": Staat.gegevens["geschreven"].duplicate(true),
		"klaar": Staat.gegevens["klaar"].duplicate(), "beelden": r.reis.beelden.duplicate(true), "dieren": r.reis.dieren.duplicate(true), "avond": r.avond}
	await _eind(h)
	return uit
