# SPDX-License-Identifier: GPL-3.0-or-later
extends H9proef
## Wat er in hoofdstukje 9 te zien is, op vier schermen: de pet achter het muurtje, de letters die het kind roept, en Yara met haar jojo's. Er staat niets voor, en er valt niets buiten beeld.

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
const MAG := 0.17                      ## zoveel van een dier mag er achter de grote letter zitten: een voet. Op een telefoon van jou en Stip nog minder

func _beeld_van(r: Regie) -> Rect2: return Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y)
func _op_scherm(r: Regie, v: Rect2) -> Rect2: return Rect2(r.wereld.op_scherm(v.position), Vector2.ZERO).expand(r.wereld.op_scherm(v.end))

func test_de_pet_is_te_zien() -> void:
	for maat in MATEN:
		var r := await _na("nat", maat)
		await _wacht(func() -> bool: return r._wacht["wat"] == "muurtje", "daar wipt een pet")
		await _s(1.0)
		var pet: Kijkgat.Stuk = _losse(r, "nabil/pet")[0]
		var vak := Rect2(pet.position - Vector2(16, 13), Vector2(33, 14))
		waar(_beeld_van(r).encloses(_op_scherm(r, vak)), "%s: de pet is in beeld: %s" % [maat, _op_scherm(r, vak)])
		for id: String in r.wereld.dieren(): waar(not r.wereld.dier(id).vlak().intersects(vak), "%s: %s staat niet voor de pet" % [maat, id])
		waar(pet.z_index < r.wereld.ding("huis")["s"].z_index and pet.z_index < r.wereld.ding("muurtje")["s"].z_index, "%s: hij loopt achter het huis en het muurtje langs" % maat)
		var knop: Rect2 = r.wereld.vlakken()["ding:muurtje"]
		waar(knop.size.x >= 48.0 and knop.size.y >= 48.0, "%s: groot genoeg voor een vinger: %s" % [maat, knop.size])
		await _eind()

## Het kind roept Baa, Raa en Daal. De grote letter is helemaal te zien, onder ieders voeten, met de twee borden erboven.
func test_de_letters_om_te_roepen() -> void:
	for maat in MATEN:
		_oor = Oor.get_script()
		Oor.set_script(load("res://tests/kind_oor.gd"))
		var r := await _na("nabil", maat)
		var kijk := Letterproef.new()
		for l: String in ["baa", "raa", "daal"]:
			Oor.antwoorden = []
			Oor.daarna = "wacht"
			if not await _wacht(func() -> bool: return r._wacht["soort"] == "roep" and r.roep._groot == l and is_instance_valid(r.figuur) and r.figuur.visible, "%s: %s groot in beeld" % [maat, l]): break
			await _s(1.6)
			for id: String in r.wereld.dieren():
				var deel := kijk._achter_de_letter(r, id)
				waar(deel <= (0.1 if id in ["speler", "maatje"] and maat.x < 480 else MAG), "%s, %s: %d%% van %s zit achter de letter" % [maat, l, deel * 100, id])
			var om := Rect2(r.wereld.op_scherm(r.figuur.position) + r.figuur.vlak().position, r.figuur.vlak().size)
			var plek := Rect2(0.0, 0.0, r.wereld.size.x, minf(r.paneel.position.y, r.wereld.op_scherm(Vector2(0, 360)).y))
			waar(plek.grow(1.0).encloses(om), "%s: %s is helemaal te zien: %s in %s" % [maat, l, om, plek])
			for b: String in ["wegwijzer", "brievenbus"]: waar(_beeld_van(r).has_point(r.wereld.op_scherm(r._opschriften[b].position) - Vector2(0, 8)), "%s: het bord van de %s is te zien" % [maat, b])
			Oor.daarna = "goed"
			var straks := [0.0]
			await _wacht(func() -> bool:
				if tijd > straks[0]:
					straks[0] = tijd + 2.0
					Oor.stop()
				Oor.antwoorden.clear()
				return r.roep._groot != l, "hij wordt geroepen")
		await _eind()

