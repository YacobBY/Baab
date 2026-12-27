# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
## Het slot vanaf verhaal 2: acht letters in twee rijen, op elke plek die er is en op elke maat. Van rechts naar links zoals op de tas, en voor niemand. Op een tablet passen ze naast
## elkaar: daar is het een rij, en hangt er geen letter over de zeilen of de borden.

const Boekplekken := preload("res://tests/nep/boekplekken.gd")
const Nep := preload("res://tests/nep/nepplekken.gd")
const HIER_EINDIGT_HET := ["heuvel", "tuin", "tuinhuis"]      ## op deze plekken mag er nooit iemand achter een letter staan; ergens anders alleen als er boven zijn kop geen plaats is
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(360, 780), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]

const AAN_ZEE := ["baba_zee", "rana_zee", "baba_droog"]      ## achteraan, bij het water: daar staat nooit iemand als het hoofdstukje uit is, en boven zijn kop is er geen plaats voor twee rijen
const OP_DE_PAAL := ["qamar_paal"]      ## de steiger: aan het eind van 27 staat Qamar klaar op `qamar_vooraan`, en niet meer op haar paal
const IN_HET_RAAM := ["wachter_mand", "wachter_bank"]      ## de kamer van de wachter: daar komt hij alleen langs, op weg naar binnen

var _lijnen := {}                                            ## "taa 44" -> punten op de lijn van die letter

func _tot(h: Hoofd, f: Callable) -> void:
	for i in 400:
		await beelden()
		if h.regie.paneel != null and not h._wisselt and f.call(): return
	fout("dat komt niet: %s" % [h.regie.stand()])

## Een hoofdstukje van verhaal 2, met de echte plekken: de proef zegt zelf wie waar staat.
func _begin(maat: Vector2i) -> Regie:
	var h := await hoofd(maat)
	h.speel(2)
	await _tot(h, func() -> bool: return h.regie.wachten.wacht_nu)
	Nep.ruim_op()
	h.regie.wachten.wacht_nu = false
	return h.regie

## Staan er op deze plek paren voor de zusjes, dan staan die er ook.
func _zet(r: Regie, plek: String, waar_: String) -> void:
	var staan: Dictionary = Platen.plek(plek)["staan"]
	r.reis.dieren.clear()
	if waar_.begins_with("noera_") and staan.has(waar_.replace("noera_", "yara_")): r.zet("zusjes", "%s/%s" % [plek, waar_.trim_prefix("noera_")])
	else: r.zet("nabil", "%s/%s" % [plek, waar_], {"plaat": PratendPortret.plaat("nabil")})

func test_twee_rijen_voor_niemand() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk3.gd"}
	for maat in MATEN:
		var r := await _begin(maat)
		for plek: String in Platen.plekken():
			if Boekplekken.PLEKKEN.has(plek): continue               # daar speelt verhaal 3, met een boekje: zie hieronder
			var staan: Array = Platen.plek(plek)["staan"].keys().filter(func(s: String) -> bool: return not s.begins_with("stip_") and not s.begins_with("yara_") and not s in ["speler", "maatje"] and not (plek == "strand" and s in AAN_ZEE) and not (plek == "steiger" and s in OP_DE_PAAL) and not (plek == "wachterskamer" and s in IN_HET_RAAM))
			for n in staan.size():
				var nr := (11 if plek in ["grotetrap", "leeszaal", "markt"] else 6) + n % 5      # op de plekken van verhaal 3 zwaaien alleen de letters van dat verhaal
				r.nummer = nr
				Staat.begin_van(nr)
				if nr == 6: Staat.gegevens["thuis"] += ["waaw", "taa"]      # wie Waaw eerst schreef
				if nr == 9: Staat.gegevens["thuis"] += ["jaa"]
				if nr == 11:                                             # aan het eind van 11 is Kaaf thuis, en zit het boekje in de tas
					Staat.gegevens["thuis"] += ["kaaf"]
					Staat.gegevens["tas"] += ["boekje"]
				if nr in [8, 10]:                                            # ... en dan staat hij de rest van het verhaal voor Taa
					var thuis: Array = Staat.gegevens["thuis"]
					var bij := thuis.find("taa")
					thuis.remove_at(bij)
					thuis.insert(bij + 1, "taa")
				r._stap = ""
				if staan[n].begins_with("zayn"): continue                 # daar hangt een bij, zo groot als een lichtje: nooit Nabil. Het echte slot van het winkeltje staat in test_winkeltje.gd
				_zet(r, plek, staan[n])
				await r.reis.ga(plek)
				r.slot()
				await _tot(Hoofd.nu, func() -> bool: return r._boven.get_node_or_null("slot/verder") != null)
				await beelden(3)
				_kijk(r, plek in HIER_EINDIGT_HET, "%s, met iemand op %s, hoofdstukje %d, op %s" % [plek, staan[n], nr, maat])
				r._boven.get_node("slot").free()
		Hoofd.nu.stop_verhaal()
		await beelden(2)
		ruim_op()
	Hoofd.boek = {}

