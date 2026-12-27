# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het lampje in echte tijd, met een echte vinger: een veeg, rondjes, een tik, loslaten, en het liedje dat uitloopt.

const Dikke := preload("res://tests/nep/dikke.gd")
var r: Regie

func _bij_de_trap(dikke := 0) -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true})
	r = load("res://kern/regie.gd").new()
	r.nummer = 31
	h.regie = r
	h.add_child(r)
	Staat.begin_van(31)
	Dikke.thuis(dikke)
	Lampje._wijsje.clear()
	await r.begin("grotetrap", {"staplek": "speler"})
	zinnen.clear()
	_vaart(4.0)

func _start(f: Callable) -> Array:
	var uit := [null, false]
	var loop := func() -> void:
		uit[0] = await f.call()
		uit[1] = true
	loop.call()
	return uit
func _vlak() -> LampVlak: return r._zee_("lampje").vlak
func _haal(punten: Array, s := 0.03, los := true) -> void:
	_vinger(1, punten[0], true)
	for p: Vector2 in punten.slice(1):
		var e := InputEventScreenDrag.new()
		e.index = 1
		e.position = p
		_vp.push_input(e, true)
		await _s(s)
	if los: _vinger(1, punten[-1], false)
func _boog(van: float, tot: float) -> Array: return range(15).map(func(i: int) -> Vector2: return (_vlak().naaf() + Vector2.from_angle(lerpf(van, tot, i / 14.0) - PI * 0.5) * _vlak().straal()) * PixelVak.PX)

func test_vegen_en_loslaten() -> void:
	await _bij_de_trap()
	var af := _start(r.lampje.bind({"blijft": true}))
	await _wacht(func() -> bool: return is_instance_valid(_vlak()), "het lampje")
	var v := _vlak()
	var langs: Array = []
	v.schijnt.connect(func(l: String, _nr: int) -> void: langs.append(l))
	var laagst := INF
	var hoogst := -INF
	for i in 60:
		await _s(0.05)
		laagst = minf(laagst, v._toon_hoek())
		hoogst = maxf(hoogst, v._toon_hoek())
	waar(hoogst - laagst > 0.4 and v._nu == 0, "het wiel wiebelt uit zichzelf, zonder dat er een ander ruitje komt")
	await _haal(_boog(-0.6, 0.6), 0.03, false)
	waar(v.hoek > 4.5 and v.hoek < 6.2, "het ruitje blijft onder je vinger: %.1f" % v.hoek)
	waar(langs.slice(0, 5) == ["baa", "noen", "raa", "taa", "jaa"], "en onderweg schijnen ze een voor een: %s" % [langs])
	await _s(1.0)
	waar("naam_" + v.letter() in zinnen, "draait het langzaam, dan zegt de letter zijn naam: %s" % [zinnen])
	v.zegt.emit(v.letter())                                  # hij zegt zijn naam nog, en het kind draait al door
	await _wacht(func() -> bool: return r._spreekt.begins_with("naam_"), "nog eens zijn naam")
	v._draai_naar(v.hoek + 1.0)
	gelijk([r._spreekt, r.paneel.tekst()], ["", ""], "dan houdt die op: je hoort nooit een andere naam dan je ziet")
	_vinger(1, _boog(0.6, 0.6)[0], false)
	await _wacht(func() -> bool: return af[1], "los: het liedje loopt uit")
	gelijk([af[0], langs[-1], v.gedraaid], [true, "ghajn" if LampVlak.RIJ[23] == "ghajn" else LampVlak.RIJ[23], 1], "tot het laatste ruitje dat het kind kent")
	gelijk(v.vol, false, "en het is nog niet af")
	r.lampje_weg()
	await _eind()

## Kleine rondjes, ergens op de muur: ook dan draait het. Met de klok mee vooruit, en andersom terug.
func test_rondjes() -> void:
	await _bij_de_trap()
	_start(r.lampje_vrij)
	await _wacht(func() -> bool: return is_instance_valid(_vlak()) and _vlak().modulate.a > 0.9, "het lampje")
	var v := _vlak()
	var m := v.licht_plek() * PixelVak.PX
	await _haal(range(90).map(func(i: int) -> Vector2: return m + Vector2.from_angle(i * 0.3) * 40.0), 0.02, false)
	var ver := v.hoek
	waar(ver > 10.0, "met de klok mee: vooruit, %.1f" % ver)
	_vinger(1, m, false)
	await _s(0.05)
	await _haal(range(60).map(func(i: int) -> Vector2: return m + Vector2.from_angle(-i * 0.3) * 40.0), 0.02, false)
	waar(v.hoek < ver - 4.0, "en andersom: terug, %.1f" % v.hoek)
	_vinger(1, m, false)
	await _eind()

## Een hand die stil op het glas blijft liggen houdt het verhaal niet tegen; en wie alleen maar tikt komt er ook.
func test_wie_niet_draait() -> void:
	for wat: String in ["hand", "tikken"]:
		await _bij_de_trap()
		var af := _start(r.lampje)
		await _wacht(func() -> bool: return is_instance_valid(_vlak()), "het lampje")
		var v := _vlak()
		if wat == "hand": _vinger(1, v.vlak_wiel().get_center(), true)
		else:
			for k in 12:
				if af[1]: break
				_tik(v.vlak_ruit([0, 1, 27, 2][k % 4]).get_center())
				await _s(0.6)
		await _wacht(func() -> bool: return af[1], wat + ": het verhaal gaat verder")
		gelijk(af[0], true, wat)
		if wat == "hand": _vinger(1, Vector2(100, 100), false)
		await _eind()
