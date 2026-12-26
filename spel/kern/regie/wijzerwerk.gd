# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/regie/tuin_gat.gd"
## Een gat dat de rest meebrengt: de wijzer in de nacht van verhaal 3 (docs/VERHAAL-3.md, hoofdstukje 5). Er staat alleen een Jaa, en dan een gat. Schrijft het kind Miem, dan springen Jaa en Noen
## er in dezelfde tel achter (jamien); schrijft het Sien, dan Alif en Raa (jasaar). Er staat dus nooit even een half woord: Jaa met alleen Sien erachter is het begin van een heilige tekst.
##   var wie := await r.kies_letter("jamien", 1, {"ook": {"sien": "jasaar"}, "zinnen": ["kies_een_trap"], "anders": "bord_wacht_op_miem_of_sien", "denkt": _pijl_wijst})
## `woord` = een van de woorden, `i` = de plek van het gat. `hoe`:
##   ook      {"sien": "jasaar"}: wie er nog meer in past, en welk woord het dan is      zinnen   wat Stip zegt terwijl het kind al mag beginnen
##   hulp     "pijlen": een pijltje waar het gat begint, want daar beginnen ze allebei      anders   wat Stip zegt als er een heel andere letter kwam kijken
##   denkt    f(letter): denkt het kind nog na, dan komt dit om de beurt voor elke letter die past (de pijl wijst naar die trap), fluistert het bord wat er dan komt te staan, en doet het
##            vuurvliegje die letter voor
## Geeft wie het werd, en het bord hangt er groot: klaar voor r.lees(r.bord.woord). "" = gestopt.

func kies_letter(woord: String, i: int, hoe := {}) -> String:
	if r.gestopt: return ""
	var w := Woorden.woord(woord)
	var b: Bordwerk = r.bordwerk()
	var vraag := str(w["letters"][i]["wie"])
	var woorden: Dictionary = {vraag: woord}.merged(hoe.get("ook", {}))      # letter -> het woord dat er dan staat
	r.sluit_bord()
	r.toon_bord(woord, Keuzevlak.tot_het_gat(w, i))
	await r.pauze(0.35)
	if r.gestopt: return ""
	b._woord = w
	await r.bord_klein(true)
	if r.gestopt: return ""
	var v := Keuzevlak.new()
	v.stijl = "hout"
	_hang(v)
	b._luister_naar(v)
	v.woorden = woorden
	v.leg_gat(w, i)
	v.vraag_letter(i, str(hoe.get("hulp", "pijlen")))
	r._kom_op(v)
	v.ook = _vormen(woorden.keys(), str(w["letters"][i]["vorm"])).filter(func(t: String) -> bool: return t != v.teken)
	r.bord.licht_vak(i)
	if v.andere.is_connected(b._andere): v.andere.disconnect(b._andere)
	v.andere.connect(_komt_kijken_bij_het_gat.bind(str(hoe.get("anders", ""))))
	r.zeg(hoe.get("zinnen", []))
	_denkt_nog_na(v, woorden, hoe.get("denkt", Callable()))
	var u: Dictionary = await b._tot_klaar(v, vraag, r.herhaal)
	if u.is_empty() or r.gestopt or not is_instance_valid(v): return ""
	var wie := str(u["letter"])
	var werd := Woorden.woord(str(woorden[wie]))
	Staat.schreef(wie, str(u["hulp"]))
	_zet_bord(werd, Schrift.woord(str(werd["latijn"])), _allemaal("goud", werd))      # ook op het grote bord staat meteen het hele woord
	r.bord.zet_letter(i, "weg", true)
	await b._landt(v, i, "goud")
	r.hoor("letter_" + wie)
	for k in werd["letters"].size(): if Schrift.klinker(werd, k) != "" and is_instance_valid(v) and v.bord.letter_stand(k) == "kaal": v.bord.zet_letter(k, "goud")
	r._deed[str(werd["latijn"])] = true                      # het schreef er net zelf een letter op
	await r.pauze(0.3)
	if r.gestopt: return ""
	r.sluit_vlak()
	await r.bord_klein(false)
	return wie if not r.gestopt else ""

func _denkt_nog_na(v: TekenVlak, woorden: Dictionary, denkt: Callable) -> void:
	var stil := 0.0
	var nr := 0
	var hij := [v]
	while not r.gestopt and is_instance_valid(hij[0]) and r.vlak == hij[0] and hij[0]._fase in ["schuift", "schrijft"]:
		await r.get_tree().process_frame
		if not is_instance_valid(hij[0]): return
		var rust: bool = hij[0]._lijnen.is_empty() and not hij[0]._pen and r._spreekt == "" and Hoofd.nu.blad() == null
		stil = stil + minf(r.get_process_delta_time(), 0.1) if rust else 0.0
		if stil < LETTERS_NA: continue
		stil = 0.0
		var wie := str(woorden.keys()[nr % woorden.size()])
		nr += 1
		if denkt.is_valid(): denkt.call(wie)
		hij[0].wijst(wie)
		_fluister_woord(str(woorden[wie]))

## Een tekenvlak waar alleen staat wat er voor het gat komt. Is de letter er, dan staat de rest van zijn woord er ook, in hetzelfde beeld.
class Keuzevlak extends "res://kern/regie/tuin_gat.gd".Gatvlak:
	static func tot_het_gat(w: Dictionary, i: int) -> Array: return range(w["letters"].size()).map(func(k: int) -> String: return "goud" if k < i else "weg")

	func leg_gat(w: Dictionary, i: int) -> void:
		leg_bord(w, tot_het_gat(w, i), {"schrijft": [i], "letters": _ruim_genoeg(w, i, woorden)})

	func _word(teken_: String) -> void:
		super(teken_)
		if woorden.has(Schrijver.letter(teken_)): _en_de_rest()

	## Denkt het kind nog na, dan doet het vuurvliegje om de beurt de letter van de trap voor waar de pijl heen wijst. Op het bord onder de hand ligt dan zijn woord, met alleen wat er voor het
	## gat staat: schrijft het kind hem, of toch de ander, dan komt altijd de rest erbij die daar hoort.
	func wijst(letter: String) -> void:
		var t := "%s_%s" % [letter, Schrijver.vorm(teken)]
		if t == teken or _fase != "schrijft" or _pen or not _lijnen.is_empty() or bord == null: return
		ook = ook.filter(func(q: String) -> bool: return q != t) + [teken]
		var w := Woorden.woord(str(woorden[letter]))
		bord.zet_los(w, _ruim_genoeg(w, _i, woorden), tot_het_gat(w, _i))
		bord.kijk_naar(_i, false, true)
		teken = t
		_leg_letter()
		_stil = GIDS_NA[hulp] - 0.3

	## Schreef het kind de letter die gevraagd was, dan wordt hij geen ander, en komt de rest nu pas: in hetzelfde beeld als hij zelf.
	func _in_het_bord() -> void:
		_en_de_rest()
		super()

	func _en_de_rest() -> void: if bord != null: for k in range(_i + 1, bord.aantal()): if bord.letter_stand(k) == "weg": bord.zet_letter(k, "goud", true)
