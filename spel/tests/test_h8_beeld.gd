# SPDX-License-Identifier: GPL-3.0-or-later
extends H8proef
## Hoe hoofdstukje 8 in beeld komt: van dichtbij waar het om gaat, en daarna weer gewoon. Stip staat stil, de klimop valt zoals je het hoort, en de laatste gieter maakt iedereen nat.

const H8 := preload("res://verhaal/hoofdstuk8.gd")
const TELEFOON := Vector2i(360, 640)
const LANG := Vector2i(360, 780)
const TABLET := Vector2i(540, 720)

func _in_beeld(r: Regie, vak: Rect2) -> bool:
	return Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).grow(1.0).encloses(Rect2(r.wereld.op_scherm(vak.position), vak.size * r.wereld.maat()))

## Vraagt iemand iets, dan staat het groot in beeld. Tikt het kind niet, dan is het beeld even later weer gewoon, nog voor Stip iets aanwijst: dan mag het ook rondkijken.
func test_van_dichtbij() -> void:
	for q: Array in [["roepen", "punt", "ding", Rect2(163, 153, 44, 52), [LANG]], ["punt", "huisbord", "klimop", Rect2(48, 212, 33, 29), [TELEFOON, TABLET]], ["daar", "deurtje", "billen", Rect2(48, 252, 33, 41), [LANG, TABLET]],
			["koffer", "dier:noera", "ramen", Rect2(204, 211, 34, 72), [LANG, TABLET]]]:
		for maat: Vector2i in q[4]:
			var r := await _na(q[0], maat)
			if q[1] == "punt": await _tikt("uitgang:tuinhuis")
			if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": q[1]} and r.is_af(q[2]) and r._spreekt == "", "het verhaal vraagt iets, na %s" % q[2]):
				await _s(0.9)
				waar(r.wereld._zoom.z > 1.2, "%s, na %s: het beeld is dichtbij: %.2f" % [maat, q[2], r.wereld._zoom.z])
				waar(_in_beeld(r, q[3]), "%s, na %s: en daar staat het op: %s" % [maat, q[2], r.wereld.op_scherm(q[3].position)])
				await _s(7.0)
				waar(r.wereld._zoom.z == 1.0 and r._spreekt == "", "%s, na %s: en nu weer gewoon" % [maat, q[2]])
			await _eind()

## Het doek gaat open op de tuinman in zijn kruiwagen, groot en snurkend. Dan pas zie je de hele tuin, en zijn de letters aan de beurt.
func test_eerst_zie_je_wie_er_snurkt() -> void:
	for maat: Vector2i in [TELEFOON, TABLET]:
		var r := await _na("", maat)
		waar(r.wereld._zoom.x > 1.5 and _in_beeld(r, Rect2(222, 192, 46, 40)), "%s: hij ligt groot in beeld: %.2f" % [maat, r.wereld._zoom.x])
		await _wacht(func() -> bool: return r._spreekt == "roep_je_planten_wakker", "roep je planten maar wakker")
		gelijk(r.wereld._zoom.z, 1.0, "%s: en nu de hele tuin" % maat)
		await _eind()

## Wie weg was en terugkomt staat meteen weer waar het stond, en ziet waar het verhaal op wacht: groot in beeld, en niemand staat ervoor.
func test_terug_in_het_spel() -> void:
	for q: Array in [["billen", "deurtje", Rect2(48, 252, 33, 41), Vector2(31, 321)], ["ramen", "dier:noera", Rect2(204, 211, 34, 72), Vector2(31, 321)], ["noeraa", "yarabord", Rect2(204, 211, 34, 72), Vector2(31, 321)]]:
		var r := await _na(q[0], LANG)
		waar(r.wereld._zoom.x > 1.2 and _in_beeld(r, q[2]), "na %s is het beeld meteen dichtbij: %.2f" % [q[0], r.wereld._zoom.x])
		waar(r.wereld.dier("speler").voet().distance_to(q[3]) < 3.0, "na %s sta je op je plek: %s" % [q[0], r.wereld.dier("speler").voet()])
		await _wacht_op(q[1])
		await _eind()

## Het toestel draait terwijl het beeld dichtbij is: dan staat hetzelfde er weer op.
func test_draaien_van_dichtbij() -> void:
	var r := await _na("daar", TABLET)
	if await _wacht_op("deurtje") and await _uitgepraat():
		await _s(0.6)
		_vp.size = Vector2i(480, 640)
		await _s(1.2)
		waar(r.wereld._zoom.z > 1.2 and _in_beeld(r, Rect2(48, 252, 33, 41)), "wie er vastzit is nog in beeld: %s" % r.wereld.op_scherm(Vector2(48, 252)))
	await _eind()

