# SPDX-License-Identifier: GPL-3.0-or-later
class_name Toneelproef
extends Speelproef
## Een proef met de regie op een plek, maar zonder hoofdstukje: de proef roept zelf wat er gebeurt.
##   var r := await _toneel()                 de kade, met een lege regie; in de rust-stand
##   await _kind(r, r.schrijf_bord("naar"))   zou niet kunnen: geef een Callable. Het kind schrijft wat er gevraagd wordt tot die klaar is, en je krijgt wat hij gaf
##   _gezegd                                  alle zinnen en klanken die klonken, in volgorde

var _gezegd: Array[String] = []
var _haast := 0

func _toneel(maat := Vector2i(360, 640), gegevens := {}) -> Regie:
	var h := await hoofd(maat)
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 9
	await r.begin("kade", {"staplek": "speler"}.merged(gegevens, true))
	Staat.gegevens["thuis"] = ["baa", "alif", "noen", "raa"]
	r.paneel.leg()
	_gezegd.clear()
	return r

func _weg() -> void:
	Hoofd.nu.stop_verhaal()
	await beelden(3)
	ruim_op()

## Speelt tot `f` klaar is. `anders` mag per beeld iets anders doen dan netjes schrijven: func(r, vlak) -> bool, waar = het deed iets.
func _kind(r: Regie, f: Callable, anders := Callable()) -> Variant:
	var uit := [null, false]
	var loop := func() -> void:
		uit[0] = await f.call()
		uit[1] = true
	loop.call()
	var vorig := [""]
	var hoor := func() -> void:
		if r._spreekt != "" and r._spreekt != vorig[0]: _gezegd.append(r._spreekt)
		vorig[0] = r._spreekt
	for i in 6000:
		if uit[1]: return uit[0]
		hoor.call()
		if r.vlak != null and is_instance_valid(r.vlak) and not r.vlak.is_queued_for_deletion() and r._wacht["soort"] == "schrijf":
			if not (anders.is_valid() and anders.call(r, r.vlak)): _schrijf(r.vlak)
			hoor.call()                                      # in de rust-stand is een klank soms binnen een beeld voorbij
		await beelden()
	fout("het hangt: %s, %s" % [r.stand(), r.vlak.stand() if r.vlak != null and is_instance_valid(r.vlak) else "geen vlak"])
	return null
