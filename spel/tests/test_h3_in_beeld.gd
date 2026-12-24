# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Wat een kind ziet in hoofdstukje 3, op een kleine en een lange telefoon en op twee tablets. Wie praat staat vooraan, de grote letter van je tas valt over niemands gezicht, Stip
## hangt bij het lezen voor niemand, en wat er van het kind gevraagd wordt is te horen en te lezen.

const VIER := ["baa", "alif", "noen", "raa"]
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(360, 780), Vector2i(480, 640), Vector2i(576, 768)]
const RANA := ["groet:rana:anaa_hoenaa", "rana_nog_een_keer", "groet:rana:hajjaa", "rana_thee_op_het_dak"]      ## wat ze beneden zegt
const DIEREN := {"baba": {"plek": "werkplaats", "staplek": "baba"}, "rana": {"plek": "werkplaats", "staplek": "rana_trap"}, "nabil": {"plek": "kade", "staplek": "nabil_kruk", "plaat": "nabil@kruk"}}
const BORD := ["binnen", "wand", "rana", "leuning", "raa", "ding", "fluistert"]      ## wat er af is voor het bord van het fornuis ...
const HAAL := BORD + ["fornuis", "lijstje", "ketel", "water"]                        ## ... en voor de bootjes

## Zoveel van dit dier (0 tot 1) zit achter een ander dier.
func _verstopt(r: Regie, id: String) -> float:
	var w: Scherm = r.wereld
	var d: Node2D = w.dier(id)
	var v: Rect2 = d.vlak()
	var alle := 0
	var weg := 0
	for y in range(int(v.position.y), int(v.end.y), 2):
		for x in range(int(v.position.x), int(v.end.x), 2):
			var p := Vector2(x, y)
			if not w._raakt_plaat(d.lijf(), p - d.voet()): continue
			alle += 1
			if w.dieren().values().any(func(a: Node2D) -> bool: return a != d and a.visible and a.z_index > d.z_index and w._raakt_plaat(a.lijf(), p - a.voet())): weg += 1
	return float(weg) / maxf(1.0, alle)

## Het gezicht van jou of Stip, in eenheden op het scherm. Met de hand opgemeten, vanaf hun voeten; van achteren is er geen.
func _gezicht(r: Regie, id: String) -> Rect2:
	var d: Node2D = r.wereld.dier(id)
	if d.kijkt in [1, 2]: return Rect2()
	var g := Rect2(-12, -26, 27, 15) if id == "maatje" else Rect2(-25, -25, 25, 19) if d.kijkt == 3 else Rect2(0, -25, 25, 19)
	return Rect2(r.wereld.op_scherm(d.voet() + g.position), g.size * r.wereld.maat())

## Zoveel van dit vak (0 tot 1) zit achter de letter: zijn streek, zijn ogen en zijn lichtje.
func _achter_de_letter(f: LetterFiguur, vak: Rect2) -> float:
	var m := f.get_global_transform().get_scale().x * PixelVak.PX
	var rondjes: Array = [f._kop - Vector2(f._dik, 0.0), f._kop + Vector2(f._dik, 0.0)] + Array(f._punten)
	for lijn in Schrijver.romp(f.letter + "_los"): for p in Schrijver.verdeel(lijn, 40): rondjes.append(p * f.hoog / 102.0 / PixelVak.PX)
	var weg := 0
	for y in 6: for x in 8:
		var hier := vak.position + vak.size * Vector2((x + 0.5) / 8.0, (y + 0.5) / 6.0)
		if rondjes.any(func(q: Vector2) -> bool: return hier.distance_to(f.global_position + (q - f._midden()) * m) < (f._dik + 1.0) * m): weg += 1
	return weg / 48.0 if vak.has_area() else 0.0

