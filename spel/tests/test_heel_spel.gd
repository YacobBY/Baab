# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een kind dat door het hele spel springt: een raampje, de deur, nog eens, verder, het pijltje, de terugknop, voor grote mensen, helemaal opnieuw, twee tikken vlak na elkaar, en de
## bladzijde die opnieuw laadt op een willekeurig moment. Steeds begint een hoofdstukje waar het kind daar was, met de letters en de spullen die daarbij horen, en wat uit was blijft uit.
## Aan het eind speelt het alles nog uit. Zonder wachten; test_heel_spel_echt.gd doet het in echte tijd, met een vinger.

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(480, 640), Vector2i(360, 780)]

var h: Hoofd
var maat := MATEN[0]
var uit := {}                          ## welke hoofdstukjes al eens uit waren

func _mis(wat: String) -> void: fout("%s; het laatst: %s" % [wat, " > ".join(deed.slice(-12))])

## Wat er van dit hoofdstukje bewaard is, zonder hoe lang het al duurt; "" = niets.
static func _bewaard(nr: int) -> String:
	var g: Dictionary = Staat.gegevens["gebleven"]
	if int(g.get("hoofdstuk", 0)) != nr: g = Staat.gegevens["bewaard"].get(str(nr), {})
	if g.is_empty(): return ""
	g = JSON.parse_string(JSON.stringify(g))
	g.erase("s")
	return JSON.stringify(g)

## De bladzijde laadt opnieuw: wat niet in het bestand staat is weg.
func _herlaad() -> void:
	deed.append("HERLADEN")
	var tekst := FileAccess.get_file_as_string(Staat.BESTAND)
	Staat.bewaart = false
	h.stop_verhaal()
	await beelden(3)
	ruim_op()
	h = await hoofd(maat)
	var f := FileAccess.open(Staat.BESTAND, FileAccess.WRITE)
	f.store_string(tekst)
	f.close()
	Staat.laad()
	Staat.bewaart = true
	await h.ga("titel")

## Het kind kiest hoofdstukje `nr`, op deze manier. Klopt het met wat er bewaard was?
func _kiest(nr: int, wat: String, hoe: Callable) -> void:
	var was := _bewaard(nr)
	deed.append("%s->%d" % [wat, nr])
	hoe.call()
	for i in 400:
		if h.regie != null and h.regie.paneel != null and not h._wisselt and not h.regie.stappen.is_empty(): break
		await beelden()
	var r: Regie = h.regie
	if r == null or r.paneel == null or r.nummer != nr: return _mis("hoofdstukje %d begint niet" % nr)
	if r.stappen.size() > 1: return                          # het is al een stukje verder
	var hoort := {"thuis": Staat.BEGIN[nr]["thuis"], "tot": ""} if was == "" else JSON.parse_string(was) as Dictionary
	if r.gebleven() != hoort["tot"] or str(Staat.gegevens["thuis"]) != str(hoort["thuis"]): _mis("hoofdstukje %d begint na '%s' met %s, en het was na '%s' met %s" % [nr, r.gebleven(), Staat.gegevens["thuis"], hoort["tot"], hoort["thuis"]])
	if hoort.has("plek") and r.reis.plek != hoort["plek"]: _mis("hoofdstukje %d: het kind was op %s en is nu op %s" % [nr, hoort["plek"], r.reis.plek])
	for a: String in hoort.get("af", []): if not a in r.reis.klaar: _mis("hoofdstukje %d: %s was af, en nu niet meer" % [nr, a])
	if nr == 1: for d: String in Staat.tas: if not d in ["verf", "thee", "pet"]: _mis("%s hoort niet in de tas bij hoofdstukje 1" % d)

func _twee_keer(f: Callable) -> Callable: return func() -> void: for i in 1 + int(lot.randf() < 0.3): f.call()