## In verhaal 3 zitten de letters van eerder in je boekje. Aan het eind zwaaien alleen die van nu, op een rij van rechts naar links, en niet over elkaar.
func test_in_verhaal_3_zwaaien_alleen_de_letters_van_nu() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk3.gd"}
	for maat in MATEN:
		var r := await _begin(maat)
		for plek: String in Boekplekken.PLEKKEN: if Boekplekken.is_er(plek): for nr: int in [12, 15]:
			r.nummer = nr
			Staat.begin_van(nr)
			r._stap = ""
			await r.reis.ga(plek)
			r.slot()
			await _tot(Hoofd.nu, func() -> bool: return r._boven.get_node_or_null("slot/verder") != null)
			await beelden(3)
			var wat := "%s, hoofdstukje %d, op %s" % [plek, nr, maat]
			var slot: Slot = r._boven.get_node("slot")
			gelijk(slot.letters.map(func(f: LetterFiguur) -> String: return f.letter), Staat.BEGIN[nr]["thuis"].slice(8), wat + ": de letters van dit verhaal")
			var vakken: Array = slot.letters.map(func(f: LetterFiguur) -> Rect2: return Rect2(f.position + f.vlak().position, f.vlak().size))
			for i in vakken.size():
				waar(Rect2(0, 0, slot.size.x, r.paneel.position.y).encloses(vakken[i]), "%s: letter %d is in beeld: %s" % [wat, i, vakken[i]])
				if i > 0: waar(vakken[i].end.x < vakken[i - 1].position.x + 1.0, "%s: letter %d staat links van de vorige" % [wat, i])
			slot.free()
		Hoofd.nu.stop_verhaal()
		await beelden(2)
		ruim_op()
	Hoofd.boek = {}

## Vier brede letters naast elkaar (Saad, de dikke Taa, Zaa en Daad) passen op een smalle telefoon alleen als ze een stukje kleiner zijn.
func test_vier_brede_letters_passen_in_beeld() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk3.gd"}
	for maat in MATEN:
		var r := await _begin(maat)
		for nr: int in [15, 20, 25, 30, 34, 35]:
			r.nummer = nr
			Staat.begin_van(nr)
			if nr % 5 == 4 and not "daad" in Staat.gegevens["thuis"]: Staat.gegevens["thuis"].append("daad")      # aan het eind van 34 is hij net thuis
			r._stap = ""
			await r.reis.ga("kade")
			r.slot()
			await _tot(Hoofd.nu, func() -> bool: return r._boven.get_node_or_null("slot/verder") != null)
			await beelden(3)
			var slot: Slot = r._boven.get_node("slot")
			gelijk(slot.letters.size(), 4, "hoofdstukje %d: vier letters" % nr)
			var vakken: Array = slot.letters.map(func(f: LetterFiguur) -> Rect2: return Rect2(f.position + f.vlak().position, f.vlak().size))
			for i in vakken.size():
				waar(vakken[i].position.x >= 2.0 and vakken[i].end.x <= slot.size.x - 2.0, "hoofdstukje %d, op %s: %s staat helemaal in beeld: %s" % [nr, maat, slot.letters[i].letter, vakken[i]])
				if i > 0: waar(vakken[i].end.x < vakken[i - 1].position.x + 1.0, "hoofdstukje %d, op %s: %s staat naast de vorige" % [nr, maat, slot.letters[i].letter])
			if nr < 34: gelijk(slot.letters[0].hoog, Slot.hoog(slot.size.x), "hoofdstukje %d, op %s: zo groot als altijd" % [nr, maat])
			waar(slot.letters[0].hoog > 0.7 * Slot.hoog(slot.size.x), "hoofdstukje %d, op %s: en nooit klein" % [nr, maat])
			slot.free()
		Hoofd.nu.stop_verhaal()
		await beelden(2)
		ruim_op()
	Hoofd.boek = {}

