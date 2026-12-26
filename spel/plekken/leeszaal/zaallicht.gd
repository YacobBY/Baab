# SPDX-License-Identifier: GPL-3.0-or-later
class_name Zaallicht
extends Node2D
## Het licht in de leeszaal. De plek is een beeld, met de lampen aan; dit legt er een laag overheen, onder de letters op de borden: die blijven dus ook in het donker goed te zien.
##   Zaallicht.zet(r.wereld, "donker")                in de functie van de plek, elke keer. "donker", "aan" (de lampen) of "middag" (de zon door het raam, de lampen uit)
##   await Zaallicht.naar(r.wereld, "aan", 2.4)       zacht erheen, in zoveel tellen. Bij "aan" gaan de lampen een voor een aan: f(nummer), als die erbij staat, klinkt bij elke lamp
##   await Zaallicht.naar(r.wereld, "donker", 0.4)
##   await Zaallicht.streep(r.wereld, [164, 222])     een streep zon tussen het gordijn door, op dit punt (een neus), en weer weg
## In het donker valt er licht door de deur zolang die open staat, en door de sterren in de luiken zolang het gordijn open is. Wie er staat krijgt een beetje licht mee, anders zoek je
## hem. De lampen (lamp_1 tot lamp_4) zet deze laag zelf op #aan of #uit; de punten staan in leeszaal.json onder `licht`.

const NAAM := "zaallicht"
const SHADER := preload("res://plekken/leeszaal/zaallicht.gdshader")
const Z := 2990                          ## boven alles wat er staat, onder de letters op de borden (Opschrift: 3000)
const KLEUR := {"donker": Color(0.36, 0.37, 0.58), "aan": Color(1.0, 1.0, 1.0), "middag": Color(1.0, 0.95, 0.86)}
const DIER := [44.0, 0.42]               ## het licht om wie er staat: straal, en hoe sterk
const LAMP := 128.0                      ## zo ver schijnt een lamp in een donkere zaal
const ZON := Color(1.0, 0.86, 0.50)

var stand := "aan"
var _punten := {}
var _kleur := Color.WHITE
var _lampen: Array[float] = [1.0, 1.0, 1.0, 1.0]
var _zon := 0.0
var _streep := 0.0
var _deur_dicht := false
var _neus := Vector2.ZERO
var _wereld: Scherm
var _laag := Node2D.new()                ## de donkere laag zelf
var _boven := Node2D.new()               ## het licht in de lucht: de baan van het raam, en de streep
var _t: Tween

static func _hier(wereld: Scherm) -> Zaallicht: return wereld.toneel().get_node_or_null(NAAM) if wereld != null and is_instance_valid(wereld) else null

static func zet(wereld: Scherm, hoe: String) -> Zaallicht:
	if wereld == null or not is_instance_valid(wereld): return null
	var z := _hier(wereld)
	if z == null:
		z = Zaallicht.new()
		z.name = NAAM
		z._wereld = wereld
		z._punten = Platen.punten(str(wereld.plek.get("id", ""))).get("licht", {})
		z._bouw()
		wereld.toneel().add_child(z)
	z._sta(hoe)
	return z

static func naar(wereld: Scherm, hoe: String, s := 1.0, bij_een_lamp := Callable()) -> void:
	var z := _hier(wereld)
	if z == null: z = zet(wereld, hoe if Hoofd.rust else "aan")
	if z == null: return
	if Hoofd.rust or s <= 0.0 or not z.is_inside_tree():
		if hoe == "aan" and bij_een_lamp.is_valid(): for i in 4: bij_een_lamp.call(i + 1)
		z._sta(hoe)
		return
	await z._ga(hoe, s, bij_een_lamp)

static func streep(wereld: Scherm, neus: Array, s := 1.2) -> void:
	var z := _hier(wereld)
	if z == null: return
	z._neus = Vector2(neus[0], neus[1])
	if Hoofd.rust or not z.is_inside_tree(): return
	var boom := z.get_tree()
	var t := z.create_tween()
	t.tween_method(z._zet_streep, 0.0, 1.0, 0.18)
	t.tween_interval(s)
	t.tween_method(z._zet_streep, 1.0, 0.0, 0.14)
	while is_instance_valid(z) and z.is_inside_tree() and t.is_running(): await boom.process_frame

func _zet_streep(w: float) -> void:
	_streep = w
	_boven.queue_redraw()

