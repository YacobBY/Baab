# SPDX-License-Identifier: GPL-3.0-or-later
class_name Torenlicht
extends Node2D
## Het donker boven in de toren: een laag over de plek, met rondjes licht. De letters op de borden liggen erboven: hang ze dus pas op als je het bord ziet.
##   var l := Torenlicht.zet(r.wereld, 1.0)      1 = de laatste trap (donker, maar je ziet nog waar alles is), 0.3 = de avond bij de deur, 0 = geen laag
##   l.lamp("bord", Vector2(218, 119), 60.0, 0.9)      een rondje licht erbij, langzaam. l.lamp("bord", ..., 0.0) = weer uit        l.volg(zafir, 90.0)      dit licht vliegt mee
## Wie er staat heeft zelf een beetje licht (het lampje in je tas), anders zoek je hem.

const NAAM := "torenlicht"
const SHADER := preload("res://plekken/lampdeur/torenlicht.gdshader")
const Z := 2990                          ## boven alles wat er staat, onder de letters op de borden (Opschrift: 3000)
const DONKER := Color(0.34, 0.33, 0.52)
const GLOED := Color(1.0, 0.95, 0.82)
const DIER := [46.0, 0.75]               ## het licht om wie er staat: straal, en hoe sterk
const MEEST := 12

var hoe := 0.0
var lampen := {}                         ## naam -> [punt, straal, hoe sterk nu, hoe sterk straks]
var _wereld: Scherm
var _mee: Node2D
var _mee_straal := 80.0
var _tijd := 0.0

static func hier(wereld: Scherm) -> Torenlicht: return wereld.toneel().get_node_or_null(NAAM) as Torenlicht if wereld != null and is_instance_valid(wereld) else null

static func zet(wereld: Scherm, t: float) -> Torenlicht:
	if wereld == null or not is_instance_valid(wereld): return null
	var z := hier(wereld)
	if z == null:
		z = Torenlicht.new()
		z.name = NAAM
		z._wereld = wereld
		z.z_index = Z
		var m := ShaderMaterial.new()
		m.shader = SHADER
		z.material = m
		wereld.toneel().add_child(z)
	z.hoe = clampf(t, 0.0, 1.0)
	z.visible = z.hoe > 0.001
	z._licht_op()
	return z

func lamp(naam: String, punt: Vector2, straal: float, sterk := 1.0) -> void:
	lampen[naam] = [punt, straal, sterk if Hoofd.rust else lampen.get(naam, [punt, straal, 0.0])[2], sterk]
	_licht_op()

func volg(wie: Node2D, straal := 80.0) -> void:
	_mee = wie
	_mee_straal = straal

func _draw() -> void: draw_rect(Rect2(0.0, -120.0, 270.0, 480.0), Color.WHITE)

func _process(delta: float) -> void:
	_tijd += delta
	for n: String in lampen: lampen[n][2] = move_toward(lampen[n][2], lampen[n][3], delta * 1.6)
	if visible: _licht_op()

func _licht_op() -> void:
	var l := PackedVector4Array()
	var flakker := 0.0 if Hoofd.rust else 2.5 * sin(_tijd * 4.3) * sin(_tijd * 1.7)
	if is_instance_valid(_mee) and _mee.is_inside_tree(): l.append(Vector4(_mee.position.x, _mee.position.y, _mee_straal + flakker, 1.0))
	for q: Array in lampen.values(): if q[2] > 0.01 and l.size() < MEEST: l.append(Vector4(q[0].x, q[0].y, q[1] + flakker, q[2]))
	if is_instance_valid(_wereld):
		for n: Node2D in _wereld.dieren().values():
			if l.size() >= MEEST or not n.visible: continue
			var v: Rect2 = n.vlak()
			l.append(Vector4(v.get_center().x, v.get_center().y, maxf(DIER[0], v.size.y * 0.85), DIER[1]))
	var m := material as ShaderMaterial
	m.set_shader_parameter("aantal", l.size())
	l.resize(MEEST)
	m.set_shader_parameter("lichten", l)
	var k := Color.WHITE.lerp(DONKER, hoe)
	var g := Color.WHITE.lerp(GLOED, hoe)
	m.set_shader_parameter("kleur", Vector3(k.r, k.g, k.b))
	m.set_shader_parameter("gloed", Vector3(g.r, g.g, g.b))
