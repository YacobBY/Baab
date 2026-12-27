# SPDX-License-Identifier: GPL-3.0-or-later
class_name Zwerfproef
extends Speelproef
## Een kind dat alles door elkaar doet, in een hoofdstukje met meer plekken: het tikt op wat het ziet, loopt heen en weer, vraagt om hulp, zegt niets of iets anders, en
## gaat midden in het verhaal weg en komt terug. Het moet er altijd uitkomen. Zonder wachten, dus een heel hoofdstukje duurt een halve tel.
##   await _zwerf(3, zaad)              hoofdstukje 3 met de grillen uit dit zaad; geeft de stappen. Komt het er niet uit, dan is dat een fout, met wat het kind het laatst deed
##   await _volgt_de_hints(3)           een kind dat alleen doet waar Stip naar wijst
##   await _alle_standen(3)             geen toeval maar alles: elke stand waar het hoofdstukje in kan komen (wat er af is, waar het kind is, wat het in zijn tas heeft), en alles wat
##                                      het daar kan doen. Vanaf elke stand moet het einde te halen zijn. Duurt een tiende tel per stap, en geeft {stand: [waar je dan kunt komen]}
##   await _weg_op_elk_beeld(3, 2)      gaat vanaf elk punt waar bewaard wordt op elk (tweede) beeld weg. Wat er nog liep mag dan niets meer vragen aan een plek die er niet meer is:
##                                      dat is een motorfout, en in de browser staat het beeld daarna stil. Een lang hoofdstukje mag in drie bestanden, die dan naast elkaar draaien:
##                                      (16, 9, 1), (16, 9, 4) en (16, 9, 7) zijn samen dezelfde beelden als (16, 3)
##   grillig = 0.8                      zo vaak doet het iets zomaar; de rest van de tijd doet het wat het verhaal vraagt
##   oor = "door elkaar"                wat het oor hoort: "goed" "stem" "stil" "geen", of steeds iets anders
## Een even zaad speelt op een telefoon, een oneven op een staande tablet: daar ligt de balk over een deel van de plek.
## Elk hoofdstukje met meer plekken krijgt zo'n proef: func test_door_elkaar(): for z in 20: await _zwerf(3, z)

const BEELDEN := 9000                  ## zo lang mag het hoogstens duren
var grillig := 0.75
var tot_beeld := 1500                 ## _weg_op_elk_beeld: zo lang duurt het langste stuk tussen twee bewaarpunten hoogstens
var oor := "door elkaar"
var lot := RandomNumberGenerator.new()
var deed: Array[String] = []           ## wat het kind het laatst deed
var weg_geweest := 0
var bezocht := {}                      ## plek -> hoe vaak
var volgordes := {}                    ## in welke volgordes de stukken al af kwamen, over alle kinderen heen
var _echt_oor: Script

func _begin(zaad: int) -> Hoofd:
	lot.seed = zaad
	seed(zaad)
	deed.clear()
	weg_geweest = 0
	bezocht.clear()
	if oor != "geen":
		_echt_oor = Oor.get_script()
		Oor.set_script(load("res://tests/nep_oor.gd"))
	return await hoofd(Vector2i(360, 640) if zaad % 2 == 0 else Vector2i(480, 640))

func _eind(h: Hoofd) -> void:
	h.stop_verhaal()
	await beelden(3)
	ruim_op()
	if _echt_oor != null: Oor.set_script(_echt_oor)
	_echt_oor = null

func _volgt_de_hints(nr: int) -> Array:
	grillig = 0.0
	return await _zwerf(nr, 1)

func _zwerf(nr: int, zaad: int) -> Array:
	var h := await _begin(zaad)
	h.speel(nr)
	var stappen: Array = []
	var was := ""
	for i in BEELDEN:
		await beelden()
		var r: Regie = h.regie
		if r == null or not is_instance_valid(r) or r.paneel == null or h._wisselt: continue
		stappen = r.stappen
		if r._stap == "klaar": break
		if oor != "geen": Oor.daarna = oor if oor != "door elkaar" else ["goed", "goed", "stem", "stil"][lot.randi() % 4]
		_kijk_na(r)
		if r.reis.plek != was: bezocht[r.reis.plek] = int(bezocht.get(r.reis.plek, 0)) + 1
		was = r.reis.plek
		_doe_iets(h, r, 0.0 if i > BEELDEN * 0.7 else grillig)      # op het laatst alleen nog wat het verhaal vraagt: ook dan moet het lukken
	var r: Regie = h.regie
	if r._stap != "klaar": fout("zaad %d: hier komt het kind niet uit: %s op %s; het laatst: %s" % [zaad, r.stand(), r.reis.plek, deed.slice(-12)])
	else:
		volgordes[" ".join(r.reis.klaar)] = zaad
		for i in 300: if r._boven.get_node_or_null("slot/verder") == null: await beelden()
		waar(r._boven.get_node_or_null("slot/verder") != null, "zaad %d: aan het eind staan de knoppen er" % zaad)
	await _eind(h)
	return stappen

