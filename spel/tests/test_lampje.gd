# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## Het lampje van verhaal 7 (kern/regie/lampje.gd, ui/lampvlak.gd): welke ruitjes schijnen, waar het liedje ophoudt, en dat de les altijd verdergaat. In echte tijd: test_lampje_echt.gd.

const Dikke := preload("res://tests/nep/dikke.gd")

func _bij_de_trap(maat := Vector2i(360, 640), dikke := 0) -> Regie:
	var h := await hoofd(maat)
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 31
	Staat.begin_van(31)
	Dikke.thuis(dikke)
	Lampje._wijsje.clear()
	await r.begin("grotetrap", {"staplek": "speler"})
	_gezegd.clear()
	return r

func _start(f: Callable) -> Array:
	var uit := [null, false]
	var loop := func() -> void:
		uit[0] = await f.call()
		uit[1] = true
	loop.call()
	return uit

func _vlak(r: Regie) -> LampVlak: return r._zee_("lampje").vlak

## Alle achtentwintig, elk een keer; de laatste vier zijn de dikke. En elke letter heeft een toon en een tekening.
func test_de_rij() -> void:
	gelijk(LampVlak.RIJ.size(), 28, "achtentwintig ruitjes")
	for l: String in LampVlak.RIJ:
		gelijk(LampVlak.RIJ.count(l), 1, l + " een keer")
		waar(Geluid.bestaat("letter_" + l), l + " heeft een toon")
		waar(ResourceLoader.exists("res://stem/ar/naam_%s.ogg" % l), l + " heeft een naam")
		waar(Schrijver.bron().has(l + "_los"), l + " is getekend")
	gelijk(LampVlak.RIJ.slice(24), ["saad", "taa_dik", "dhaa_dik", "daad"], "de vier dikke achteraan")
	Staat.begin_van(31)
	for l: String in Staat.gegevens["thuis"]: waar(l in LampVlak.RIJ, l + " heeft een ruitje")

## Een kind dat niets doet: het lampje speelt zichzelf, tot net voor het eind, en het verhaal gaat verder. Op elke maat past alles.
func test_de_les_gaat_vanzelf() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		var r := await _bij_de_trap(maat)
		var af := _start(r.lampje.bind({"blijft": true}))
		await _tot(func() -> bool: return is_instance_valid(_vlak(r)), "het lampje")
		var v := _vlak(r)
		var langs: Array = []
		v.schijnt.connect(func(l: String, _nr: int) -> void: langs.append(l))
		waar(r.wachten._leeft(), "het spelletje zegt dat het bezig is")
		waar(Rect2(Vector2.ZERO, Vector2(r.wereld.size.x, r.paneel.position.y + 1.0)).encloses(v.get_global_rect()), "%s: boven de balk" % maat)
		waar(v.vlak_ruit(0).size.x >= 48.0 and v.vlak_ruit(0).size.y >= 48.0, "een ruitje is groot genoeg voor een vinger")
		waar(v.licht_plek().y - v.licht_straal() >= -1.0 and v.licht_plek().y + v.licht_straal() <= v.top() + 12.0, "%s: het licht valt boven het wiel" % maat)
		gelijk(r.wereld.dier("maatje").visible, false, "Stip zit nu op het wiel")
		await _tot(func() -> bool: return af[1], "klaar")
		gelijk([af[0], r._wacht["soort"], langs], [true, "", LampVlak.RIJ.slice(0, 24)], "het hele liedje, op de laatste vier na")
		r.lampje_weg()
		gelijk([r.groot, r.wereld.dier("maatje").visible], [null, true], "weg, en Stip is er weer")
		await _weg()

## Elke letter die thuiskomt maakt het liedje een toon langer.
func test_een_toon_langer() -> void:
	for n in 5:
		var r := await _bij_de_trap(Vector2i(360, 640), n)
		var v := LampVlak.new()
		v.size = Vector2(360, 430)
		r._boven.add_child(v)
		v.zet(Staat.gegevens["thuis"])
		var langs: Array = []
		var heel := [null]
		v.schijnt.connect(func(l: String, _nr: int) -> void: langs.append(l))
		v.af.connect(func(h: bool) -> void: heel[0] = h)
		v.speel_alles()
		await _tot(func() -> bool: return heel[0] != null, "uit")
		gelijk([langs.size(), heel[0], v.vol], [24 + n, n == 4, n == 4], "%d dikke letters thuis" % n)
		await _weg()

