# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Is er in hoofdstukje 3 iets gehaald, of mist er iets, dan zegt Stip meteen waar het kind nu heen kan: alleen op welke plek, en niet wat daar is. Dat klopt in elke volgorde waarin het haalt.

const VOOR := ["binnen", "wand", "eerst_thee", "rana", "leuning", "raa", "ding", "fluistert", "fornuis"]
const PLEK := {"ketel": "werkplaats", "water": "plein", "lucifers": "kade"}
const TIK := {"ketel": "ketel", "water": "fontein"}
const PLEKKEN := ["hint_bij_het_fornuis", "hint_op_het_plein", "hint_op_de_kade", "hint_in_de_werkplaats"]
var _h: Hoofd
var zei: Array[String] = []

func _hoor(id: String) -> void: zei.append(id.trim_prefix("nl/").get_slice("-", 0))
func _plekken() -> Array: return zei.filter(func(z: String) -> bool: return z in PLEKKEN)

## Loopt erheen en doet het. Geeft welke plekken Stip daarna noemt; op de kade gaat het vanzelf, zodra het kind er is.
func _haal(wat: String) -> Array:
	var r: Regie = _h.regie
	for i in 3: if r.reis.plek != PLEK[wat]:
		zei.clear()
		_tik_op_knop(r, "uitgang:" + r.reis.weg_naar(PLEK[wat]))
		await beelden(4)
		await _tot_rust(_h)
	if TIK.has(wat):
		zei.clear()
		_tik_op_knop(r, TIK[wat])
		await beelden(4)
		await _tot_rust(_h)
	waar(r.is_af(wat), "%s is af" % wat)
	return _plekken()

func test_in_elke_volgorde() -> void:
	oor = "goed"
	_h = await _begin(1)
	Oor.set_script(load("res://tests/kind_oor.gd"))           # dit oor kan ook het andere bootje horen
	Geluid.stem_klaar.connect(_hoor)
	for eerst: String in ["noen", "raa"]: for q: Array in [
			[["ketel", "hint_op_het_plein"], ["water", "hint_op_de_kade"], ["lucifers", "hint_in_de_werkplaats"]],
			[["ketel", "hint_op_het_plein"], ["lucifers", "hint_op_het_plein"], ["water", "hint_in_de_werkplaats"]],
			[["lucifers", "hint_in_de_werkplaats"], ["ketel", "hint_op_het_plein"], ["water", "hint_in_de_werkplaats"]]]:
		Oor.antwoorden = ["goed:naam_" + eerst]
		Staat.gegevens["gebleven"] = {"hoofdstuk": 3, "tot": "fornuis", "af": VOOR, "plek": "werkplaats", "tas": ["thee", "kwast"], "thuis": ["baa", "alif", "noen", "raa"],
			"dieren": {"baba": {"plek": "werkplaats", "staplek": "baba_fornuis"}, "nabil": {"plek": "kade", "staplek": "nabil_kruk", "plaat": "nabil@kruk"}}, "beelden": {}, "dicht": {"dak": ["baba_eerst_thee"]}}
		zei.clear()
		_h.speel(3)
		await _tot_rust(_h)
		waar(zei.find("baba_je_hebt_al_thee") >= 0, "Baba zegt wat hij nodig heeft")
		gelijk([zei.back(), _plekken()], ["hint_bij_het_fornuis", ["hint_bij_het_fornuis"]], "na het lijstje van Baba")
		for w: Array in q:
			gelijk(await _haal(w[0]), [w[1]], "%s eerst, in de volgorde %s: na %s" % [eerst, q.map(func(x: Array) -> String: return x[0]), w[0]])
			gelijk(zei.back(), w[1], "en dat is het laatste wat er klinkt")
			var r: Regie = _h.regie
			waar(r._hints.size() < 2 or r._hint_nr == 1, "blijft het kind dan stil, dan zegt Stip de volgende trede: %d van %s" % [r._hint_nr, r._hints])
			if w[0] == "lucifers": waar("daar_wacht_er_nog_een" in zei, "bij het tweede bootje vraagt Stip het ook")
		waar(_h.regie.reis.haven.binnen.has("kade/noen") and _h.regie.reis.haven.binnen.has("kade/raa"), "allebei de bootjes zijn binnen")
	Geluid.stem_klaar.disconnect(_hoor)
	await _eind(_h)
