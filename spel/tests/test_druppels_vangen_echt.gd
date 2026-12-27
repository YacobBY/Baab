# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Druppels vangen in echte tijd, met een echte vinger: de plank rijden, loslaten, tikken, en het wijsje. Ook het trapgat, met zijn galm.

const Dikke := preload("res://tests/nep/dikke.gd")
var r: Regie

func _bij_de_trap(dikke := 2) -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true})
	r = load("res://kern/regie.gd").new()
	r.nummer = 32
	h.regie = r
	h.add_child(r)
	Staat.begin_van(32)
	Dikke.thuis(dikke)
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
func _vlak() -> DruppelVang: return r._zee_("druppels").vlak
func _rijd(dx: float, los := true) -> void:
	var van := _vlak().vlak_plank().get_center()
	_vinger(1, van, true)
	for k in 10:
		var e := InputEventScreenDrag.new()
		e.index = 1
		e.position = van + Vector2(dx * (k + 1) / 10.0, 0)
		_vp.push_input(e, true)
		await _s(0.03)
	if los: _vinger(1, van + Vector2(dx, 0), false)

func test_rijden_en_loslaten() -> void:
	await _bij_de_trap()
	var af := _start(r.druppels.bind({"blijft": true}))
	await _wacht(func() -> bool: return is_instance_valid(_vlak()) and _vlak().hangt(), "er hangt een druppel")
	var v := _vlak()
	var eerste: String = v._druppel["letter"]
	await _wacht(func() -> bool: return "klank_" + eerste in zinnen, "hij zegt zijn klank")
	await _s(4.0)
	gelijk(v.nr, 0, "er is geen haast: hij blijft hangen")
	await _rijd((v._druppel["x"] - DruppelVang.TROMMEL - v._plank) * PixelVak.PX, false)
	await _s(1.0)
	gelijk(v._druppel["stand"], "hangt", "zolang het kind vasthoudt valt hij niet")
	_vinger(1, v.vlak_plank().get_center(), false)
	await _wacht(func() -> bool: return v.gevallen.size() == 1, "los: hij valt")
	gelijk(v.gevallen[0], {"letter": DruppelVang.wordt(eerste, true), "dik": true}, "op de trommel wordt hij dik")
	await _wacht(func() -> bool: return "klank_" + DruppelVang.wordt(eerste, true) in zinnen, "en dat hoor je")
	await _wacht(func() -> bool: return v.hangt(), "de volgende")
	var tweede: String = v._druppel["letter"]
	_tik(v.vlak_glas().get_center())
	await _wacht(func() -> bool: return v.gevallen.size() == 2, "een tik op het glas: het rolt eronder")
	gelijk(v.gevallen[1], {"letter": DruppelVang.wordt(tweede, false), "dik": false}, "op het glas wordt hij dun")
	for k in 60:                                             # en verder alleen maar tikken op de druppel zelf: ook dan komt het kind er
		if af[1] or v.speelt: break
		if v.hangt(): _tik(v.vlak_druppel().get_center())
		await _s(0.4)
	await _wacht(func() -> bool: return af[1], "het wijsje, en het verhaal gaat verder")
	gelijk([af[0], v.gevallen.size()], [true, 8], "acht")
	r.druppels_weg()
	await _eind()

func test_vrij_en_steeds_opnieuw() -> void:
	await _bij_de_trap(4)
	var af := _start(r.druppels_vrij)
	await _wacht(func() -> bool: return is_instance_valid(_vlak()), "de druppels")
	var v := _vlak()
	var rondes := [0]
	v.af.connect(func() -> void: rondes[0] += 1)
	var tel := 0
	while rondes[0] < 2 and tel < 260:
		tel += 1
		if v.hangt(): _tik((v.vlak_glas() if tel % 2 else v.vlak_trommel()).get_center().clamp(Vector2(4, 4), Vector2(356, 600)))
		await _s(0.4)
	gelijk(rondes[0], 2, "na acht komen er weer acht")
	_tik_midden(v.get_node("toeter_klaar"))
	await _wacht(func() -> bool: return af[1] and not is_instance_valid(r.groot), "het vinkje")
	await _eind()

## Wat terugkomt is lager, met een galm; daarna klinkt alles weer gewoon.
func test_het_trapgat_galmt() -> void:
	await _bij_de_trap()
	var af := _start(r.trapgat.bind("sien"))
	await _wacht(func() -> bool: return Geluid._id == "ar/naam_saad", "Saad komt terug")
	waar(is_equal_approx(Geluid._stem.pitch_scale, Geluid.GALM_LAAG), "lager")
	waar(Geluid._galm_straks.size() > 0 and Geluid._galm_vast.get_meta("pad", "").ends_with("naam_saad.ogg"), "met een galm van dezelfde opname")
	await _wacht(func() -> bool: return af[1], "verder")
	r.klank("naam_baa")
	await _wacht(func() -> bool: return Geluid._id == "ar/naam_baa", "Baa")
	gelijk(Geluid._stem.pitch_scale, 1.0, "gewoon")
	await _eind()