func _bouw() -> void:
	z_index = 1                                               # de zonnevlek ligt op de vloer, onder iedereen
	_laag.z_as_relative = false
	_laag.z_index = Z
	var m := ShaderMaterial.new()
	m.shader = SHADER
	var b: Array = _punten.get("baan", [[228, 108], [266, 108], [196, 332], [96, 332]])
	m.set_shader_parameter("baan", PackedVector2Array(b.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))))
	var o: Array = _punten.get("opening", [228, 108, 266, 214])
	m.set_shader_parameter("opening", Vector4(o[0], o[1], o[2], o[3]))
	_laag.material = m
	_laag.draw.connect(func() -> void: _laag.draw_rect(Rect2(0.0, -120.0, 270.0, 480.0), Color.WHITE))
	add_child(_laag)
	_boven.z_as_relative = false
	_boven.z_index = Z + 1
	_boven.draw.connect(_teken_boven)
	add_child(_boven)

func _sta(hoe: String) -> void:
	if _t != null: _t.kill()
	stand = hoe
	_kleur = KLEUR[hoe]
	_zon = 1.0 if hoe == "middag" else 0.0
	for i in 4: _zet_lamp(i, 1.0 if hoe == "aan" else 0.0)
	_ververs()

func _zet_lamp(i: int, w: float) -> void:
	_lampen[i] = w
	var id := "lamp_%d" % (i + 1)
	var beeld := id + ("#aan" if w > 0.5 else "#uit")
	if is_instance_valid(_wereld) and _wereld.dingen().has(id) and _wereld.ding(id)["naam"] != beeld: _wereld.zet_beeld(id, beeld)

func _ga(hoe: String, s: float, bij_een_lamp: Callable) -> void:
	if _t != null: _t.kill()
	var boom := get_tree()
	var van := _kleur
	var zon := _zon
	var lampen := _lampen.duplicate()
	var was := stand
	stand = hoe
	var klonk := [false, false, false, false]
	_t = create_tween()
	_t.tween_method(func(t: float) -> void:
		for i in 4:
			var w := clampf(t * 5.5 - i, 0.0, 1.0)
			_zet_lamp(i, lerpf(lampen[i], 1.0 if hoe == "aan" else 0.0, w if hoe == "aan" else minf(1.0, t * 3.0)))
			if hoe == "aan" and w > 0.5 and not klonk[i]:
				klonk[i] = true
				if bij_een_lamp.is_valid(): bij_een_lamp.call(i + 1)
		# gaan de lampen een voor een aan, dan trekt het donker pas weg als de laatste brandt
		_kleur = van.lerp(KLEUR[hoe], clampf(t * 5.5 - 3.6, 0.0, 1.0) / 1.0 if hoe == "aan" and was == "donker" else t)
		_zon = lerpf(zon, 1.0 if hoe == "middag" else 0.0, t)
		_ververs(), 0.0, 1.0, s)
	var ik := _t
	while is_instance_valid(self) and is_inside_tree() and ik.is_valid() and ik.is_running(): await boom.process_frame

## In het donker loopt het licht mee met wie er loopt. En gaat de deur open of dicht, dan verandert er iets op de vloer.
func _process(_delta: float) -> void:
	if _laag.visible: _licht_op()
	var dicht := not _beeld_van("deur") in ["", "deur#open"]
	if dicht != _deur_dicht:
		_deur_dicht = dicht
		queue_redraw()

func _ververs() -> void:
	_laag.visible = _kleur != Color.WHITE
	if _laag.visible: _licht_op()
	queue_redraw()
	_boven.queue_redraw()

func _beeld_van(id: String) -> String: return str(_wereld.ding(id)["naam"]) if is_instance_valid(_wereld) and _wereld.dingen().has(id) else ""