## Een ruitje dicht en weer open. Wat dicht is klinkt niet, ook de volgende keer niet, tot het hoofdstukje uit is. In een donker ruitje knippert iemand, en verder niets.
func test_je_eigen_wijsje() -> void:
	var r := await _bij_de_trap()
	r.lampje_vrij()
	await beelden(2)
	var v := _vlak(r)
	v.tik_ruit(1)
	v.tik_ruit(2)
	v.tik_ruit(2)
	v.tik_ruit(26)
	gelijk([v.klinkt(1), v.klinkt(2), v.klinkt(26), v._knip.has(26)], [false, true, false, true], "Baa is dicht, Noen weer open, en het donkere ruitje blijft donker")
	var langs: Array = []
	v.schijnt.connect(func(l: String, _nr: int) -> void: langs.append(l))
	v.speel_alles()
	await _tot(func() -> bool: return v.modus == "rust", "uit")
	waar("baa" not in langs and "noen" in langs and langs.size() == 23, "zonder Baa: %s" % [langs])
	r.lampje_weg()
	await _tot(func() -> bool: return not r._zee_("lampje")._speelt, "weg")
	r.lampje_vrij()
	await beelden(2)
	gelijk(_vlak(r).uit(), ["baa"], "de volgende keer is hij nog dicht")
	await _weg()

## Een tik op de letter van licht zelf: hij zegt nog eens hoe hij heet. (Hier viel het spel om: een motorfout maakt deze proef rood.)
func test_tikken_op_de_letter() -> void:
	var r := await _bij_de_trap()
	r.lampje_vrij()
	await beelden(2)
	var v := _vlak(r)
	v._nu = 1
	v.mag = true
	v.feest = 0.0
	var zei: Array = []
	v.zegt.connect(func(l: String) -> void: zei.append(l))
	var voor := v.getikt
	v._tik(v.licht_plek())
	gelijk([zei, v.getikt - voor], [["baa"], 1], "een tik op de letter van licht")
	await _weg()

## De grote lamp: wat het kind ook deed, daarna klinkt het liedje een keer helemaal, en straalt alles.
func test_de_grote_lamp() -> void:
	for zelf: bool in [false, true]:
		var r := await _bij_de_trap(Vector2i(360, 640), 4)
		Lampje._wijsje[Staat.nu] = ["taa"]                   # er was nog een ruitje dicht
		var langs: Array = []
		var af := _start(r.lampje.bind({"groot": true, "blijft": true, "bij": func(l: String, _nr: int) -> void: langs.append(l)}))
		await _tot(func() -> bool: return is_instance_valid(_vlak(r)), "de lamp")
		var v := _vlak(r)
		if zelf:
			v._druk(v.licht_plek(), 0)
			v._sleep(v.licht_plek() + Vector2(12, 0))
			v._sleep(v.licht_plek() + Vector2(60, 0))
			v._los(v.licht_plek() + Vector2(60, 0))
		await _tot(func() -> bool: return af[1], "klaar", 3000)
		gelijk([af[0], v.vol, langs.slice(-28)], [true, true, LampVlak.RIJ], "alle achtentwintig, van de eerste tot de laatste")
		waar(v.zee != null and v.zee._alles, "en de hele stad brandt")
		await _weg()

func test_een_ruitje_erbij() -> void:
	var r := await _bij_de_trap(Vector2i(360, 640), 1)
	await _kind(r, r.ruitje_aan.bind("saad"))
	await _kind(r, r.ruitje_aan.bind("bestaat_niet"))
	await _weg()

func test_weglopen() -> void:
	for f: String in ["les", "groot", "vrij", "ruitje"]:
		var r := await _bij_de_trap(Vector2i(360, 640), 4)
		var af := _start({"les": r.lampje, "groot": r.lampje.bind({"groot": true}), "vrij": r.lampje_vrij, "ruitje": r.ruitje_aan.bind("saad")}[f])
		await beelden(1)
		Hoofd.nu.stop_verhaal()
		await beelden(20)
		waar(af[1], f + ": klaar")
		ruim_op()
