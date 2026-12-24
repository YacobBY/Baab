# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Praten en roepen in een hoofdstukje waar het kind zelf rondloopt (roepboek.gd): in welke volgorde het ook doet wat het doet, en waar het ook middenuit wegloopt.
## Andere kinderen: ZAAD=1000 gereedschap/spel/test.sh samen_roepen

var _na := {}                          ## hoe het bewaard is als het hoofdstukje uit is ...
var _klaar: Array = []                 ## ... en welke stukken er af zijn

func _met(f: Callable) -> void:
	Hoofd.boek = {2: "res://tests/roepboek.gd"}
	await f.call()
	Hoofd.boek = {}

func _kijk_na(r: Regie) -> void:
	super(r)
	_na = Staat.gegevens.get("wakker", {}).duplicate(true)
	_klaar = r.reis.klaar.duplicate()
	if r.wachten.wacht_nu and r.wachten._los == null:       # het kind mag gaan waar het wil: dan is er van een roepmoment niets meer over
		if r.roep.keus.size() > 0 or r.roep.in_de_lucht() or r.roep._groot != "": fout("er staat nog een roepmoment open bij %s: %s" % [r._stap, r.roep.keus])
		for b: Bootje in r.bootjes: if is_instance_valid(b) and (b.groot > 0.0 or b.self_modulate != Color.WHITE): fout("bootje %s is nog groot of gedempt" % b.letter)
	for d: String in r.wereld.dieren(): if r._spreekt == "" and r.wereld.dier(d).houding == "praat": fout("%s praat nog, en er klinkt niets" % d)

## Wat het kind wekte is wakker. Wat een losse taak was mocht het laten liggen; Noen schreef het zelf, en die hoort erbij.
func _wakker(wat: String, gespeeld: Array) -> void:
	for q: Array in [["wekken", "plein", ["baa", "alif"]], ["noen", "plein", ["noen"]], ["wand", "werkplaats", ["baa", "alif", "noen"]], ["fornuis", "werkplaats", ["raa"]], ["roepbord", "dak", ["baa", "alif"]]]:
		if q[0] in gespeeld: waar(q[2].all(func(l: String) -> bool: return _na.get(q[1], {}).has(l)), "%s: na '%s' zijn %s wakker: %s" % [wat, q[0], q[2], _na])

func test_wie_de_hints_volgt() -> void:
	await _met(func() -> void:
		for q: String in ["goed", "stem", "stil", "geen"]:
			oor = q
			var stappen := await _volgt_de_hints(2)
			for t: String in ["roep", "nabil", "wekken", "noen", "wand", "fornuis", "rana", "roepbord", "ver", "klaar"]: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen]))

func test_twaalf_kinderen() -> void:
	await _met(func() -> void:
		for z in 12:
			await _zwerf(2, z + int(OS.get_environment("ZAAD")))
			_wakker("kind %d" % z, _klaar))

func test_stille_druktemakers() -> void:
	await _met(func() -> void:
		grillig = 0.95
		for z in 4:
			oor = ["stil", "geen"][z % 2]
			await _zwerf(2, 200 + z + int(OS.get_environment("ZAAD"))))