func _kijk(r: Regie, streng: bool, wat: String) -> void:
	var slot: Slot = r._boven.get_node("slot")
	var onder := r.paneel.position.y
	var knoppen: Array = ["nogeens", "verder"].map(func(k: String) -> Rect2: return (slot.get_node(k) as Control).get_rect())
	var wie: Array = slot.letters.map(func(f: LetterFiguur) -> String: return f.letter)
	gelijk(wie, Staat.gegevens["thuis"].filter(func(l: String) -> bool: return r.nummer < 11 or l in ["kaaf", "laam", "miem", "sien"]), wat + ": elke letter die thuis is")
	var vakken: Array = slot.letters.map(func(f: LetterFiguur) -> Rect2: return Rect2(f.position + f.vlak().position, f.vlak().size))
	var hoog: float = vakken.reduce(func(laag: float, v: Rect2) -> float: return maxf(laag, v.end.y), 0.0) - vakken.reduce(func(top: float, v: Rect2) -> float: return minf(top, v.position.y), INF)
	for i in vakken.size():
		var v: Rect2 = vakken[i]
		var heel := Rect2(slot.letters[i].position + slot.letters[i].ruimte().position, slot.letters[i].ruimte().size)
		if heel.position.y < 0.0 or not Rect2(0, 0, slot.size.x, onder).encloses(v): fout("%s: %s valt buiten beeld: %s" % [wat, wie[i], heel])
		if heel.position.y - _sprong(slot.letters[i]) < 0.0: fout("%s: %s springt met zijn ogen uit beeld" % [wat, wie[i]])
		for j in i: if v.intersects(vakken[j]): fout("%s: %s en %s staan over elkaar" % [wat, wie[i], wie[j]])
		for k: Rect2 in knoppen: if v.intersects(k): fout("%s: %s staat over een knop" % [wat, wie[i]])
		for id: String in r.wereld.dieren():
			var d: Rect2 = r.wereld.dier(id).vlak()
			var top: float = r.wereld.op_scherm(d.position).y
			if v.end.y > top + 1.0 and (streng or top > hoog + 24.0): fout("%s: %s staat %.0f voor %s" % [wat, wie[i], v.end.y - top, id])
	_kijk_lichtjes(slot, wat)
	for k: Rect2 in knoppen:                                 # de knoppen staan in de balk: niet voor een dier, niet over de tas, en niet over de ballon als een letter zijn naam zegt
		waar(k.position.y >= onder and Rect2(Vector2.ZERO, slot.size).encloses(k) and minf(k.size.x, k.size.y) >= 60.0, "%s: de knoppen staan in de balk: %s" % [wat, k])
		for d: Control in [r.paneel._rij, r.paneel.hoofd, r.paneel._ballon]:
			for v: Control in (r.paneel._rij.get_children() if d == r.paneel._rij else [d]): waar(not Rect2(v.get_global_rect()).grow(-0.6).intersects(k), "%s: een knop ligt over %s" % [wat, v.name])
	waar(r.paneel._ballon.size.x > 100.0 and r.paneel._ballon.size.x == r.paneel._ballon.custom_minimum_size.x, "%s: de ballon heeft nog plaats voor een naam: %s" % [wat, r.paneel._ballon.size])
	var een_rij := slot.size.x >= Scherm.TABLET
	for i in range(1, vakken.size()):                        # de volgorde: van rechts naar links, en verhaal 2 eronder; op een tablet erachteraan
		if een_rij or (i < 4) == (i - 1 < 4): waar(vakken[i].end.x < vakken[i - 1].position.x + 1.0, "%s: %s staat na %s" % [wat, wie[i], wie[i - 1]])
	if een_rij: waar(vakken.all(func(v: Rect2) -> bool: return v.position.y < vakken.map(func(b: Rect2) -> float: return b.end.y).min()), wat + ": op een tablet staan ze op een rij")
	else: waar(vakken.slice(4).all(func(v: Rect2) -> bool: return vakken.slice(0, 4).all(func(b: Rect2) -> bool: return v.get_center().y > b.end.y - 6.0)), wat + ": de letters van nu staan onder die van verhaal 1")