func _op_de_titel() -> void:
	for n: int in uit: if not n in Staat.gegevens["klaar"]: _mis("hoofdstukje %d was uit, en nu niet meer" % n)
	for n: int in Staat.gegevens["klaar"]: uit[n] = true
	var s: Scherm = h.scherm
	var kans := lot.randf()
	if kans < 0.12:
		var b := h.leg_op("ouder")
		var had := JSON.stringify(Staat.gegevens["instellingen"])
		if kans < 0.03:
			deed.append("HELEMAAL OPNIEUW")
			for i in 2:
				b._lijst.get_node("opnieuw").pressed.emit()
				await beelden(3)
			uit.clear()
			gelijk([Staat.gegevens["klaar"], Staat.tas, Staat.gegevens["bewaard"], JSON.stringify(Staat.gegevens["instellingen"]), h.naam, h.blad()], [[], [], {}, had, "titel", null], "helemaal opnieuw: alles leeg, behalve de instellingen")
			return
		Staat.stel_in("ondertitel", ["regel", "hokjes"][lot.randi() % 2])
		h.terug()
		await beelden(2)
		return
	var nr := lot.randi_range(1, 5)
	if kans < 0.4 or s.get_node_or_null("raam1") == null: await _kiest(Hoofd.achter_de_deur(), "deur", _twee_keer(s._op_deur))
	else: await _kiest(nr, "raam", _twee_keer(s._op_raam.bind(nr)))

## Een keer per beeld iets, midden in een hoofdstukje. In hoofdstukje 1 zijn er geen andere plekken.
func _speelt(gril: float) -> void:
	var r: Regie = h.regie
	if r.nummer > 1:
		_kijk_na(r)
		_doe_iets(h, r, gril)
	elif r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
	elif r._wacht["soort"] == "tik":
		var v: Dictionary = r.wereld.vlakken()
		if lot.randf() < gril: r.wereld.tik(v[v.keys()[lot.randi() % v.size()]].get_center())
		else: r.wereld.getikt.emit(r._wacht["wat"])

func _door_het_hele_spel(zaad: int, stappen: int, herladen: int) -> void:
	maat = MATEN[zaad % 3]
	h = await _begin(zaad)
	Staat.bewaart = true
	Staat.bewaar()
	uit.clear()
	var vlijtig := 0                                         # zoveel beelden doet het nu gewoon wat het verhaal vraagt
	for i in stappen:
		await beelden()
		if h._wisselt: continue
		if h.naam != "titel" and lot.randf() < 0.006 and herladen > 0:
			herladen -= 1
			await _herlaad()
			continue
		if h.naam == "titel":
			await _op_de_titel()
			vlijtig = 400 if lot.randf() < 0.35 else 0
			continue
		Oor.daarna = ["goed", "goed", "stem", "stil"][lot.randi() % 4]
		var einde: Node = h.scherm if h.naam == "kijkje" else h.regie._boven.get_node_or_null("slot") if h.regie.paneel != null and h.regie._stap == "klaar" else null
		if einde != null:
			if einde.get_node_or_null("verder") == null: continue
			var nr: int = 1 if h.naam == "kijkje" else h.regie.nummer
			match lot.randi() % 4:
				0: await _kiest(nr, "nog eens", _twee_keer(einde._kies.bind("nogeens")))
				1, 2 when nr < 5: await _kiest(nr + 1, "verder", _twee_keer(einde._kies.bind("verder")))
				_: h.terug() if h.naam == "kijkje" else h.regie.naar_de_deur()
			continue
		if h.regie == null or h.regie.paneel == null or h.regie._stap == "klaar": continue
		var kans := lot.randf()
		if kans < 0.008:
			deed.append("terug(%s)" % h.regie._stap)
			if kans < 0.004: h.terug()
			else: h.regie._op_paneel("deur")
		else: _speelt(0.0 if vlijtig > 0 else 0.55)
		vlijtig -= 1
	for nr in range(1, 6):                                   # en dan speelt het alles nog uit, waar het ook was
		h.speel(nr)
		var klaar := false
		for i in 6000:
			await beelden()
			if h._wisselt or h.regie == null or h.regie.paneel == null and h.naam != "kijkje": continue
			Oor.daarna = "goed"
			klaar = h.naam == "kijkje" and h.scherm.get_node_or_null("verder") != null or h.naam != "kijkje" and h.regie._stap == "klaar"
			if klaar: break
			if h.naam != "kijkje": _speelt(0.0)
		if not klaar: _mis("hoofdstukje %d is niet meer uit te spelen: %s" % [nr, h.regie.stand()])
	Staat.bewaart = false
	await _eind(h)

func test_heel_spel() -> void: for zaad in [3, 7]: await _door_het_hele_spel(zaad, 2200, 5)