## Alles waar een vinger nu iets mee kan: wat er op de plek staat, en de zeilbootjes waar het verhaal op wacht.
static func _te_tikken(r: Regie) -> Dictionary:
	var uit: Dictionary = r.wereld.vlakken()
	var v := r.vlakken()
	for k: String in v: if k.begins_with("bootje:"): uit[k] = v[k]
	return uit

## Wat altijd waar moet zijn.
func _kijk_na(r: Regie) -> void:
	if te_veel_dieren(r.wereld.dieren().keys()): fout("meer dan twee dieren in beeld op %s: %s" % [r.reis.plek, r.wereld.dieren().keys()])
	for soort: String in ["speler", "maatje"]: if r.wereld.dier(soort) == null and not r.les(): fout("%s is weg, op %s bij %s" % [soort, r.reis.plek, r._stap])
	if not r.wachten.wacht_nu or r.wachten._los != null or r._wacht["soort"] != "tik": return
	if r._zeespel.values().any(func(q: RefCounted) -> bool: return q.leeft()): return      # het kind speelt met de sleep of de schelpen: de grote boot is dan even weg, en het vinkje brengt hem terug
	var wat := str(r._wacht["wat"])
	var knop := wat if ":" in wat else "ding:" + wat
	if wat.begins_with("tas:"): waar(r.paneel.vakje(wat.replace(":", "/")) != null, "het verhaal wacht op %s, en dat zit niet in de tas" % wat)
	elif not _te_tikken(r).has(knop): fout("het verhaal wacht op %s, en dat is op %s niet te tikken" % [knop, r.reis.plek])

## Naast jou en Stip staan er hoogstens twee dieren. De zusjes tellen samen als een, en Rana hoort er dan bij. Het hondje van verhaal 6 (`hond`) is klein leven zonder stem: dat telt niet mee.
static func te_veel_dieren(wie: Array) -> bool:
	var over := wie.filter(func(id: String) -> bool: return not id in ["speler", "maatje", "hond"])
	var samen := over.filter(func(id: String) -> bool: return id in Praten.DRIE)
	return over.size() - maxi(samen.size() - 1, 0) > 2

## Past het kind op de winkel van de bakker (hoofdstukje 24), dan tikt het op de oven als de bel gaat, ook midden in een letter.
func _oven(r: Regie) -> void:
	if not is_instance_valid(r.groot) or not r.groot is BakVlak or r.groot.is_queued_for_deletion(): return
	var w: BakVlak = r.groot
	if w.klaar_vak() >= 0: w.tik(w.deur_vlak(w.klaar_vak()).get_center() * PixelVak.PX)

func _doe_iets(h: Hoofd, r: Regie, gril: float) -> void:
	_oven(r)
	if r._wacht["soort"] == "schrijf":
		if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
		if lot.randf() > gril * 0.3: return
	if lot.randf() >= gril:
		if r.wachten.wacht_nu and r._wacht["soort"] == "tik": _tik_op_knop(r, str(r._wacht["wat"]))
		return
	var kans := lot.randf()
	if kans < 0.04 and r._stap != "": _loop_weg(h, r)
	elif kans < 0.12: r._op_dier("maatje")
	elif kans < 0.17: r._hint()
	elif kans < 0.25: r._op_paneel(["ballon", "oor", "speldje:baa"][lot.randi() % 3])
	else:
		var v := _te_tikken(r)
		var knoppen := v.keys()
		if kans < 0.55: knoppen = knoppen.filter(func(k: String) -> bool: return k.begins_with("uitgang:"))
		if knoppen.is_empty(): return
		var k: String = knoppen[lot.randi() % knoppen.size()]
		deed.append(k)
		r.wereld.tik(v[k].get_center())

func _tik_op_knop(r: Regie, wat: String) -> void:
	deed.append("(" + wat + ")")
	if wat.begins_with("tas:"): return r._op_paneel(wat)
	if wat.begins_with("bootje:"):
		for b in r.bootjes: if b.letter == wat.get_slice(":", 1): r._tik_eerst(b.zeil(), false)
		return
	var v: Dictionary = r.wereld.vlakken()
	var k := wat if ":" in wat else "ding:" + wat
	if v.has(k): r.wereld.tik(v[k].get_center())

## Naar het beginscherm, en meteen weer terug: het verhaal gaat verder waar het was.
func _loop_weg(h: Hoofd, r: Regie) -> void:
	deed.append("weg en terug")
	weg_geweest += 1
	var nr := r.nummer
	r.naar_de_deur()
	h.speel(nr)

