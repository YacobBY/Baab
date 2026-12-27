# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## De toeter in verhaal 2 (ui/toeter.gd, kern/regie/bordwerk.gd): elk klinkerteken, en wie er lang maakt. Waaw achter de oe-krul, Jaa achter het i-streepje. In het verhaal, en als het kind er
## zelf mee speelt.

const LETTERS := ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa"]

func _t(r: Regie) -> Toeter: return r.bordwerk()._toeter

## `tekens` = welke klinkertekens het kind al schreef.
func _verhaal_2(tekens := ["streepje", "krul", "istreepje"], maat := Vector2i(360, 640)) -> Regie:
	var r := await _toneel(maat)
	Staat.nu = 6
	Staat.gegevens["thuis"] = LETTERS.duplicate()
	for t: String in tekens: Staat.schreef(t, "pijlen")
	r.paneel.leg()
	return r

func _klank() -> Array: return _gezegd.filter(func(z: String) -> bool: return z.begins_with("stuk_"))

## Schrijft deze streken op het vlak, met hun midden hier.
func _teken(v: TekenVlak, lijnen: Array, midden: Vector2, maat: float) -> void:
	var zet := Transform2D(0.0, Vector2.ONE * maat, 0.0, midden - Schrijver.kader(lijnen).get_center() * maat)
	for l: PackedVector2Array in lijnen:
		_pen_neer(v, zet * l[0])
		for p in l: _pen_naar(v, zet * p)
		_pen_op(v)
func _letter(v: TekenVlak, t: String, midden: Vector2, maat: float) -> void: _teken(v, Schrijver.romp(t) + Array(Schrijver.puntjes(t)).map(func(p: Vector2) -> PackedVector2Array: return PackedVector2Array([p])), midden, maat)

func _wil(r: Regie, teken: String) -> bool:
	for i in 900:
		await beelden()
		var v := r.vlak
		if v != null and is_instance_valid(v) and v._fase == "schrijft" and v._lijnen.is_empty() and v.teken == teken: return true
	fout("het leitje wacht niet op %s maar op %s" % [teken, r.vlak.teken if r.vlak != null and is_instance_valid(r.vlak) else "niets"])
	return false

# ------------------------------------------------------------------ in het verhaal

## Hoofdstukje 6: "pfff", het kind schrijft de krul in de gleuf, "boe!" Dan kruipt Waaw er zelf achter, en Baa wordt smal en pakt zijn hand: "boe", lang.
func test_boe_en_boe_lang() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640)]:
		var r := await _verhaal_2(["streepje"], maat)
		r.toeter("baa", false, "krul")
		var t := _t(r)
		gelijk([t.vlak.bord.woord, t.vlak.bord.klinker(0), t.vlak.bord.stand()["standen"]], ["boe", "krul", ["kaal"]], "Baa, nog zonder krul")
		var groot := [0.0]
		gelijk(await _kind(r, r.toeter_streepje.bind("gleuf", ["kleintje_krult_zich_op"]), func(_r: Regie, v: TekenVlak) -> bool:
			if v._fase == "schrijft": groot[0] = Schrijver.kader([v._punt]).size.y
			return false), true, "de krul")
		waar(groot[0] > 105.0, "die is groot op %s: %.0f" % [maat, groot[0]])
		gelijk([t._zegt, t._duur, t.vlak.bord.stand()["standen"], r.vlak], ["boe", Toeter.KORT, ["goud"], null], "kort")
		gelijk(await r.toeter_lang(), true, "Waaw kruipt er zelf achter")
		gelijk([t._zegt, t._duur, t.vlak.bord.stand()["standen"]], ["boe", Toeter.LANG, ["goud", "goud"]], "lang, en in onze letters staat er hetzelfde")
		gelijk(range(2).map(func(i: int) -> String: return t.vlak.bord.letter(i)["wie"] + "_" + t.vlak.bord.letter(i)["vorm"]), ["baa_begin", "waaw_eind"], "Baa houdt Waaw vast")
		gelijk([Staat.gegevens["geschreven"].has("waaw"), Staat.gegevens["geschreven"]["krul"]["gleuf"]], [false, 1], "Waaw schreef het kind niet, de krul wel")
		r.toeter_weg()
		await _weg()