## Van de koffer tot het natte huis blijft Stip staan waar ze staat. (Ze stond te dicht bij de tuinman: dan schoof de wereld haar op, stuurde het verhaal haar terug, en rende ze vier keer langs iedereen.)
func test_stip_blijft_staan() -> void:
	for maat: Vector2i in [TELEFOON, TABLET]:
		_met_microfoon("goed")
		var r := await _na("koffer", maat)
		var loopt := [false, 0]
		await _tot("klaar", "", func(_r: Regie) -> void:
			var m: Node2D = r.wereld.dier("maatje") if r.op_plek() else null
			if m == null: return
			if m.loopt() and not loopt[0]: loopt[1] += 1
			loopt[0] = m.loopt())
		waar(loopt[1] <= 1, "%s: ze loopt een keer naar haar plek, en niet %d keer" % [maat, loopt[1]])
		await _eind()

## De klimop ploft neer als je dat hoort. In het geluid is dat ruim een tel na het begin, en zo lang is er ook te zien dat hij zakt.
func test_de_klimop_valt_zoals_je_het_hoort() -> void:
	var r := await _na("punt", LANG)
	var toen := {}
	var hoor := func(naam: String, _db: float) -> void:
		if not toen.has(naam): toen[naam] = tijd
		if naam == "roets": _vaart(1.0)                      # nu komt het erop aan
		elif naam == "plof": _vaart(SNEL)
	Geluid.begint.connect(hoor)
	var standen: Array[String] = []
	await _tot("fluistert", "", func(_r: Regie) -> void:
		var nu := _beeld_van(r, "klimop")
		if standen.is_empty() or standen[-1] != nu: standen.append(nu)
		if nu == "" and not toen.has("weg"): toen["weg"] = tijd)
	Geluid.begint.disconnect(hoor)
	waar(toen.has("klimop_valt") and toen.get("weg", 0.0) - toen.get("klimop_valt", 0.0) > 1.0 and toen.get("weg", 0.0) - toen.get("klimop_valt", 0.0) < 1.6, "hij is weg als je de plof hoort: %s" % [toen])
	gelijk(standen.filter(func(s: String) -> bool: return s.contains("valt")), ["klimop#valt0", "klimop#valt1", "klimop#valt2"], "en je ziet hem zakken: %s" % [standen])
	await _eind()

## «Ik gaf zijn bord water. Toen was het leeg.» Dan staat er ook niets op, en pas als het ding fluistert weet het weer welke letters er hoorden.
func test_het_bord_is_leeg() -> void:
	var r := await _na("punt")
	if await _wacht(func() -> bool: return r._spreekt == "tuinman_zijn_bord_water", "toen was het leeg"):
		waar(not is_instance_valid(r._opschriften.get("huis")), "er staat niets op zijn bord")
		waar(is_instance_valid(r._opschriften.get("brievenbus")), "op de borden van de paal wel")
		gelijk(["noera", "yara"].filter(func(wie: String) -> bool: return r.praten.laatste.has(wie)), [], "en wie nu op Noera of Yara tikt hoort niet of het een berg is")
		await _tikt("huisbord")
		await _wacht(func() -> bool: return r._spreekt.begins_with("fluister:daar"), "het ding fluistert")
		await _s(0.2)
		waar(is_instance_valid(r._opschriften.get("huis")) and r._opschriften["huis"].standen.all(func(s: String) -> bool: return s == "dof"), "nu staan ze er, en ze slapen nog")
	await _eind()

## En mijn naam? Een tik op Yara of op haar bordje, en de letter die nog slaapt bromt. Wie alleen toekijkt mist het niet.
func test_het_bordje_van_yara() -> void:
	for kijkt in [false, true]:
		var r := await _na("noeraa")
		var bromt := [false]
		if await _wacht_op("yarabord"):
			if not kijkt:
				await _uitgepraat()
				await _s(0.8)
				_tik(r.wereld.op_scherm(Vector2(222, 272)))      # midden op haar gezicht, in het raam
			await _wacht(func() -> bool:
				bromt[0] = bromt[0] or is_instance_valid(r._opschriften.get("yara")) and r._opschriften["yara"]._bromt > 0.0
				return r._spreekt == "jouw_eerste_letter_slaapt", "jouw eerste letter slaapt nog")
			waar(bromt[0], "de letter bromt (%s)" % ("vanzelf" if kijkt else "na een tik"))
			gelijk("hint_tik_op_de_blauwe_strik" in zinnen, kijkt, "Stip helpt alleen wie niets doet")
		await _eind()

## De laatste gieter: dikke druppels over het hele dak, en als het geluid klinkt is het huis nat, is Yara weggedoken, en druipt iedereen. Even later zit ze er weer.
func test_iedereen_nat() -> void:
	for maat: Vector2i in [LANG, TABLET]:
		var r := await _na("yara", maat)
		var toen := {}
		var hoor := func(naam: String, _db: float) -> void: if naam == "splasj": toen[naam] = true
		Geluid.begint.connect(hoor)
		var yara := func() -> Kijkgat.Stuk:
			for n: Node in r.wereld.toneel().get_children(): if n is Kijkgat.Stuk and n.naam.begins_with("yara/raam"): return n
			return null
		if await _wacht(func() -> bool: return toen.has("splasj"), "splasj"):
			waar(not yara.call().visible, "%s: Yara is weggedoken" % maat)
			await _s(0.3)
			gelijk(_beeld_van(r, "huis"), "huis#nat", "%s: het huis is nat" % maat)
			gelijk(["speler", "maatje", "noera", "tuinman"].filter(func(wie: String) -> bool: return not r.wereld.dier(wie).has_node("druipt")), [], "%s: en iedereen druipt" % maat)
			gelijk(r.wereld._zoom.z, 1.0, "%s: je ziet het hele huis" % maat)
			await _s(1.0)
			waar(yara.call().visible, "%s: en daar is Yara weer" % maat)
		Geluid.begint.disconnect(hoor)
		await _eind()