func _weg_op_elk_beeld(nr: int, stap := 1, eerste := 1) -> void:
	if oor == "door elkaar": oor = "goed"
	var h := await _begin(2)
	OS.low_processor_usage_mode_sleep_usec = 3000        # anders slaapt de motor per beeld twee keer zo lang
	if oor != "geen": Oor.daarna = oor
	var bewaard := {"gebleven": {}, "tas": [], "thuis": []}
	var keer := 0
	while true:
		var verder := false
		var uit := false
		for tel in range(eerste, tot_beeld, stap):
			for k: String in bewaard: Staat.gegevens[k] = bewaard[k].duplicate(true)
			h.speel(nr)
			while h.regie.paneel == null: await beelden()
			var r: Regie = h.regie
			for i in tel:
				_oven(r)
				if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
				elif r._wacht["soort"] == "tik" and nr == 1: r.wereld.getikt.emit(r._wacht["wat"])
				elif r._wacht["soort"] == "tik" and r.wachten.wacht_nu: _tik_op_knop(r, str(r._wacht["wat"]))
				await beelden()
				uit = r._stap == "klaar"
				if uit: break
			verder = Staat.gegevens["gebleven"].get("tot", "") != bewaard["gebleven"].get("tot", "")
			r.naar_de_deur()
			await beelden(4)
			keer += 1
			if verder or uit: break
		if uit: break
		if not verder:
			fout("hoofdstukje %d komt na '%s' niet verder" % [nr, bewaard["gebleven"].get("tot", "")])
			break
		for k: String in bewaard: bewaard[k] = Staat.gegevens[k].duplicate(true)
	waar(keer > 20, "het kind ging %d keer weg" % keer)
	OS.low_processor_usage_mode_sleep_usec = 6900
	await _eind(h)

# ------------------------------------------------------------------ alle standen

## Tot het verhaal weer op het kind wacht en niemand meer praat, of tot het uit is.
func _tot_rust(h: Hoofd) -> bool:
	for i in 3000:
		await beelden()
		var r: Regie = h.regie
		if r.paneel == null or h._wisselt: continue
		if r._stap == "klaar": return true
		if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
		if r.wachten.wacht_nu and r.wachten._raak == null and r.wachten._door == "" and r.wachten._los == null and r._wacht["soort"] == "tik" and r._spreekt == "" and r._tussendoor.is_empty(): return true
	fout("het verhaal komt niet tot rust: %s op %s" % [h.regie.stand(), h.regie.reis.plek])
	return false

func _stand_van(r: Regie) -> Dictionary:
	if r._stap == "klaar": return {"naam": "klaar"}
	var af: Array = r.reis.klaar.duplicate()
	var tas: Array = Staat.tas.duplicate()
	for l: Array in [af, tas]: l.sort()
	return {"naam": "%s | %s | %s | %s" % [" ".join(af), r.reis.plek, " ".join(tas), r._wacht["wat"]], "waar": r.reis.zo_staat_het("-"), "knoppen": _te_tikken(r).keys().filter(func(k: String) -> bool: return not k in ["dier:speler", "dier:maatje"] or k == r._wacht["wat"]) + ([r._wacht["wat"]] if str(r._wacht["wat"]).begins_with("tas:") else [])}

func _alle_standen(nr: int) -> Dictionary:
	grillig = 0.0
	if oor == "door elkaar": oor = "goed"
	var h := await _begin(1)
	h.speel(nr)
	await _tot_rust(h)
	var rij: Array = [_stand_van(h.regie)]
	var naar := {rij[0]["naam"]: []}
	while not rij.is_empty() and naar.size() < 400:
		var s: Dictionary = rij.pop_front()
		if s["naam"] == "klaar": continue
		for k: String in s["knoppen"]:
			Staat.gegevens["gebleven"] = s["waar"].duplicate(true)      # het kind kwam hier, en doet nu dit
			h.speel(nr)
			if not await _tot_rust(h): continue
			var r: Regie = h.regie
			if k.begins_with("tas:"): r._op_paneel(k)            # iets in de tas, onder in beeld
			elif not _te_tikken(r).has(k): continue
			else: r.wereld.tik(_te_tikken(r)[k].get_center())
			await beelden(2)
			if not await _tot_rust(h): continue
			_kijk_na(h.regie)
			var n := _stand_van(h.regie)
			if not n["naam"] in naar[s["naam"]]: naar[s["naam"]].append(n["naam"])
			if naar.has(n["naam"]): continue
			naar[n["naam"]] = []
			rij.append(n)
	var goed := {"klaar": true}                              # terug vanaf het eind: waar kun je allemaal vandaan komen?
	var meer := true
	while meer:
		meer = false
		for s: String in naar: if not goed.has(s) and naar[s].any(func(n: String) -> bool: return goed.has(n)):
			goed[s] = true
			meer = true
	for s: String in naar: if not goed.has(s): fout("vanaf hier komt het kind er niet meer uit: %s" % s)
	waar(naar.has("klaar"), "het einde is te halen")
	await _eind(h)
	return naar
