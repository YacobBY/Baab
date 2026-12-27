# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## De knikkerbaan met de regie (kern/regie/knikkerbaan.gd): schrijven, rollen, nog eens, en zomaar spelen.

const ALLE := ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj"]

const VLUG := 5.0                      ## zoveel keer zo vlug gaat de klok: het vlak wacht bij elke letter een paar tellen of er nog iets bij komt

func _winkel(maat := Vector2i(360, 640)) -> Regie:
	var r := await _tuin(maat, 18)
	Staat.gegevens["thuis"] = Staat.BEGIN[18]["thuis"].duplicate()
	r.paneel.leg()
	return r

func _vlak(r: Regie) -> KnikkerVlak: return r.vlak as KnikkerVlak if is_instance_valid(r.vlak) and r.vlak is KnikkerVlak else null

## Zaaj, zoals in het verhaal: eerst doet Raa het voor, en die valt in de pan. Dan schrijft het kind hem met een lichtje, en blijft hij liggen.
func test_raa_en_dan_zaaj() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640)]:
		var r := await _winkel(maat)
		gelijk(await _kind(r, r.knikkerbaan_toon.bind("raa")), true, "Raa rolt")
		gelijk(_vlak(r)._ballen.map(func(q: Dictionary) -> String: return q["in"]), ["pan"], "geen gaatje: in de pan")
		waar("klank_raa" in _gezegd, "met zijn klank: %s" % [_gezegd])
		_gezegd.clear()
		gelijk(await _kind(r, r.knikkerbaan.bind("zaaj", {"zinnen": ["maak_een_baan"], "lichtje": ["lichtje_een_boven"]})), true, "het kind schrijft Zaaj")
		var v := _vlak(r)
		gelijk([v._ballen.map(func(q: Dictionary) -> String: return q["in"]), v.delen.size(), v.delen[0]["letter"]], [["gat"], 1, "zaaj"], "en hij ligt in het gaatje")
		waar(_gezegd.find("maak_een_baan") >= 0 and _gezegd.find("maak_een_baan") < _gezegd.find("lichtje_een_boven") and _gezegd.find("lichtje_een_boven") < _gezegd.find("klank_zaaj"), "in deze volgorde: %s" % [_gezegd])
		gelijk(Staat.gegevens["geschreven"]["zaaj"]["gleuf"], 1, "onthouden hoe")
		waar(Rect2(Vector2.ZERO, r.wereld.size).encloses(v.get_global_rect()), "de plank is helemaal in beeld")
		await _kind(r, r.knikker_nog_eens)
		gelijk(r._wacht["soort"], "", "wie niet tikt gaat gewoon verder")
		r.knikkerbaan_weg()
		gelijk(r.vlak, null, "en de plank is weg")
		gelijk(await _kind(r, r.knikker_rolt), false, "zonder plank rolt er niets")
		await _weg()

## En dan naar huis: de letter vliegt van de plank naar de tas, en de plank gaat weg.
func test_naar_de_tas() -> void:
	var r := await _winkel()
	await _kind(r, r.knikkerbaan.bind("zaaj", {"hulp": "pijlen"}))
	waar(r.vlak.get_global_rect().encloses(r.vlak.letter_vak()), "hij vertrekt van waar hij op de plank ligt: %s" % r.vlak.letter_vak())
	await _kind(r, r.thuis.bind("zaaj"))
	gelijk([r.vlak, "zaaj" in Staat.gegevens["thuis"]], [null, true], "Zaaj is thuis")
	await _weg()

## Een tik op de plank, en hij rolt nog eens; zo vaak als het kind wil.
func test_nog_eens() -> void:
	var r := await _winkel()
	await _kind(r, r.knikkerbaan.bind("zaaj"))
	var v := _vlak(r)
	var rolde := [0]
	v.komt_op.connect(func(_l: String) -> void: rolde[0] += 1)
	var af := _start(r.knikker_nog_eens)
	for i in 3:
		await _tot(func() -> bool: return r._wacht["wat"] == "knikker" and rolde[0] == i, "hij wacht op een tik")
		var e := InputEventScreenTouch.new()
		e.pressed = true
		e.position = v.size * 0.5
		v._gui_input(e)
	await _tot(func() -> bool: return af[1], "en dan is het klaar")
	gelijk(rolde[0], 3, "drie keer")
	await _weg()

