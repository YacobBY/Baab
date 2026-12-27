# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## Druppels vangen (kern/regie/druppels.gd, ui/druppelvang.gd): wie er mee mogen doen, wat dun en dik wordt, en dat de les altijd verdergaat. In echte tijd: test_druppels_vangen_echt.gd.

const Dikke := preload("res://tests/nep/dikke.gd")

func _bij_de_trap(maat := Vector2i(360, 640), dikke := 2) -> Regie:
	var h := await hoofd(maat)
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 32
	Staat.begin_van(32)
	Dikke.thuis(dikke)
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

func _vlak(r: Regie) -> DruppelVang: return r._zee_("druppels").vlak

## Een letter die nog niet thuis is valt er nooit uit, en er wordt er ook nooit een.
func test_wie_er_mee_doet() -> void:
	for q: Array in [[0, []], [1, ["sien"]], [2, ["sien", "taa"]], [3, ["sien", "taa", "dhaal"]], [4, ["sien", "taa", "dhaal", "daal"]]]:
		Staat.begin_opnieuw()
		Dikke.thuis(q[0])
		gelijk(DruppelSpel.paren(), q[1], "%d dikke letters thuis" % q[0])
		for keer in 12:
			if q[1].is_empty(): break
			var acht := DruppelSpel.acht(DruppelSpel.paren())
			gelijk(acht.size(), 8, "acht druppels")
			waar(acht[0] in q[1], "de eerste is dun")
			for i in 8:
				for dik: bool in [true, false]: waar(Staat.is_thuis(DruppelVang.wordt(acht[i], dik)), "wat er ook van wordt is thuis")
				if i > 0: waar(acht[i] != acht[i - 1], "nooit twee keer dezelfde: %s" % [acht])

func test_dun_en_dik() -> void:
	for d: String in DruppelVang.BROER:
		var b: String = DruppelVang.BROER[d]
		gelijk([DruppelVang.wordt(d, false), DruppelVang.wordt(d, true), DruppelVang.wordt(b, false), DruppelVang.wordt(b, true)], [d, b, d, b], d + " en " + b)
		waar(DruppelVang.TOON.has(d), d + " heeft een toon")
		for l: String in [d, b]: waar(ResourceLoader.exists("res://stem/ar/klank_%s.ogg" % l), l + " heeft een losse klank")

## Een kind dat niets doet: Stip duwt de plank, er vallen er acht, en de toren speelt het wijsje. Op elke maat past alles.
func test_de_les_gaat_vanzelf() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]:
		var r := await _bij_de_trap(maat)
		var bij: Array = []
		var af := _start(r.druppels.bind({"blijft": true, "bij": func(dik: bool, _nr: int) -> void: bij.append(dik)}))
		await _tot(func() -> bool: return is_instance_valid(_vlak(r)), "de druppels")
		var v := _vlak(r)
		waar(r.wachten._leeft(), "het spelletje zegt dat het bezig is")
		for vak: Rect2 in [v.vlak_plank(), v.vlak_glas(), v.vlak_trommel()]:
			waar(v.get_global_rect().encloses(vak), "%s: %s is helemaal te zien" % [maat, vak])
			waar(vak.size.x >= 48.0 and vak.size.y >= 48.0, "groot genoeg voor een vinger")
		waar(v._druppel_plek().y + 32.0 < v.op_de_plank() - 54.0, "%s: de druppel hangt vrij boven de trommel" % maat)
		await _tot(func() -> bool: return af[1], "klaar", 3000)
		gelijk([af[0], bij.size(), v.gevallen.size(), r._wacht["soort"]], [true, 8, 8, ""], "acht druppels")
		waar(true in bij and false in bij, "Stip geeft allebei een beurt")
		await _weg()

## Hij kiest wat het dichtst onder hem staat, waar de plank ook staat: hij valt nooit ernaast.
func test_waar_hij_valt() -> void:
	var r := await _bij_de_trap()
	r.druppels_vrij()
	await beelden(3)
	var v := _vlak(r)
	for x in range(20, 260, 12):
		v._plank = x
		for q: float in [100.0, 135.0, 165.0]: gelijk(v._onder(q), absf(x + DruppelVang.TROMMEL - q) < absf(x + DruppelVang.GLAS - q), "plank %d, druppel %d" % [x, q])
	await _weg()

## Is er nog geen paar thuis, dan houdt het spelletje niemand op.
func test_te_vroeg() -> void:
	var r := await _bij_de_trap(Vector2i(360, 640), 0)
	gelijk(await _kind(r, r.druppels), true, "het verhaal gaat gewoon verder")
	await _kind(r, r.druppels_vrij)
	gelijk(r.groot, null, "en er staat niets in beeld")
	await _weg()

func test_weglopen() -> void:
	for f: String in ["les", "vrij"]:
		var r := await _bij_de_trap()
		var af := _start(r.druppels if f == "les" else r.druppels_vrij)
		await beelden(1)
		Hoofd.nu.stop_verhaal()
		await beelden(20)
		waar(af[1], f + ": klaar")
		ruim_op()