## Wie de tuinman port terwijl hij slaapt: plop, zijn bel is weg, en hij snurkt gewoon door. Even later groeit er een nieuwe.
func test_het_kind_port_de_tuinman() -> void:
	_met_microfoon("stil")
	var r := await _na("", TELEFOON)
	var bel: Node2D = null
	for n: Node in r.wereld.toneel().get_children(): if n is H8.Snurkbel: bel = n
	if bel != null and await _wacht(func() -> bool: return r._spreekt == "roep_je_planten_wakker", "de hele tuin is te zien"):
		await _s(0.8)
		_tik_op("kruiwagen")
		await _wacht(func() -> bool: return not bel.visible, "plop")
		gelijk(_platen(r), ["tuinman/kruiwagen"], "hij slaapt gewoon door")
		await _wacht(func() -> bool: return bel.visible, "en daar is de volgende bel")
	else: fout("er is geen bel")
	await _eind()

## «Waar is onze koffer?» Hij hupt in je tas, en een tik daarop is net zo goed als een tik op Noera.
func test_de_koffer_in_de_tas() -> void:
	_met_microfoon("goed")
	var r := await _na("punt")                               # van voor de klimop valt: zo speelt een kind het ook
	if await _tot("koffer", "tik") and await _uitgepraat():
		_vaart(1.0)                                          # een hupje duurt maar drie tiende tel
		var vak := r.paneel.vakje("tas/koffer")
		waar(vak != null and await _wacht(func() -> bool: return vak.groei > 1.1, "hij hupt"), "de koffer zit in je tas, en hupt")
		_vaart(SNEL)
		_tik_op("tas:koffer")
		await _wacht(func() -> bool: return r.is_af("koffer"), "de koffer is open")
		gelijk(["koffer" in Staat.tas, _beeld_van(r, "koffer")], [false, "koffer"], "hij is uit je tas, en staat bij het huis")
	await _eind()

## Tikt het kind overal terwijl de tuinman naar het deurtje loopt en vast komt te zitten, dan staat er toch niemand voor als Stip vraagt om te trekken. En wie uit de tuin terugkomt loopt eerst
## voor zijn billen, en gaat dan opzij.
func test_niemand_staat_voor_wie_er_vastzit() -> void:
	var vrij := func(r: Regie) -> bool: return ["speler", "maatje"].all(func(id: String) -> bool: return absf(r.wereld.dier(id).voet().x - 64.0) > 28.0)
	var r := await _na("daar", LANG)
	var straks := [0.0]
	await _wacht(func() -> bool:
		if tijd > straks[0] and r._stap == "billen" and r._spreekt != "trek_hem_los":
			straks[0] = tijd + 0.7
			_tik(r.wereld.op_scherm(Vector2(66, 322)))      # het gras voor het deurtje
		return r._wacht == {"soort": "tik", "wat": "deurtje"}, "trek hem maar los")
	waar(vrij.call(r), "wie tikte staat weer ernaast: %s en %s" % [r.wereld.dier("speler").voet(), r.wereld.dier("maatje").voet()])
	await _eind()
	r = await _na("billen", LANG)
	if await _wacht_op("deurtje"):
		await _wacht(func() -> bool: return r.wereld._zoom.x == 1.0 and r._spreekt == "", "het hele huis is weer te zien, met het paadje")
		_tik_op("uitgang:tuin")
		await _wacht(func() -> bool: return r.reis.plek == "tuin" and not h._wisselt, "naar de tuin")
		await _s(1.0)
		_tik_op("uitgang:tuinhuis")
		await _wacht(func() -> bool: return r.reis.plek == "tuinhuis" and not h._wisselt, "en terug")
		await _wacht(func() -> bool: return _staat_stil(r) and vrij.call(r), "wie uit de tuin komt gaat opzij: %s" % r.wereld.dier("speler").voet())
	await _eind()

## Het ding fluistert met zijn deurtje, waar het kind ook op tikt: van het hele huis zie je naast de ballon alleen een stuk dak.
func test_het_deurtje_fluistert() -> void:
	var r := await _na("klimop")
	await _tikt("huisbord")
	if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and r._spreekt == "", "het kind schrijft"):
		for d: String in ["huis", "huisbord", "luiken"]:
			r.praten.fluister_weer(d)
			await _wacht(func() -> bool: return r._spreekt != "", "het fluistert nog eens")
			gelijk(r._spreekt, "fluister:daar:deurtje", "een tik op " + d)
			await _uitgepraat()
	await _eind()