## Op een rij lees je ze achter elkaar: dan mag er nergens een naar woord in staan, in welke volgorde ze ook thuiskwamen (gereedschap/woorden/grof.txt).
func test_op_een_rij_staat_er_geen_naar_woord() -> void:
	var grof := ["ديوت"]
	var lijst := ProjectSettings.globalize_path("res://").path_join("../gereedschap/woorden/grof.txt")
	if FileAccess.file_exists(lijst): for regel in FileAccess.get_file_as_string(lijst).split("\n", false): if not regel.begins_with("#"): grof.append(regel.get_slice("\t", 0))
	for nr in range(6, 11):
		Staat.begin_van(nr)
		var begin: Array = Staat.gegevens["thuis"].duplicate()
		for bij: Array in [[], ["taa"], ["waaw"], ["taa", "waaw"], ["waaw", "taa"], ["daal"], ["jaa"]]:
			Staat.gegevens["thuis"] = begin + bij.filter(func(l: String) -> bool: return not l in begin)
			for om: bool in [false, true]:                       # wie Waaw eerst schreef houdt hem het hele verhaal voor Taa
				var rij: Array = Paneel.rijen().reduce(func(a: Array, b: Array) -> Array: return a + b, [])
				if om and "taa" in rij and "waaw" in rij:
					var i := [rij.find("taa"), rij.find("waaw")]
					rij[i[0]] = "waaw"
					rij[i[1]] = "taa"
				var woord := "".join(rij.map(func(l: String) -> String: return Woorden.letter(l)["ar"]))
				for g: String in grof: waar(not g in woord, "aan het eind van hoofdstukje %d staat er %s in %s" % [nr, g, " ".join(rij)])

## Een lichtje hoort bij zijn eigen letter, ook als de onderste rij stuitert. Hing het lichtje onder Baa vlak boven de twee van Taa, dan stond er een andere letter.
func _kijk_lichtjes(slot: Slot, wat: String) -> void:
	var paar := 0.0                                          # zo ver staan twee lichtjes van een letter uit elkaar
	for f in slot.letters: if f._punten.size() == 2: paar = maxf(paar, f._punten[0].distance_to(f._punten[1]) * LetterFiguur.PX)
	for f in slot.letters: for sprong: float in [0.0, _sprong(f)]:
		for ander in slot.letters: for sprong2: float in [0.0, _sprong(ander)]:
			if ander == f: continue
			for p in _lichtjes(f, sprong):
				for q in _lichtjes(ander, sprong2): if p.distance_to(q) < paar * 2.0: fout("%s: een lichtje van %s hangt bij dat van %s: %.0f, en twee van een letter staan %.0f uit elkaar" % [wat, f.letter, ander.letter, p.distance_to(q), paar])
				var eigen := _tot_de_lijn(p, f, sprong)
				var vreemd := _tot_de_lijn(p, ander, sprong2)
				if vreemd < eigen * (1.3 if sprong + sprong2 == 0.0 else 1.1): fout("%s: een lichtje van %s hangt %.0f van %s, en %.0f van zijn eigen letter" % [wat, f.letter, vreemd, ander.letter, eigen])

func _sprong(f: LetterFiguur) -> float: return minf(f.hoog * 0.42 * LetterFiguur.PX, f.vrij_boven)      # zo hoog stuitert hij op zijn hoogst

func _lichtjes(f: LetterFiguur, sprong: float) -> Array: return Array(f._punten).map(func(p: Vector2) -> Vector2: return f.position + (p - f._midden()) * LetterFiguur.PX - Vector2(0.0, sprong))

func _tot_de_lijn(p: Vector2, f: LetterFiguur, sprong: float) -> float:
	var wie := "%s %s" % [f.letter, f.hoog]
	if not _lijnen.has(wie):
		var lijn: Array[Vector2] = []
		for l in Schrijver.lees(LetterFiguur._streken[f.letter + "_los"]): if l.size() > 1: for q in Schrijver.verdeel(l, 24): lijn.append(q * (f.hoog / 102.0) - f._midden() * LetterFiguur.PX)
		_lijnen[wie] = lijn
	return _lijnen[wie].reduce(func(m: float, q: Vector2) -> float: return minf(m, p.distance_to(f.position + q - Vector2(0.0, sprong))), INF)

## Na het laatste hoofdstukje van een verhaal zegt Stip niet dat het volgende later komt: daar wacht niemand op.
func test_na_het_laatste_van_een_verhaal() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk3.gd"}
	for q: Array in [[5, false], [10, false], [7, true]]:
		var r := await _begin(Vector2i(360, 640))
		r.nummer = q[0]
		Staat.begin_van(q[0])
		r._stap = ""
		await r.reis.ga("kade")
		var gezegd: Array[String] = []
		var hoor := func(id: String) -> void: gezegd.append(id)
		Geluid.stem_klaar.connect(hoor)
		r.slot()
		await _tot(Hoofd.nu, func() -> bool: return r._boven.get_node_or_null("slot/verder") != null)
		Geluid.stem_klaar.disconnect(hoor)
		if not Hoofd.is_er(int(q[0]) + 1): gelijk("nl/die_komt_later" in gezegd, q[1], "na hoofdstukje %d" % q[0])
		Hoofd.nu.stop_verhaal()
		await beelden(2)
		ruim_op()
	Hoofd.boek = {}