## Hoofdstukje 9: het i-streepje onder Raa, "ri!", en dan schrijft het kind Jaa erachter: "rie!"
func test_ri_en_rie() -> void:
	var r := await _verhaal_2(["streepje", "krul"])
	r.toeter("raa", false, "istreepje")
	var t := _t(r)
	await _kind(r, r.toeter_streepje.bind("gleuf"))
	gelijk([t._zegt, t._duur], ["ri", Toeter.KORT], "kort")
	gelijk(await _kind(r, r.toeter_lang.bind("pijlen", ["nu_lang_jaa_erachter"])), true, "het kind schrijft Jaa")
	gelijk([t._zegt, t._duur, t.vlak.bord.letter(1)["vorm"]], ["rie", Toeter.LANG, "los"], "lang; Raa houdt niemand vast")
	gelijk([Staat.trede("jaa"), Staat.gegevens["geschreven"]["istreepje"]["gleuf"]], [1, 1], "allebei geteld")
	gelijk(_klank(), ["stuk_ri", "stuk_rie"], "met de stem erbij, als die er is")
	waar("nu_lang_jaa_erachter" in _gezegd and "stip_stip" in _gezegd, "%s" % [_gezegd])
	r.toeter_weg()
	await _weg()

## De opname van een lange oe heet anders dan van een korte, al lees je hetzelfde.
func test_kort_en_lang_hebben_hun_eigen_opname() -> void:
	for q: Array in [["baa", false, "krul", "boe", "stuk_boe"], ["baa", true, "krul", "boe", "stuk_boeoe"], ["raa", true, "istreepje", "rie", "stuk_rie"], ["noen", true, "streepje", "naa", "stuk_naa"], ["waaw", true, "krul", "woe", "stuk_woeoe"], ["jaa", false, "istreepje", "ji", "stuk_ji"]]:
		var k := Schrift.klank(q[0], q[1], q[2])
		gelijk([k["latijn"], k["hokjes"][0]["tekst"], k["hokjes"][0]["klank"]], [q[3], q[3], q[4]], "%s %s" % [q[0], q[2]])

## Elke letter past met elk klinkerteken op het leitje, kort en lang, ook als het kind zelf mag kiezen; en nergens ligt iets over een buur heen.
func test_alles_past_op_het_leitje() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(540, 720)]:
		var r := await _verhaal_2(["streepje"], maat)
		for l: String in LETTERS: if l != "alif": for klinker: String in ["streepje", "krul", "istreepje"]: for lang: bool in [false, true]: for keus: Array in [[], ["streepje", "krul", "istreepje"]]:
			r.toeter(l, lang, klinker)
			var t := _t(r)
			t.zet(l, lang, ["goud", "goud"], klinker, keus)
			var b := t.vlak.bord
			var vak := Rect2(Vector2.ZERO, b.size)
			for i in b.aantal(): waar(vak.encloses(b.vlak_van(i)), "%s %s lang %s keus %s op %s: letter %d past: %s in %s" % [l, klinker, lang, keus.size(), maat, i, b.vlak_van(i), vak])
			var teken := b.past(0, true) * Schrijver.romp(Schrijver.KLINKERS[klinker])[0]
			waar(vak.grow(2.0).has_point(Schrijver.kader([teken]).position - b.position) and vak.grow(2.0).has_point(Schrijver.kader([teken]).end - b.position), "%s %s lang %s: en zijn klinkerteken" % [l, klinker, lang])
			waar(b.schaal() > 0.55, "%s %s lang %s op %s: groot genoeg (%.2f)" % [l, klinker, lang, maat, b.schaal()])
		r.toeter_weg()
		await _weg()

# ------------------------------------------------------------------ een ander teken is nooit fout