## Elke letter die het kind kent mag erop. Alles uit het hoofd, en niemand helpt ongevraagd.
func test_zomaar_elke_letter() -> void:
	var r := await _winkel()
	Engine.time_scale = VLUG
	for l: String in ALLE:
		Staat.gegevens["thuis"] = ALLE.duplicate()
		var af := _start(r.knikker_vrij)
		await _tot(func() -> bool: return _vlak(r) != null and _mag(r.vlak), "de lege plank")
		_streek(r.vlak, l + "_los")
		await _tot(func() -> bool: return _vlak(r) != null and not _vlak(r).delen.is_empty(), l + " ligt erop")
		gelijk(_vlak(r).delen[0]["letter"], l, "dat is hem")
		(r.vlak.get_node("toeter_klaar") as BaseButton).pressed.emit()
		await _tot(func() -> bool: return af[1], "het vinkje: klaar")
		gelijk([r.vlak, r._wacht["soort"]], [null, ""], "weg, en niemand wacht")
	Engine.time_scale = 1.0
	await _weg()

## Twee letters naast elkaar: vast rolt hij in een keer door, los begint er een nieuwe baan. Daarna wordt de plank leeg zodra het kind weer schrijft.
func test_twee_naast_elkaar() -> void:
	var r := await _winkel()
	Engine.time_scale = VLUG
	Staat.gegevens["thuis"] = ALLE.duplicate()
	for q: Array in [["baa", "raa", 1], ["zaaj", "alif", 2], ["laam", "alif", 1], ["raa", "alif", 2]]:
		var af := _start(r.knikker_vrij)
		for k in 2:
			await _tot(func() -> bool: return _vlak(r) != null and _mag(r.vlak) and r.vlak._lijnen.is_empty() and _vlak(r).delen.size() == k, "plaats voor %s" % q[k])
			_streek(r.vlak, q[k] + "_los")
		await _tot(func() -> bool: return _vlak(r) != null and _vlak(r).delen.size() == 2, "ze liggen er allebei")
		var v := _vlak(r)
		gelijk([v.delen.map(func(d: Dictionary) -> String: return d["letter"]), v.banen.size()], [q.slice(0, 2), q[2]], "%s en %s" % [q[0], q[1]])
		await _tot(func() -> bool: return _mag(v), "en dan mag het weer")
		_streek(v, "miem_los")
		await _tot(func() -> bool: return v.delen.size() == 1, "een nieuwe")
		gelijk(v.delen[0]["letter"], "miem", "de twee van net zijn weg")
		(v.get_node("toeter_klaar") as BaseButton).pressed.emit()
		await _tot(func() -> bool: return af[1], "klaar")
	Engine.time_scale = 1.0
	await _weg()

## Mag een paar niet naast elkaar, dan ligt de tweede er alleen: niemand zegt er iets van.
func test_een_paar_dat_niet_mag() -> void:
	var r := await _winkel()
	Engine.time_scale = VLUG
	Staat.gegevens["thuis"] = ALLE.duplicate()
	waar(not Woorden.mag_naast("sjien", "raa"), "deze twee niet")
	var af := _start(r.knikker_vrij)
	for l: String in ["sjien", "raa"]:
		await _tot(func() -> bool: return _vlak(r) != null and _mag(r.vlak) and r.vlak._lijnen.is_empty(), "plaats voor %s" % l)
		_gezegd.clear()
		_streek(r.vlak, l + "_los")
		await _tot(func() -> bool: return _vlak(r) != null and not _vlak(r).delen.is_empty() and _vlak(r).delen[0]["letter"] == l, l + " ligt erop")
	gelijk(_vlak(r).delen.size(), 1, "Raa ligt er alleen")
	gelijk(_gezegd.filter(func(id: String) -> bool: return not id.begins_with("klank_")), [], "en niemand zegt iets")
	Engine.time_scale = 1.0
	Hoofd.nu.stop_verhaal()
	await beelden(3)
	waar(af[1] or r.gestopt, "weglopen mag")
	ruim_op()