## De jojo's vielen in de plas. Yasmin zwemt ermee rond: ze is helemaal te zien, met de jojo's, en er staat niemand voor.
func test_de_jojos_zijn_te_zien() -> void:
	for maat in MATEN:
		var r := await _na("wekken", maat)
		await _wacht(func() -> bool: return r._wacht["wat"] == "yasmin", "het verhaal wacht op Yasmin")
		await _s(1.0)
		var jojos: Rect2 = r.wereld.vlak_van("yasmin")
		waar(_beeld_van(r).encloses(_op_scherm(r, jojos)), "%s: ze zijn in beeld" % maat)
		for id: String in ["noera", "nabil", "speler", "maatje"]: waar(r.wereld.dier(id).z_index < r.wereld.ding("yasmin")["s"].z_index or _erop(r, id, jojos) == 0, "%s: %s zit er niet voor" % [maat, id])
		waar(_beeld_van(r).encloses(_op_scherm(r, r.wereld.dier("yara").vlak())), "%s: en Yara zelf ook, helemaal" % maat)
		await _eind()

## Staat het bankje er, dan gaat Nabil opzij: er vlak voor langs, en niet erachter.
func test_nabil_loopt_voor_het_bankje_langs() -> void:
	var r := await _na("post")
	if await _tikt("dier:yara") and await _wacht(func() -> bool: return r.wereld.dier("nabil") != null and r.wereld.dier("nabil").plaat == "nabil@pakje", "het bankje glijdt van zijn rug"):
		_vaart(2.0)
		var hoogst := [INF]
		await _wacht(func() -> bool:
			var n: Node2D = r.wereld.dier("nabil")
			if n != null: hoogst[0] = minf(hoogst[0], n.voet().y)
			return n != null and n.voxel.distance_to(r.wereld.staplek("nabil_naast")) < 0.6, "hij staat naast jullie")
		_vaart(SNEL)
		waar(hoogst[0] > r.wereld.ding_px("bankje").y, "zijn voeten bleven voor het bankje: hoogstens op rij %.0f, en het bankje staat op %.0f" % [hoogst[0], r.wereld.ding_px("bankje").y])
	await _eind()

## De grote eend is weg zodra Jaa loskomt: haar jojo's zijn dan zijn lichtjes.
func test_de_grote_eend_gaat_weg() -> void:
	_met_microfoon("goed")
	var r := await _na("wekken")
	if await _tikt("yasmin") and await _wacht(func() -> bool: return not _losse(r, "yasmin/groot").is_empty(), "Yasmin van dichtbij"):
		await _wacht(func() -> bool: return r._spreekt == "yara_hoe_heet_jij", "Hoe heet jij?")
		gelijk(_losse(r, "yasmin/groot").size(), 0, "de grote eend is weg")
		waar(r.figuur != null and r.figuur.letter == "jaa" and r.figuur.lichtjes, "en Jaa is er, met zijn lichtjes")
	await _eind()

## Zoveel van dit vak (kunstpixels, om de twee) zit er achter dit dier.
func _erop(r: Regie, id: String, vak: Rect2) -> int:
	var n := 0
	for x in range(int(vak.position.x), int(vak.end.x), 2): for y in range(int(vak.position.y), int(vak.end.y), 2): n += int(Stipproef._dicht(r.wereld.dier(id).lijf(), r.wereld.toneel().get_global_transform() * Vector2(x + 0.5, y + 0.5)))
	return n

## Waar het verhaal ook wacht: er staat niemand voor een bord.
func test_niemand_voor_een_bord() -> void:
	for stuk: String in ["nat", "post", "wekken", "wijzer", "pakje", "kaartje"]:
		var r := await _na(stuk)
		await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "het verhaal wacht na %s" % stuk)
		await _s(1.0)
		for b: String in ["huis", "noera", "yara", "wegwijzer", "brievenbus"]:
			var q: Dictionary = r.kade["borden"][b]
			var vak := Rect2(q["midden"][0] - q["breed"] * 0.5, q["midden"][1] - q["hoog"] * 0.5, q["breed"], q["hoog"])
			for id: String in r.wereld.dieren(): if r.wereld.dier(id).vlak().intersects(vak): gelijk(_erop(r, id, vak), 0, "na %s staat %s voor het bord %s" % [stuk, id, b])
		await _eind()

## Er valt een druppel van het dak op de neus van Stip: ze kijkt dan naar ons, en NEUS is waar hij op haar plaatje zit.
func test_de_druppel_valt_op_haar_neus() -> void:
	var r := await _na("")
	var toen: Array = []
	var hoor := func(naam: String, _db: float) -> void: if naam.begins_with("druppel") and toen.is_empty(): toen.append(r.wereld.dier("maatje").kant())
	Geluid.begint.connect(hoor)
	await _wacht(func() -> bool: return not toen.is_empty(), "er valt een druppel")
	Geluid.begint.disconnect(hoor)
	waar(toen in [[0], [3]], "ze kijkt naar ons: kant %s" % [toen])
	var q := Platen.dier("stip", "kijk", 0)
	var hier := Vector2i((load("res://verhaal/hoofdstuk9.gd").NEUS - q.schuif).floor())
	gelijk(Stipproef._beeld_van(q.tex).get_pixelv(hier).to_html(false), "c9707a", "en daar zit haar neus")
	await _eind()