## Er hoort een krul, en het kind zet een streepje: "ba!" Dan springt het eraf, en mag het weer. Een i-streepje kent het nog niet: lucht. Na twee keer komt er meer hulp.
func test_een_ander_teken_op_de_toeter() -> void:
	var r := await _verhaal_2(["streepje", "krul"])
	r.toeter("baa", false, "krul")
	var t := _t(r)
	var keer := [0]
	var hulp := []
	var zag := []
	var af: Variant = await _kind(r, r.toeter_streepje.bind("hoofd"), func(_r: Regie, v: TekenVlak) -> bool:
		if v._fase != "schrijft" or v._pen or not v._lijnen.is_empty(): return true
		keer[0] += 1
		hulp.append(v.hulp)
		if keer[0] > 2: return false
		zag.append([t._zegt, t._lucht > 0.0])
		t._zegt = ""
		t._lucht = 0.0
		_teken(v, [PackedVector2Array([Vector2(60, 0), Vector2(30, 15), Vector2(0, 30)])], v.size * 0.5 if keer[0] == 1 else Vector2(v.size.x * 0.5, v._letter_onder().end.y + 60.0), 2.5)
		return true)
	gelijk([af, keer[0]], [true, 3], "de derde keer schrijft het kind de krul")
	gelijk(hulp, ["hoofd", "hoofd", "pijlen"], "na twee keer komt er meer hulp")
	gelijk(_klank(), ["stuk_ba", "stuk_boe"], "eerst ba, en aan het eind boe; bij het teken dat het nog niet kent alleen lucht")
	gelijk(Staat.gegevens["geschreven"]["krul"].get("pijlen", 0), 2, "wat ernaast ging telt niet")
	r.toeter_weg()
	await _weg()

## Op een bord ook: de lijn waait weg, en het bord zegt nog eens wat er hoort.
func test_een_ander_teken_op_een_bord() -> void:
	var r := await _verhaal_2()
	var keer := [0]
	var af: Variant = await _kind(r, r.schrijf_bord.bind("noer", {"wie": ["kind", "er", "er"], "hulp": "hoofd", "streepje": "hoofd"}), func(_r: Regie, v: TekenVlak) -> bool:
		if v.teken != "krul_boven" or keer[0] > 0 or v._fase != "schrijft": return false
		keer[0] += 1
		_teken(v, [PackedVector2Array([Vector2(60, 0), Vector2(30, 15), Vector2(0, 30)])], v.size * 0.5, 2.5)
		return true)
	gelijk([af, _klank()], [true, ["stuk_noe", "stuk_noeoe"]], "noe, en dan met de krul en Waaw erbij het hele stukje")
	await _weg()

## In verhaal 1 is er maar een teken. Daar blijft het zoals het was: een lijn onder de letter waait weg, en de toeter zegt niets.
func test_in_verhaal_1_verandert_er_niets() -> void:
	var r := await _toneel()
	Staat.nu = 4
	r.toeter("raa")
	var t := _t(r)
	var keer := [0]
	await _kind(r, r.toeter_streepje.bind("pijlen"), func(_r: Regie, v: TekenVlak) -> bool:
		if keer[0] > 0 or v._fase != "schrijft": return false
		keer[0] += 1
		_teken(v, [PackedVector2Array([Vector2(60, 0), Vector2(30, 15), Vector2(0, 30)])], Vector2(v.size.x * 0.5, v._letter_onder().end.y + 30.0), 1.2)
		return true)
	gelijk([_klank(), t._lucht], [["stuk_ra"], 0.0], "alleen ra")
	await _weg()

# ------------------------------------------------------------------ zelf spelen

