# SPDX-License-Identifier: GPL-3.0-or-later
class_name Letterproef
extends Hoofdstuk4Echt
## Voor de proeven test_roepen_letter_*. De letter van je tas komt groot in beeld, en het kind roept hem. Daar staat niemand half achter: jij en Stip niet, op geen enkel scherm, ook niet als hij stuitert, en ook niet als het kind
## intussen rondtikt en jullie ergens anders gaan staan. Schuift het toneel er op een tablet voor omhoog, dan blijft elk bord in beeld, en staat het daarna weer gewoon.

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(540, 720), Vector2i(480, 768), Vector2i(600, 800)]
const TIKT_OP: Array[Vector2i] = [Vector2i(360, 640), Vector2i(480, 640), Vector2i(600, 800)]      ## hier tikt het kind ook nog rond
const VIER := ["baa", "alif", "noen", "raa"]
const MAG := 0.17                      ## zoveel van een dier mag er hoogstens achter zitten: een oor, of het puntje van een staart

## Zoveel van dit dier (0 tot 1) zit nu achter de letter: zijn streek, zijn ogen en zijn lichtje, zo hoog als hij op dit moment stuitert.
func _achter_de_letter(r: Regie, id: String) -> float:
	var f := r.figuur
	var w: Scherm = r.wereld
	var n: Node2D = w.dier(id)
	if n == null or not n.visible: return 0.0
	var m: float = f.get_global_transform().get_scale().x * PixelVak.PX
	var midden: Vector2 = w.get_global_transform().affine_inverse() * f.global_position + Vector2(0.0, f._houding()[0]) * m
	var rondjes: Array = [f._kop - Vector2(f._dik, 0.0), f._kop + Vector2(f._dik, 0.0)] + Array(f._punten)
	for lijn in Schrijver.romp(f.letter + "_los"): for p in Schrijver.verdeel(lijn, 24): rondjes.append(p * f.hoog / 102.0 / PixelVak.PX)
	var alle := 0
	var weg := 0
	var v: Rect2 = n.vlak()
	for y in range(int(v.position.y), int(v.end.y), 5):
		for x in range(int(v.position.x), int(v.end.x), 5):
			if not w._raakt_plaat(n.lijf(), Vector2(x, y) - n.voet()): continue
			alle += 1
			var hier: Vector2 = w.op_scherm(Vector2(x, y))
			if rondjes.any(func(q: Vector2) -> bool: return hier.distance_to(midden + (q - f._midden()) * m) < (f._dik + 1.0) * m): weg += 1
	return float(weg) / maxf(1.0, alle)

## Tot ze stilstaan, en de wereld ook gekeken heeft of ze goed staan.
func _staan(r: Regie) -> void:
	for s: float in [0.4, 0.9]:
		await _s(s)
		await _wacht(_staat_stil.bind(r), "ze staan stil")

func _staat_stil(r: Regie) -> bool: return not r.wereld.dier("speler").loopt() and not r.wereld.dier("maatje").loopt()

## Kijkt zoveel tellen, een paar keer per tel, en geeft per dier het ergste.
func _kijk(r: Regie, s: float) -> Dictionary:
	var ergst := {"speler": 0.0, "maatje": 0.0}
	var tot := tijd + s
	while tijd < tot and r.roep._groot != "":
		await _s(0.2)
		if _staat_stil(r) and r.figuur != null and is_instance_valid(r.figuur) and r.figuur.visible: for id: String in ergst: ergst[id] = maxf(ergst[id], _achter_de_letter(r, id))
	return ergst

func _keur(r: Regie, wat: String, s: float) -> void:
	var ergst := await _kijk(r, s)
	for id: String in ergst: if ergst[id] > MAG: fout("%s: %d%% van %s zit achter de letter" % [wat, ergst[id] * 100, "het konijn" if id == "speler" else "Stip"])

## Tot deze letter groot in beeld staat en het oor open is; het kind denkt nog na. Wat er te schrijven is schrijft het.
func _tot_letter(r: Regie, l: String) -> bool:
	Oor.antwoorden = []
	Oor.daarna = "wacht"
	return await _wacht(func() -> bool:
		if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
		return r._wacht["soort"] == "roep" and r._wacht["wat"] == l and r.roep._groot == l and r.figuur != null and is_instance_valid(r.figuur) and r.figuur.visible, "%s groot in beeld" % l)

func _roept(l: String) -> void:
	Oor.daarna = "goed"
	var straks := [0.0]
	await _wacht(func() -> bool:
		if tijd > straks[0]:                                  # het kind is uitgedacht
			straks[0] = tijd + 2.0
			Oor.stop()
		Oor.antwoorden.clear()
		return h.regie.roep._groot != l, "hij wordt geroepen")

## Hoofdstukje `nr` vanaf `stand`, met de letters die dan komen. Bij `tikt_bij` tikt het kind rond. Dan door tot stap `daarna`.
func _bij(nr: int, stand: Dictionary, letters: Array, tikt_bij: String, daarna: String, maten := MATEN) -> void:
	for maat in maten:
		_oor = Oor.get_script()
		Oor.set_script(load("res://tests/kind_oor.gd"))
		if nr == 4: await _vanaf_stuk("wekken", maat)
		else: await _in(nr, stand, maat)
		var r: Regie = h.regie
		if nr == 4 and await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "het roepbord"): _tik_op("roepbord")
		for l: String in letters:
			if not await _tot_letter(r, l): break
			await _keur(r, "hoofdstukje %d op %s, %s" % [nr, maat, l], 2.0)
			if nr == 2: for id: String in ["speler", "maatje"]:      # op het plein is er plaats: daar staat hij helemaal vrij, onder jullie voeten
				var v: Rect2 = r.wereld.dier(id).vlak()
				var om := Rect2(r.wereld.op_scherm(r.figuur.position) + r.figuur.ruimte().position, r.figuur.ruimte().size)
				if om.intersects(Rect2(r.wereld.op_scherm(v.position), Vector2.ZERO).expand(r.wereld.op_scherm(v.end)).grow(-6.0)): fout("hoofdstukje 2 op %s: %s staat over %s heen" % [maat, l, "het konijn" if id == "speler" else "Stip"])
			for o: Opschrift in r.borden(): if o.waar(l).size() > 0 and r.wereld.op_scherm(o.position).y < 14.0: fout("hoofdstukje %d op %s: het bord %s is uit beeld" % [nr, maat, o.woord])
			if l == tikt_bij and maat in TIKT_OP: for p: Vector2 in [Vector2(0.12, 0.9), Vector2(0.9, 0.86), Vector2(0.62, 0.97), Vector2(0.4, 0.62)]:
				_tik(r.wereld.get_global_transform() * Vector2(r.wereld.size.x * p.x, r.paneel.position.y * p.y))
				await _staan(r)
				await _keur(r, "hoofdstukje %d op %s, %s, na een tik op %s" % [nr, maat, l, p], 0.5)
			await _roept(l)
		await _tot(daarna)
		await _s(1.5)
		if nr == 2: waar(absf(r.wereld._zak_min) < 0.1 and not r.wereld._groots.has_area(), "op %s staat het toneel daarna weer gewoon" % maat)
		await _eind()