const SCRIPT := preload("res://verhaal/hoofdstuk9.gd")

## Yasmin begint klein, waar ze zwemt, en vult dan het beeld. Daarna hangt Jaa in de lucht, helemaal in beeld, en op een telefoon liggen zijn lichtjes voor geen bord.
func test_ze_groeit_uit_de_plas() -> void:
	for maat in MATEN:
		_met_microfoon("goed")
		var r := await _na("wekken", maat)
		if await _tikt("yasmin") and await _wacht(func() -> bool: return not _losse(r, "yasmin/groot").is_empty(), "%s: Yasmin van dichtbij" % maat):
			var eend: Kijkgat.Stuk = _losse(r, "yasmin/groot")[0]
			waar(eend.scale.x < 0.6 and eend.position.distance_to(SCRIPT.YASMIN) < 60.0, "%s: ze begint klein, in de plas: %.2f keer, %.0f ver" % [maat, eend.scale.x, eend.position.distance_to(SCRIPT.YASMIN)])
			await _wacht(func() -> bool: return is_instance_valid(eend) and eend.scale.x == 1.0, "%s: en wordt groot" % maat)
			await _wacht(func() -> bool: return r._spreekt == "yara_hoe_heet_jij", "%s: Hoe heet jij?" % maat)
			await _s(0.8)
			var om := Rect2(r.wereld.op_scherm(r.figuur.position) + r.figuur.ruimte().position, r.figuur.ruimte().size)
			waar(_beeld_van(r).grow(2.0).encloses(om), "%s: Jaa is helemaal te zien: %s in %s" % [maat, om, _beeld_van(r)])
			if maat.x < 480: for b: String in ["huis", "noera", "yara"]: waar(not om.has_point(r.wereld.op_scherm(r._opschriften[b].position)), "%s: en hij hangt niet voor het bord %s" % [maat, b])
		await _eind()

## Het pakje landt waar het daarna staat, tussen de zusjes in. En ook de lantaarn die eruit komt staat voor niemands kop.
func test_de_lantaarn_staat_voor_niemands_kop() -> void:
	for maat in MATEN:
		var r := await _na("kaartje", maat)
		if not await _wacht(func() -> bool: return r._wacht["wat"] == "cadeau", "%s: het verhaal wacht op het pakje" % maat): continue
		await _s(1.0)
		waar(r.wereld.vlak_van("cadeau").get_center().distance_to(SCRIPT.SCHOOT) < 2.0, "%s: het verspringt niet als het landt: %s en %s" % [maat, r.wereld.vlak_van("cadeau").get_center(), SCRIPT.SCHOOT])
		var knop: Rect2 = r.wereld.vlakken()["ding:cadeau"].intersection(_beeld_van(r))
		waar(knop.size.x >= 48.0 and knop.size.y >= 48.0, "%s: groot genoeg voor een vinger: %s" % [maat, knop.size])
		var kaartje: Node2D = r.wereld.toneel().get_node_or_null("kaartje")
		waar(kaartje != null and r.wereld.vlak_van("cadeau").has_point(kaartje.position), "%s: er hangt een kaartje aan" % maat)
		if await _tikt("cadeau") and await _wacht(func() -> bool: return r._spreekt == "noera_een_lantaarn", "%s: Een lantaarn!" % maat):
			var lamp := Rect2(r.wereld.ding_px("cadeau") + Vector2(-10, -44), Vector2(20, 26))
			for id: String in ["noera", "yara", "nabil"]:
				var v: Rect2 = r.wereld.dier(id).vlak()
				var kop := Rect2(v.position, Vector2(v.size.x, v.size.y * 0.55)).grow(-3.0)
				waar(kop.intersection(lamp).get_area() <= 40.0, "%s: hij staat voor de kop van %s: %s en %s" % [maat, id, kop, lamp])
			waar(r.wereld.toneel().get_node_or_null("kaartje") == null, "%s: en het kaartje is met het papier weg" % maat)
		await _eind()