## Met alle drie de tekens. Het kind schrijft Baa, en zet er zelf een krul op: boe. Dan is er plaats voor Waaw. Schrijft het Alif, dan hupt die er weer af, en klinkt boe nog eens.
func test_vrij_spelen_met_elk_teken() -> void:
	for q: Array in [["krul", "krul_boven", "waaw", ["stuk_boe", "stuk_boe", "stuk_boeoe"]], ["istreepje", "istreepje_onder", "jaa", ["stuk_bi", "stuk_bi", "stuk_bie"]], ["streepje", "streepje_boven", "alif", ["stuk_ba", "stuk_baa"]]]:
		var r := await _verhaal_2()
		r._zet_wacht("tik", "paal")
		var zei := []
		Geluid.stem_klaar.connect(func(id: String) -> void: if id.begins_with("ar/stuk_"): zei.append(id.trim_prefix("ar/")))
		r.toeter_vrij()
		var v := _t(r).vlak
		if await _wil(r, "baa_los"): _letter(v, "baa_los", v.size * 0.5, 1.3)
		if await _wil(r, "streepje_boven"):
			gelijk([v.bord.woord, v.tekens], ["ba", ["streepje", "krul", "istreepje"]], "het kind mag kiezen")
			var k := v._letter_onder()
			_teken(v, Schrijver.romp(q[1]), Vector2(k.get_center().x, k.end.y + 26.0 if q[0] == "istreepje" else k.position.y - 26.0), 1.0)
		var lange: String = q[2]
		if await _wil(r, lange + "_eind"):
			gelijk([v.bord.klinker(0), v.bord.stand()["standen"]], [q[0], ["goud", "weg"]], "zijn eigen teken staat erop, en er is plaats voor %s" % lange)
			var hier := v.bord.position + v.bord.vlak_van(1).get_center()
			if lange != "alif":
				_letter(v, "alif_los", hier, 1.0)
				for i in 600:
					await beelden()
					if zei.size() > 1: break
				await _wil(r, lange + "_eind")
			_letter(v, lange + "_los", hier, 1.0)
		if await _wil(r, "baa_los"): gelijk([zei, v.bord], [q[3], null], "%s: en dan is het leitje weer leeg" % q[0])
		_t(r).klaar.emit()
		await beelden(4)
		gelijk(Staat.gegevens["geschreven"][q[0]].get("hoofd", 0), 1, "het teken telt")
		await _weg()

## Kent het kind het i-streepje nog niet, dan komt er lucht uit, en mag het gewoon opnieuw. En een grote Waaw over het leitje is geen krul, maar een nieuwe letter.
func test_vrij_spelen_en_iets_anders() -> void:
	var r := await _verhaal_2(["streepje", "krul"])
	r._zet_wacht("tik", "paal")
	r.toeter_vrij()
	var t := _t(r)
	var v := t.vlak
	if await _wil(r, "baa_los"): _letter(v, "baa_los", v.size * 0.5, 1.3)
	if await _wil(r, "streepje_boven"):
		t._lucht = 0.0
		var k := v._letter_onder()
		_teken(v, Schrijver.romp("istreepje_onder"), Vector2(k.get_center().x, k.end.y + 30.0), 1.0)
		for i in 600:
			await beelden()
			if t._lucht > 0.0: break
		waar(t._lucht > 0.0, "lucht")
	if await _wil(r, "streepje_boven"):
		gelijk([v.tekens, v.ook.is_empty()], [["streepje", "krul"], false], "en daarna mag alles weer")
		_letter(v, "waaw_los", v.size * Vector2(0.5, 0.55), 1.4)
		for i in 900:
			await beelden()
			if v.bord != null and v.bord.woord == "wa": break
		gelijk(v.bord.woord if v.bord != null else "niets", "wa", "Waaw, met een nieuw streepje te gaan")
	t.klaar.emit()
	await beelden(4)
	await _weg()

## Loopt het kind weg terwijl er iemand achter kruipt, of net als er een ander teken klinkt, dan houdt alles op.
func test_weg_op_elk_moment() -> void:
	for beeld in range(3, 60, 7):
		var r := await _verhaal_2()
		Hoofd.rust = false
		Engine.time_scale = 6.0
		r.toeter("baa", false, "krul")
		_t(r).vlak.bord.zet_letter(0, "goud", true)
		var uit := []
		var doe := func() -> void: uit.append(await r.toeter_lang())
		doe.call()
		await beelden(beeld)
		Engine.time_scale = 1.0
		Hoofd.rust = true
		Hoofd.nu.stop_verhaal()
		await beelden(4)
		gelijk(uit.size(), 1, "na %d beelden is het klaar" % beeld)
		ruim_op()

