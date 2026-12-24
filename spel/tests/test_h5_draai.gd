# SPDX-License-Identifier: GPL-3.0-or-later
extends H5proef
## De tablet draait midden in hoofdstukje 5: terwijl het kind in de lucht schrijft, bij de bootjes, en als het briefje groot in beeld is. Even later ligt alles goed.

const RECHTOP := Vector2i(540, 720)
const OP_ZIJN_KANT := Vector2i(480, 640)

## Draait nu, en kijkt daarna of alles ligt waar de regie het zou leggen, en in beeld is.
func _draai(wat: String) -> void:
	var r: Regie = h.regie
	_vaart(0.5)
	_vp.size = OP_ZIJN_KANT if _vp.size == RECHTOP else RECHTOP
	await _s(1.2)
	_vaart(SNEL)
	var ligt := func() -> Array: return ([r.paneel, r.vlak, r.bord, r.stip, r.plank].filter(func(n: Variant) -> bool: return is_instance_valid(n))
		.map(func(n: CanvasItem) -> Array: return [n.get_class(), n.get("position"), n.get("scale"), n.get("size")]))
	var nu: Array = ligt.call()
	r._leg()
	gelijk(nu, ligt.call(), "gedraaid terwijl %s" % wat)

## Wat het kind al schreef draait mee, en het kan gewoon verder.
func test_in_de_lucht() -> void:
	var r := await _na("", RECHTOP)
	if await _tot("lucht_baa", "schrijf") and await _uitgepraat():
		var v := r.vlak
		_pen_neer(v, v._punt[0])
		for p in v._punt: _pen_naar(v, p)
		_pen_op(v)
		await _wacht(func() -> bool: return v._romp, "de romp van Baa")
		await _draai("het kind in de lucht schrijft")
		waar(is_same(r.vlak, v) and v._romp and v.size == Vector2(r.wereld.size.x, r.paneel.position.y), "de lucht vult het beeld weer, en de romp staat er nog")
		waar(Rect2(Vector2.ZERO, v.size).encloses(Schrijver.kader(v._romp_lijnen())), "helemaal in beeld")
		await _wacht(func() -> bool:
			if is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r.is_af("lucht_baa"), "met een lichtje erbij is het Baa")
	await _eind()

## Een kind dat niets zegt schrijft bij de bootjes: het tekenvlak ligt na het draaien niet over de zeilen.
func test_bij_de_bootjes() -> void:
	_met_microfoon("stil")
	var r := await _na("lucht", RECHTOP)
	if await _tot("boten", "schrijf"):
		await _draai("het kind bij de bootjes schrijft")
		for l: String in r.roep.keus:
			var zeil: Rect2 = r.roep.vlakken()["zeil:" + l]
			waar(not r.vlak.get_rect().intersects(zeil.grow(-4.0)) and Rect2(Vector2.ZERO, r.wereld.size).encloses(zeil), "het zeil van %s is te zien: %s, en het tekenvlak ligt op %s" % [l, zeil, r.vlak.get_rect()])
	await _eind()

func test_met_het_briefje() -> void:
	var r := await _na("dank", RECHTOP)
	await _tikt("theeblad")
	if await _wacht(func() -> bool: return r._spreekt == "baba_kan_het_niet_lezen", "het briefje"):
		await _draai("het briefje groot in beeld is")
		var groot: Array = r._boven.get_children().filter(func(n: Node) -> bool: return n is Sprite2D and n.texture == Platen.plaat("spul", "briefje").tex)
		gelijk(groot.size(), 1, "het is er nog")
		var b: Sprite2D = groot[0]
		var vak: Rect2 = (b.get_transform() * b.get_rect()).grow(-12.0)      # houdt Baba het net scheef, dan zijn de hoeken daarvan leeg: het papier heeft ronde
		waar(Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).encloses(vak), "helemaal in beeld: %s" % vak)
		await _wacht(func() -> bool: return "briefje" in Staat.tas, "en dan gaat het in de tas")
	await _eind()

## Nabil krijgt zijn bord aan terwijl het toestel draait: het komt toch in zijn slurf.
func test_terwijl_nabil_zijn_bord_krijgt() -> void:
	_met_microfoon("goed")
	var r := await _na("verf", RECHTOP)
	await _tot("dank")
	await _draai("Nabil zijn bord krijgt")
	await _wacht(func() -> bool: return "nabil_naab_dat_ben_ik" in zinnen, "Nabil heeft het")
	gelijk(r.wereld.toneel().find_children("*", "Node2D", true, false).filter(func(n: Node) -> bool: return n is EigenBord).size(), 1, "het hangt aan zijn slurf")
	waar(r.bord == null and r._boven.get_children().filter(func(n: Node) -> bool: return n is Bord and not n.is_queued_for_deletion()).is_empty(), "en het grote is weg")
	await _eind()