## Loopt het kind weg terwijl het mag roepen (het tikt ergens op), dan loop je daarna ook weer terug naar de paal. Daar staat de grote letter niet voor je.
func test_bij_het_roepen_terug_naar_de_paal() -> void:
	_oor = Oor.get_script()
	Oor.set_script(load("res://tests/kind_oor.gd"))
	Oor.antwoorden = []
	Oor.daarna = "wacht"
	var r := await _na("nabil")
	if await _wacht(func() -> bool: return r._wacht["soort"] == "roep" and is_instance_valid(r.figuur), "het kind mag roepen"):
		var hier := Platen.van_plek(r.wereld.plek, SCRIPT.BIJ_DE_PAAL["speler"])
		await _wacht(func() -> bool: return r.wereld.dier("speler").voxel.distance_to(hier) < 1.5 and not r.wereld.dier("speler").loopt(), "jij staat bij de paal")
		r.wereld.loop("speler", Platen.van_plek(r.wereld.plek, Vector2(112, 330)))
		await _wacht(func() -> bool: return r.wereld.dier("speler").voxel.distance_to(hier) > 4.0, "je loopt weg")
		await _wacht(func() -> bool: return r.wereld.dier("speler").voxel.distance_to(hier) < 1.5 and not r.wereld.dier("speler").loopt(), "en weer terug")
		waar(r._wacht["soort"] == "roep", "en het verhaal wacht nog gewoon tot je roept")
	await _eind()

## Zo'n deel (0 tot 1) van zijn ogen zit er achter het grote bord, achter Stip op haar plank, of achter die plank zelf.
func _achter_het_bord(r: Regie, id: String) -> float:
	var d: Node2D = r.wereld.dier(id)
	var ogen := Stipproef._ogen(d)
	var hout := Rect2(r.plank.position - Vector2(r.plank.breed * 0.5, 0.0), Vector2(r.plank.breed, 7.0 * PixelVak.PX))
	return ogen.filter(func(o: Vector2) -> bool:
		var p: Vector2 = d.lijf().get_global_transform() * (d.lijf().offset + o + Vector2(0.5, 0.5))
		return r.bord.get_global_rect().has_point(p) or hout.has_point(p) or Stipproef._voor_de_plank(r.stip, p)).size() / maxf(1.0, ogen.size())

## Komt er een bord groot in beeld, dan zie je er de gezichten nog onder. Ook dat van wie er praat.
func test_de_gezichten_onder_het_grote_bord() -> void:
	for maat in MATEN:
		for q: Array in [["kaartje", "cadeau", "noer"], ["jaa", "", "jad"], ["bus", "", "wajaaraa"]]:
			_met_microfoon("goed")
			var r := await _na(q[0], maat)
			if q[1] != "": await _tikt(q[1])
			if await _wacht(func() -> bool: return is_instance_valid(r.bord) and r.bord != null and r.bord.woord == q[2] and not r._klein, "%s: het bord %s" % [maat, q[2]]):
				await _s(0.8)
				if is_instance_valid(r.bord) and r.bord != null: for id: String in ["noera", "yara", "nabil"]: waar(_achter_het_bord(r, id) <= 0.15, "%s: %d%% van de ogen van %s zit achter iets, bij het bord %s" % [maat, _achter_het_bord(r, id) * 100, id, q[2]])
			await _eind()

## Schuift het beeld van het ene naar het andere, dan ligt de onderste rij nooit ineens een stuk hoger of lager: dan zie je even een kale strook gras.
func test_het_beeld_schiet_niet_door() -> void:
	for maat in [Vector2i(390, 844), Vector2i(768, 1024)]:
		_met_microfoon("goed")
		var r := await _na("bus", maat)
		var ver := [0.0, 0.0]
		if await _wacht(func() -> bool: return r._spreekt == "nabil_klopt_precies" and r.wereld._zoom.z > 1.0 and r.wereld.staat_stil(), "%s: Klopt precies" % maat):
			_vaart(1.5)
			await _wacht(func() -> bool:
				var rij: float = r.wereld.van_scherm(Vector2(0.0, r.paneel.position.y)).y
				ver[0] = minf(ver[0], rij - 326.0)
				ver[1] = maxf(ver[1], rij - 334.0)
				return r._spreekt == "" and r._wacht["wat"] == "cadeau", "%s: Maak jij het open?" % maat)
			_vaart(SNEL)
			waar(ver[0] > -3.0 and ver[1] < 3.0, "%s: de onderste rij blijft tussen 326 en 334: hoogstens %.1f erboven en %.1f eronder" % [maat, -ver[0], ver[1]])
		await _eind()

