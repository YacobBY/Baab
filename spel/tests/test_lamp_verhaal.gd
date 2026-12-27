# SPDX-License-Identifier: GPL-3.0-or-later
extends Bergproef
## Wat er in de lamp gebeurt (plekken/lamp/lamp.gd): hij gaat aan, de baan draait en zoekt een bootje op, de stad gaat straat voor straat aan, en wie weggaat en terugkomt vindt alles zoals het was.
const VIER := ["saad", "taa_dik", "dhaa_dik", "daad"]

func _init() -> void: lees("lamp")

func _in_de_lamp(maat := MATEN[0]) -> Regie:
	var h := await hoofd(maat)
	var r := Regie.new()
	h.regie = r
	h.add_child(r)
	r.nummer = 35
	r.avond = true
	r.zet("baba", "lamp/baba", {"plaat": "baba@wachter"})
	await r.begin("lamp", {"avond": true})
	Lampkamer.zet(r)
	await beelden(2)
	return r

func _nu(r: Regie, id: String) -> String: return str(r.wereld.ding(id)["naam"])
func _m(r: Regie) -> ShaderMaterial: return Lampkamer.licht(r)._baan.material

func test_van_donker_naar_licht() -> void:
	var r := await _in_de_lamp()
	var l := Lampkamer.licht(r)
	waar(r.wereld.avond, "het is er nacht")
	waar(not l._baan.visible and l.aan == 0.0, "de lamp is uit: er is geen licht")
	gelijk(l.brandt(), 0, "in de stad brandt niets")
	for m: ShaderMaterial in r.wereld._materialen: gelijk(m.get_shader_parameter("aantal"), 0, "en niemand staat in het licht")
	await Lampkamer.wachter_eraf(r)
	waar(r.wereld.dier("wachter") != null and r.wereld.dier("baba").plaat == "baba", "de wachter staat er zelf")
	await Lampkamer.olie(r)
	gelijk(_nu(r, "kan"), "kan", "de kan staat er weer")
	await Lampkamer.vlam(r)
	gelijk([_nu(r, "lamp"), Lampkamer.is_aan(r)], ["lamp#vlam", false], "een vlammetje")
	waar(l._baan.visible and float(_m(r).get_shader_parameter("straal")) < 80.0 and float(_m(r).get_shader_parameter("aan")) == 0.0, "met een klein rondje licht, en nog geen baan")
	await Lampkamer.gaat_aan(r)
	waar(Lampkamer.is_aan(r) and l.aan == 1.0 and float(_m(r).get_shader_parameter("aan")) == 1.0, "en dan de baan")
	for m: ShaderMaterial in r.wereld._materialen: gelijk(m.get_shader_parameter("aantal"), 1, "nu staat iedereen in het licht")
	r.stop()
	ruim_op()

func test_de_stad_gaat_aan() -> void:
	var r := await _in_de_lamp()
	var l := Lampkamer.licht(r)
	for i in 28:
		Lampkamer.straat(LampVlak.RIJ[i], i, r)
		gelijk(l.brandt(), mini(7, i + 1), "na letter %d" % (i + 1))
	r.stop()
	ruim_op()

## De baan draait rustig rond, en zoekt een bootje op zonder ooit een heel rondje om te gaan.
func test_de_baan() -> void:
	var r := await _in_de_lamp()
	await Lampkamer.gaat_aan(r)
	var l := Lampkamer.licht(r)
	Hoofd.rust = false
	var was := l.hoek
	for i in 20: l._process(0.1)
	waar(absf(wrapf(l.hoek - was, -PI, PI) - 2.0 * LampLicht.DRAAIT) < 0.02, "twee tellen verder: %.2f" % (l.hoek - was))
	waar(PI / LampLicht.DRAAIT > 6.0, "er komt niet vaker dan om de zes tellen een baan langs: het flitst nooit")
	l.zet_glas(true)
	for x: float in [40.0, 222.0, 115.0, 154.0]:
		l.richt(x)
		var af := 0.0
		for i in 60:
			var hier := l.hoek
			l._process(0.05)
			af += absf(l.hoek - hier)
		waar(l.gericht(), "hij wijst naar %s" % x)
		waar(af <= PI / 2.0 + 0.05, "langs de kortste weg: %.2f" % af)
		waar(absf(135.0 + LampLicht.GLAS["zijwaarts"] * absf(cos(l.hoek)) * signf(x - 135.0) - x) < 8.0, "en komt daar aan: %.2f" % l.hoek)
	l.richt(-1.0)
	Hoofd.rust = true
	r.stop()
	ruim_op()