func test_rana_staat_vooraan_als_ze_praat() -> void:
	for maat in MATEN:
		await _in(3, {"af": ["binnen", "wand"], "plek": "werkplaats", "dieren": {"baba": {"plek": "werkplaats", "staplek": "rana"}}}, maat)
		var erg := {}
		var kijk := func(r: Regie) -> void:
			if not r._spreekt in RANA or r.wereld.dier("rana") == null or r.wereld.dier("rana").loopt() or r.wereld.dier("rana").hoogte > 0.0 or r.wereld.dier("rana").houding == "glijdt": return
			erg[r._spreekt] = maxf(erg.get(r._spreekt, 0.0), _verstopt(r, "rana"))
		await _tot("leuning", "tik", kijk)
		await _eind()
		await _in(3, {"af": HAAL + ["lucifers", "laarzen", "thee"], "plek": "werkplaats", "thuis": VIER, "dieren": DIEREN}, maat)
		await _tot("klaar", "", kijk)
		await _eind()
		gelijk(erg.keys(), RANA, "%s: alles wat ze beneden zegt is bekeken" % maat)
		for zin: String in erg: if erg[zin] > 0.03: fout("%s: bij '%s' zit %d%% van haar achter een ander" % [maat, zin, erg[zin] * 100])

## Baa, Alif en Noen komen groot in beeld, en later Raa. Zijn ogen en zijn lichtje staan dan niet voor jouw gezicht of dat van Stip.
func test_de_grote_letter_staat_voor_niemand() -> void:
	_oor = Oor.get_script()
	var echt := _oor
	for maat in MATEN:
		for q: Array in [[["binnen"], "wand", ["baa", "alif", "noen"], {"baba": {"plek": "werkplaats", "staplek": "rana", "houding": "staartwijs", "kijkt": 0}}], [["binnen", "wand", "rana", "leuning"], "raa", ["raa"], DIEREN]]:
			Oor.set_script(load("res://tests/kind_oor.gd"))
			await _in(3, {"af": q[0], "plek": "werkplaats", "thuis": VIER.slice(0, 3 if q[1] == "wand" else 4), "dieren": q[3]}, maat)
			var r: Regie = h.regie
			for l: String in q[2]:
				Oor.antwoorden = []
				Oor.daarna = "wacht"                              # het kind denkt nog na: het oor blijft open
				if not await _wacht(func() -> bool: return r._wacht["soort"] == "roep" and r._wacht["wat"] == l and r.figuur != null and is_instance_valid(r.figuur), "%s groot in beeld" % l): break
				waar(r.paneel.tekst() in [Zinnen.tekst("roep_je_letters_wakker"), Zinnen.tekst("roep_zijn_naam")], "%s, %s: er staat bij wat het kind mag doen: '%s'" % [maat, l, r.paneel.tekst()])
				await _wacht(func() -> bool: return not r.wereld.dier("speler").loopt() and not r.wereld.dier("maatje").loopt() and r.figuur._over <= 0.0, "iedereen staat stil")
				for id: String in ["speler", "maatje"]:
					var stuk := _achter_de_letter(r.figuur, _gezicht(r, id))
					if stuk > 0.1: fout("%s: %d%% van het gezicht van %s zit achter %s" % [maat, stuk * 100, id, l])
				Oor.daarna = "goed"
				Oor.stop()
				await beelden(3)
				Oor.antwoorden = []
				await _wacht(func() -> bool: return "naam_" + l in zinnen, "hij wordt geroepen")
			_oor = echt
			await _eind()

## Bij het lezen hangt Stip op haar plank voor niemand, en de vlam brandt boven het bord tot ze gezegd heeft wat het is.
func test_het_bord_van_het_fornuis_lezen() -> void:
	for maat in MATEN:
		_met_microfoon()
		await _in(3, {"af": BORD + ["letter_0", "letter_1", "letter_2"], "plek": "werkplaats", "thuis": VIER, "dieren": DIEREN}, maat)
		var r: Regie = h.regie
		if await _wacht(func() -> bool: return "naar_dat_is_vuur" in zinnen, "Stip zegt wat het is"):
			await _s(0.3)
			waar(r.bord._plaatje_aan > 0.9 and r.bord._plaatje_over > 1.0, "%s: de vlam brandt nog" % maat)
			var stip := Rect2(r.stip.position + Vector2(-26, -44), Vector2(52, 58))      # met haar plank
			waar(not stip.intersects(_gezicht(r, "speler")) or not r.wereld.ruim(), "%s: Stip hangt niet voor je gezicht: %s, %s" % [maat, stip, _gezicht(r, "speler")])
		await _wacht(func() -> bool: return r._stap == "lijstje", "en het verhaal gaat verder")
		waar(r.bord == null, "het bord is weg")
		await _eind()