## Wijst Stip aan waar het kind op mag tikken, dan staat ze er niet voor, en voor niemands ogen. En zelf is ze ook te zien, niet achter het karretje.
func test_stip_wijst_en_staat_er_niet_voor() -> void:
	for q: Array in [["post", "dier:yara"], ["wekken", "yasmin"], ["wijzer", "dier:yara"], ["kaartje", "cadeau"]]:
		var r := await _na(q[0])
		await _wacht(func() -> bool: return r._wacht["wat"] == q[1], "na %s wacht het verhaal op %s" % q)
		await _s(1.0)
		r._wijs_aan(q[1])
		await _wacht(func() -> bool: return r.wereld.dier("maatje").loopt(), "na %s: ze loopt erheen" % q[0])
		await _wacht(func() -> bool: return not r.wereld.dier("maatje").loopt(), "na %s: ze is er" % q[0])
		await _s(0.3)
		var m: Node2D = r.wereld.dier("maatje")
		for id: String in ["noera", "yara", "nabil", "speler"]:
			var d: Node2D = r.wereld.dier(id)
			var ogen := Stipproef._ogen(d)
			var weg := ogen.filter(func(o: Vector2) -> bool: return Stipproef._dicht(m.lijf(), d.lijf().get_global_transform() * (d.lijf().offset + o + Vector2(0.5, 0.5)))).size()
			waar(weg <= ogen.size() * 0.1, "na %s: Stip staat voor de ogen van %s (%d van %d)" % [q[0], id, weg, ogen.size()])
		var doel: Rect2 = r.wereld.dier("yara").vlak() if q[1] == "dier:yara" else r.wereld.vlak_van(q[1])
		waar(m.vlak().intersection(doel).get_area() < doel.get_area() * 0.35, "na %s: ze staat niet voor %s" % q)
		waar(m.voet().x < 200.0, "na %s: ze staat vrij, op %s" % [q[0], m.voet()])
		await _eind()

## Gaat het pakje open, dan spatten er sterretjes. Er komt er nooit een op of vlak boven de Raa op het leitje: die leek dan even een andere letter.
func test_geen_sterretje_bij_de_raa() -> void:
	var r := await _na("kaartje")
	if await _wacht(func() -> bool: return r._wacht["wat"] == "cadeau", "het verhaal wacht op het pakje"):
		await _uitgepraat()
		await _s(0.8)
		var q: Dictionary = r.kade["borden"]["leitje"]
		var vak := Rect2(q["midden"][0] - q["breed"] * 0.5, q["midden"][1] - q["hoog"] * 0.5, q["breed"], q["hoog"]).grow(1.0)
		var raak := [0, 0]
		var sterren := func() -> Array: return r.wereld.deeltjes()._lijst.filter(func(d: Dictionary) -> bool: return d["s"] == r.wereld.deeltjes().SOORT["ster"] and d["t"] > 0.0)
		var kijk := func() -> void: for d: Dictionary in sterren.call():
			raak[0] += 1
			raak[1] += int(vak.has_point(d["p"]))
		_vaart(1.0)
		_tik_op("cadeau")
		for q_: Array in [[true, "er komen sterretjes"], [false, "en ze zijn weer weg"]]:
			await _wacht(func() -> bool:
				kijk.call()
				return sterren.call().is_empty() != q_[0], q_[1])
		_vaart(SNEL)
		waar(raak[0] > 0, "er waren sterretjes")
		gelijk(raak[1], 0, "en geen een bij de Raa")
	await _eind()

## Leest het kind wat er op de brievenbus staat, dan hangt de rode bus net onder het grote bord. En is het woord gelezen, dan klapt zijn klep.
func test_de_bus_hangt_onder_het_bord() -> void:
	for maat in MATEN:
		var zag := []
		_met_microfoon("goed", func() -> void:
			var r: Regie = h.regie
			if r._wacht["wat"] == "baried": zag.append([_op_scherm(r, Rect2(6, 257, 28, 8)), r.bord.get_global_rect(), r.paneel.position.y]))
		var r := await _na("toeter", maat)
		var klapt := [false]
		await _tot("pakje", "", func(r_: Regie) -> void: klapt[0] = klapt[0] or r_.is_af("toeter") and not r_.is_af("baried") and r_.wereld.ding("brievenbus")["naam"] == "brievenbus#klap")
		gelijk(zag.size(), 1, "%s: het kind mag lezen" % maat)
		if zag.size() == 1: waar(zag[0][0].position.y > zag[0][1].end.y - 4.0 and zag[0][0].end.y < zag[0][2], "%s: de bus is te zien, onder het bord: %s, het bord tot %.0f, de balk op %.0f" % [maat, zag[0][0], zag[0][1].end.y, zag[0][2]])
		waar(klapt[0], "%s: en hij klapt" % maat)
		await _eind()