func test_aan_het_glas() -> void:
	for maat in MATEN:
		var r := await _in_de_lamp(maat)
		await Lampkamer.gaat_aan(r)
		for l: String in VIER: waar(r.wereld.toneel().has_node("ver_" + l) and Lampkamer.boot(r, l) == null, "%s is nog een lantaarn" % l)
		await Lampkamer.aan_het_glas(r)
		for d: String in Lampkamer.BINNEN: gelijk(_nu(r, d), "niets", "er staat niets voor de stad: " + d)
		waar(Lampkamer.is_aan(r) and Lampkamer.licht(r).aan == 1.0, "de lamp brandt nog")
		waar(not Lampkamer._wiel(r).visible, "en ook het wiel is achter jullie")
		var vrij := Rect2(0, 0, maat.x, r.paneel.position.y)
		for l: String in VIER:
			var b := Lampkamer.boot(r, l)
			waar(b != null and not r.wereld.toneel().has_node("ver_" + l), "%s heeft een bootje" % l)
			waar(vrij.encloses(Rect2(r.wereld.op_scherm(b.vlak().position), b.vlak().size * maat.x / 270.0)), "helemaal in beeld op %s: %s" % [maat, l])
			waar(b.get_index() > r.wereld.toneel().get_node("lamplicht").get_index() and b.get_index() < r.wereld.ding("glas")["s"].get_index() and b.z_index == 0, "buiten: achter de spijlen, en voor het licht")
		await Lampkamer.terug(r)
		gelijk([_nu(r, "lamp").left(8), _nu(r, "wiel"), _nu(r, "leuning")], ["lamp#aan", "wiel", "leuning"], "en weer bij de lamp, die brandt")
		r.stop()
		ruim_op()

func test_vier_bootjes() -> void:
	var r := await _in_de_lamp()
	await Lampkamer.gaat_aan(r)
	await Lampkamer.aan_het_glas(r)
	for l: String in ["dhaa_dik", "saad", "daad", "taa_dik"]:    # in welke volgorde ook
		var b := await Lampkamer.draait_bij(r, l)
		waar(b != null and b.wakker and is_equal_approx(b.maat, 0.8), "%s komt dichterbij, en zijn letter is wakker" % l)
		gelijk(b.lading, Lampkamer.LADING[l], "met wat er aan dek ligt")
		await Lampkamer.vaart_binnen(r, l)
		gelijk(b.position, _v(plek["boot"]["lig"][Lampkamer.PLAATS[l]]), "en ligt aan de kade")
	gelijk(Lampkamer.licht(r)._doel, -1.0, "daarna draait de lamp weer rond")
	Lampkamer.zet(r, VIER)                                     # het kind komt terug
	for l: String in VIER: waar(Lampkamer.boot(r, l) != null and is_equal_approx(Lampkamer.boot(r, l).maat, 0.32), "%s ligt er nog" % l)
	gelijk(r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Bootje and not n.is_queued_for_deletion()).size(), 4, "vier, en geen vijf")
	gelijk(r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return str(n.name).begins_with("haven")).size(), 1, "en een haven")
	r.stop()
	ruim_op()

## Wie weggaat en later terugkomt vindt de lamp aan, en de stad ook. En twee keer hetzelfde roepen doet niets geks.
func test_terugkomen() -> void:
	var r := await _in_de_lamp()
	await Lampkamer.gaat_aan(r)
	await Lampkamer.aan_het_glas(r)
	await Lampkamer.aan_het_glas(r)
	r.wereld.toneel().get_node("lamplicht").free()
	Lampkamer.zet(r, ["saad"])
	var l := Lampkamer.licht(r)
	gelijk([l.aan, l.brandt(), l._waar == LampLicht.GLAS], [1.0, 7, true], "alles staat er weer zoals het was")
	r.stop()
	ruim_op()