## Is het eerste bootje binnen, dan vraagt Stip om het tweede. Dat blijft in de ballon staan terwijl het kind roept.
func test_het_tweede_bootje() -> void:
	_met_microfoon()
	await _in(3, {"af": HAAL, "plek": "kade", "tas": ["thee", "kwast", "ketel_vol"], "thuis": VIER, "dieren": DIEREN})
	var r: Regie = h.regie
	var stond := []
	Oor.tijdens = func() -> void: stond.append([r._stap, r.paneel.tekst()])
	await _tot("thee", "tik")
	gelijk(stond[-1], ["laarzen", Zinnen.tekst("daar_wacht_er_nog_een")], "terwijl het oor luistert")
	await _eind()

## Tikt het kind overal op terwijl Baba praat, dan loopt het konijn mee, maar bij de letters staat het weer op zijn plek. En Baba's staart blijft naar de wand wijzen.
func test_overal_tikken_bij_de_wand() -> void:
	_oor = Oor.get_script()
	Oor.set_script(load("res://tests/kind_oor.gd"))
	Oor.daarna = "wacht"
	await _in(3, {"af": ["binnen"], "plek": "werkplaats", "dieren": {"baba": {"plek": "werkplaats", "staplek": "rana", "houding": "staartwijs", "kijkt": 0}}})
	var r: Regie = h.regie
	var hier: Vector2 = load("res://verhaal/hoofdstuk3.gd").BIJ_DE_WAND[0]["speler"]
	if await _wacht(func() -> bool: return "baba_honderd_borden" in zinnen, "Baba praat"):
		_tik(r.wereld.get_global_transform() * r.wereld.op_scherm(Vector2(60, 252)))
		await _wacht(func() -> bool: return r.wereld.dier("speler").voet().distance_to(hier) > 25.0, "het konijn loopt weg over de vloer")
		if await _wacht(func() -> bool: return r._wacht["soort"] == "roep", "de eerste letter"):
			await _wacht(func() -> bool: return not r.wereld.dier("speler").loopt(), "iedereen staat")
			waar(r.wereld.dier("speler").voet().distance_to(hier) < 3.0, "het konijn staat weer op zijn plek: %s" % r.wereld.dier("speler").voet())
			_tik_op("dier:baba")
			await _s(2.0)
			gelijk([r.wereld.dier("baba").houding, r.wereld.dier("baba").kijkt], ["staartwijs", 0], "zijn staart wijst nog naar de wand")
	await _eind()

## Jullie lopen samen de werkplaats in, en het verhaal gaat meteen verder: dan hangt er geen pijl over je gezicht.
func test_binnenkomen() -> void:
	await _in(3)
	var r: Regie = h.regie
	_vaart(3.0)
	var licht := [0.0]
	await _tot("wand", "", func(q: Regie) -> void: if q.reis.plek == "werkplaats" and not h._wisselt and q.wereld._pijlen.has("plein"): licht[0] = maxf(licht[0], q.wereld._pijlen["plein"].modulate.a))
	waar(licht[0] < 0.1, "geen pijl: %.2f" % licht[0])
	await _wacht(func() -> bool: return "baba_honderd_borden" in zinnen and not r.wereld.dier("speler").loopt() and not r.wereld.dier("maatje").loopt(), "iedereen staat")
	var baba: Vector2 = r.wereld.dier("baba").voet()
	waar(r.wereld.dier("speler").kijkt in [0, 1] and r.wereld.dier("speler").voet().x < baba.x, "je kijkt naar Baba, want die praat")
	await _eind()