## En precies als er bij het vrije spel iets klaar is: de letter, zijn klinkerteken, wie erachter komt, of de volgende letter. De toeter gaat weg, of het hele scherm.
func test_weg_precies_als_er_iets_klaar_is() -> void:
	for hoe: String in ["de toeter gaat weg", "het verhaal stopt"]: for keer: int in [1, 2, 3, 4]:
		var r := await _verhaal_2()
		r.toeter_vrij()
		await beelden(2)
		var v: TekenVlak = _t(r).vlak
		var nr := [0]
		v.klaar.connect(func(_u: Dictionary) -> void:
			nr[0] += 1
			if nr[0] != keer: return
			if hoe == "de toeter gaat weg": r.toeter_weg()
			else: Hoofd.nu.stop_verhaal())
		for i in 900:
			await beelden()
			if nr[0] >= keer: break
			if is_instance_valid(v) and v._fase == "schrijft": _schrijf(v)
		if r.gestopt: for n: Node in r._boven.get_children(): n.free()
		await beelden(6)
		gelijk([nr[0], r.bordwerk()._speelt], [keer, false], "%s, na %d keer: het spelen is klaar" % [hoe, keer])
		await _weg()

## Wie er zelf achter kruipt staat al klaar: precies in de maat die hij op dit scherm krijgt. Anders hapert het net als hij van de tas springt.
func test_wie_er_achter_kruipt_staat_klaar() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		var r := await _verhaal_2(["streepje"], maat)
		LetterFiguur._gemaakt.clear()
		var bij := Control.new()
		bij.size = Vector2(maat)
		_vp.add_child(bij)
		for f: Callable in Bordwerk.vooruit(["toeter:baa:krul"]): f.call(bij)
		var klaar: Array = LetterFiguur._gemaakt.keys().filter(func(k: String) -> bool: return k.begins_with("waaw"))
		gelijk(klaar.size(), 1, "op %s staat hij klaar" % maat)
		bij.free()
		r.toeter("baa", false, "krul")
		_t(r).vlak.bord.zet_letter(0, "goud", true)
		Hoofd.rust = false
		Engine.time_scale = 6.0
		await r.toeter_lang()
		Engine.time_scale = 1.0
		Hoofd.rust = true
		gelijk(LetterFiguur._gemaakt.keys().filter(func(k: String) -> bool: return k.begins_with("waaw")), klaar, "en hij wordt niet nog eens gemaakt")
		await _weg()

## Kent het kind Kaaf, dan is een kom zonder lichtje nog altijd een Baa: hij blijft staan, en het lichtje mag erbij. Een kar zonder krul blijft een kar. Gemeten met honderd kinderhanden. (De letters
## van verhaal 4 en later kent het dan nog niet.)
const NOG_NIET := ["haa", "chaa", "faa", "marboeta", "haa_dik", "qaaf", "ajn", "hamza", "saad", "taa_dik", "jaa_kaal"]
func test_vrij_spelen_met_kaaf_erbij() -> void:
	var baa := 0
	var kar := 0
	for i in 100:
		baa += int(Schrijver.oordeel("baa_los", KinderHand.new(i * 7 + 3).teken("baa_los").slice(0, 1), Transform2D(), ["kaaf_los"], NOG_NIET)["romp"])
		kar += int(Schrijver.oordeel("baa_los", KinderHand.new(i * 7 + 4).teken("kaaf_los").slice(0, 1), Transform2D(), ["kaaf_los"], NOG_NIET).get("krul", false))
	waar(baa >= 82, "een kom is een Baa: %d van de 100 (eerst 61)" % baa)
	waar(kar >= 76, "een kar wacht op zijn krul: %d van de 100 (eerst 83)" % kar)
	var r := await _verhaal_2(["streepje", "krul", "istreepje", "rondje"])
	Staat.nu = 14
	Staat.gegevens["thuis"] = LETTERS + ["kaaf", "laam", "miem", "sien"]
	r._zet_wacht("tik", "paal")
	r.toeter_vrij()
	var v := _t(r).vlak
	if await _wil(r, "baa_los"):
		_teken(v, Schrijver.romp("baa_los"), v.size * 0.5, 1.3)
		for i in 600:
			await beelden()
			if v._romp or v._lijnen.is_empty(): break
		gelijk([v._romp, v._lijnen.size()], [true, 1], "de kom blijft staan, en wacht op zijn lichtje")
	_t(r).klaar.emit()
	await beelden(4)
	await _weg()