## Elke letter is een ruitje, en ze hebben dezelfde kleur als in het lampje.
func test_het_wiel() -> void:
	gelijk([LampWiel.N, LampVlak.RIJ.size()], [28, 28], "achtentwintig ruitjes")
	var r := await _in_de_lamp()
	var w := Lampkamer._wiel(r)
	var vlak := Rect2(LampWiel.MIDDEN - LampWiel.STRAAL, LampWiel.BOVEN, LampWiel.STRAAL * 2.0, LampWiel.ONDER - LampWiel.BOVEN)
	var koper := _punten("wiel", "wiel")
	for hoek: Vector2 in [vlak.position + Vector2(4, 4), vlak.end - Vector2(4, 1), vlak.get_center()]: waar(koper.any(func(p: Vector2) -> bool: return p.distance_to(hoek) < 2.0), "de ruitjes zitten in het wiel: %s" % hoek)
	waar(w.z_index >= r.wereld.ding("wiel")["s"].z_index and w.z_index < r.wereld.dier("speler").z_index, "voor het wiel, en achter wie ervoor staat")
	w.zwaai(7.0)
	Hoofd.rust = false
	var was := w.draai
	for i in 60: w._process(0.1)
	waar(w.draai > was + 1.0 and w._zwaai == 0.0, "een zwieper, en hij loopt uit")
	Hoofd.rust = true
	r.stop()
	ruim_op()

## Aan een wiel wil je draaien: vegen telt als een tik erop, en langs de leuning ook. Naast het wiel vegen niet, en als het spelletje erover ligt ook niet.
func test_vegen_telt() -> void:
	for maat in MATEN:
		var r := await _in_de_lamp(maat)
		var geteld: Array = []
		r.wereld.getikt.connect(func(id: String) -> void: geteld.append(id))
		var veeg := func(van: Vector2, tot: Vector2) -> void:
			for i in 9:
				var p: Vector2 = r.wereld.op_scherm(van.lerp(tot, i / 8.0))
				var e: InputEvent = InputEventMouseMotion.new() if i in range(1, 8) else InputEventMouseButton.new()
				e.position = p
				e.global_position = p
				if e is InputEventMouseMotion: e.button_mask = MOUSE_BUTTON_MASK_LEFT
				if e is InputEventMouseButton:
					e.button_index = MOUSE_BUTTON_LEFT
					e.pressed = i == 0
				_vp.push_input(e)
		veeg.call(Vector2(80, 204), Vector2(190, 208))
		gelijk(geteld, ["wiel"], "een veeg over het wiel telt een keer, op %s" % maat)
		geteld.clear()
		veeg.call(Vector2(30, 200), Vector2(190, 208))
		waar(geteld.count("wiel") == 1, "ook als hij ernaast begint, op %s: %s" % [maat, geteld])
		geteld.clear()
		var rond: Array = range(12).map(func(i: int) -> Vector2: return Vector2(200, 238) + Vector2.from_angle(i / 10.0 * TAU) * 11.0)      # een rondje bij de rand onderaan, zoals een speler het deed
		for i in 12:
			var e: InputEvent = InputEventMouseMotion.new() if i in range(1, 11) else InputEventMouseButton.new()
			e.position = r.wereld.op_scherm(rond[i])
			e.global_position = e.position
			if e is InputEventMouseMotion: e.button_mask = MOUSE_BUTTON_MASK_LEFT
			if e is InputEventMouseButton:
				e.button_index = MOUSE_BUTTON_LEFT
				e.pressed = i == 0
			_vp.push_input(e)
		waar("wiel" in geteld, "een rondje langs het wiel telt ook, op %s: %s" % [maat, geteld])
		geteld.clear()
		veeg.call(Vector2(214, 236), Vector2(262, 260))
		gelijk(geteld, ["leuning"], "een veeg langs de leuning op %s" % maat)
		geteld.clear()
		veeg.call(Vector2(20, 150), Vector2(80, 150))
		waar(not "wiel" in geteld, "over de ruit: dat is geen wiel")
		geteld.clear()
		r.lampje({"groot": true})
		await beelden(2)
		veeg.call(Vector2(30, 200), Vector2(190, 208))
		gelijk(geteld.size(), 0, "ligt het spelletje eroverheen, dan is de vinger daarvoor")
		r.stop()
		ruim_op()

## Ligt het spelletje met de grote lamp eroverheen, dan tekent de plek haar licht niet; is het weg, dan is het er meteen weer.
func test_onder_het_spelletje() -> void:
	var r := await _in_de_lamp()
	await Lampkamer.gaat_aan(r)
	var l := Lampkamer.licht(r)
	r.lampje({"groot": true})
	await beelden(2)
	for i in 12: l._process(0.1)
	waar(not l.visible, "eronder hoeft er niets")
	Lampkamer.straat("alif", 0, r)
	gelijk(l.brandt(), 1, "maar de straten gaan gewoon aan")
	r.lampje_weg()
	l._process(0.1)
	waar(l.visible and l.aan == 1.0, "en het is er weer")
	r.stop()
	ruim_op()