func _licht_op() -> void:
	var m := _laag.material as ShaderMaterial
	var l := PackedVector4Array()
	var donker := _kleur.r < 0.9
	var gordijn := _beeld_van("gordijn")
	if donker:
		var bollen: Array = _punten.get("lampen", [])
		for i in mini(4, bollen.size()): if _lampen[i] > 0.0: l.append(Vector4(bollen[i][0], bollen[i][1], LAMP, _lampen[i]))
		if _beeld_van("luiken") == "luiken#dicht" and not gordijn in ["gordijn#dicht", "gordijn#kier"]: for q: Array in _punten.get("sterren", []): l.append(Vector4(q[0], q[1], 13.0, 1.0))
		if _streep > 0.0: l.append(Vector4(_neus.x, _neus.y, 26.0, _streep))
		if is_instance_valid(_wereld):
			for n: Node2D in _wereld.dieren().values():
				if l.size() >= 14 or not n.visible: continue
				var v: Rect2 = n.vlak()
				l.append(Vector4(v.get_center().x, v.get_center().y, maxf(DIER[0], v.size.y * 0.8), DIER[1]))
	m.set_shader_parameter("aantal", l.size())
	l.resize(14)
	m.set_shader_parameter("lichten", l)
	m.set_shader_parameter("kleur", Vector3(_kleur.r, _kleur.g, _kleur.b))
	m.set_shader_parameter("deur", 1.0 if donker and _beeld_van("deur") == "deur#open" else 0.0)

# ------------------------------------------------------------------ de zon van de middag

## De zonnevlek op de vloer: het raam, schuin uitgerekt, met zijn kruis erin.
func _draw() -> void:
	if _deur_dicht: _geen_deurlicht()
	if _zon <= 0.0: return
	var q: Array = _punten.get("zonvlek", [[108, 286], [160, 286], [134, 330], [70, 330]])
	var a: Array[Vector2] = []
	for p: Array in q: a.append(Vector2(p[0], p[1]))
	for y in range(int(a[0].y), int(a[3].y)):
		var t := (y - a[0].y) / (a[3].y - a[0].y)
		var links := roundf(lerpf(a[0].x, a[3].x, t))
		var rechts := roundf(lerpf(a[1].x, a[2].x, t))
		if absf(t - 0.42) < 0.035: continue                     # het kruis van het raam
		var midden := roundf(lerpf(links, rechts, 0.5))
		var k := Color(ZON, 0.50 * _zon * (1.0 - t * 0.35))
		draw_rect(Rect2(links, y, midden - 1.0 - links, 1.0), k)
		draw_rect(Rect2(midden + 1.0, y, rechts - midden - 1.0, 1.0), k)

## Het daglicht op de vloer hoort bij het beeld van de plek. Is de deur dicht, dan ligt er hier een beetje schaduw overheen (dezelfde baan als `deurlicht` in zaal.gd van de kunst).
func _geen_deurlicht() -> void:
	var o: Array = _punten.get("opening", [223, 108, 268, 214])
	for s in 96:
		var links := roundf(o[0] - s * 1.25)
		draw_rect(Rect2(links, o[3] + s, roundf(o[2] - s * 0.85) - links, 1.0), Color(0.30, 0.18, 0.22, 0.20 * clampf((96.0 - s) / 52.0, 0.0, 1.0)))

## De baan door de lucht, van het raam naar de vlek; en de streep tussen het gordijn door.
func _teken_boven() -> void:
	if _zon > 0.0:
		var q: Array = _punten.get("zonvlek", [[108, 286], [160, 286], [134, 330], [70, 330]])
		var g: Array = _punten.get("glas", [142, 148, 186, 196])
		_baan(Vector2(g[0], g[2]), g[1], Vector2(q[3][0], q[2][0]), q[3][1], Color(ZON, 0.11 * _zon))
		_baan(Vector2(g[0] + 6, g[2] - 14), g[1], Vector2(q[3][0] + 14, q[2][0] - 16), q[3][1], Color(ZON, 0.07 * _zon))
	if _streep > 0.0:
		var g: Array = _punten.get("glas", [142, 148, 186, 196])
		var m: float = (g[0] + g[2]) * 0.5
		_baan(Vector2(m - 1, m + 2), g[1], Vector2(_neus.x - 6, _neus.x + 7), _neus.y, Color(1.0, 0.93, 0.70, 0.55 * _streep))

## Een schuine baan licht, rij voor rij. x en y van een Vector2 zijn hier links en rechts.
func _baan(boven: Vector2, y0: float, onder: Vector2, y1: float, k: Color) -> void:
	for y in range(int(y0), int(y1)):
		var t := (y - y0) / (y1 - y0)
		var links := roundf(lerpf(boven.x, onder.x, t))
		_boven.draw_rect(Rect2(links, y, roundf(lerpf(boven.y, onder.y, t)) - links, 1.0), k)
