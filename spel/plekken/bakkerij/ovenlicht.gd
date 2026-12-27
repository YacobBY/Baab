# SPDX-License-Identifier: GPL-3.0-or-later
class_name Ovenlicht
extends Node2D
## Het licht in de bakkerij: een donkere laag over de plek, met een warme gloed om de oven die zacht flakkert. De letters op de borden liggen erboven, en blijven dus goed te zien.
##   Ovenlicht.zet(r.wereld, 0.0)                in de functie van de plek, elke keer. 0 = het eind van de middag, 1 = donker, en alleen de oven gloeit nog
##   await Ovenlicht.naar(r.wereld, 1.0, 3.0)    langzaam erheen, in zoveel tellen
## Wie er staat krijgt een beetje licht mee, anders zoek je hem. Waar het vuur zit staat in bakkerij.json (`vuur`).

const NAAM := "ovenlicht"
const SHADER := preload("res://plekken/bakkerij/ovenlicht.gdshader")
const Z := 2990                          ## boven alles wat er staat, onder de letters op de borden (Opschrift: 3000)
const DONKER := Color(0.40, 0.33, 0.52)
const STRAAL := 196.0                    ## zo ver komt de gloed
const DIER := [40.0, 0.34]               ## het licht om wie er staat: straal, en hoe sterk

var hoe := 0.0:
	set(w):
		hoe = w
		visible = w > 0.001
		if visible: _licht_op()
var _wereld: Scherm
var _vuur := Vector2(37, 194)
var _tijd := 0.0

static func _hier(wereld: Scherm) -> Ovenlicht: return wereld.toneel().get_node_or_null(NAAM) if wereld != null and is_instance_valid(wereld) else null

static func zet(wereld: Scherm, t: float) -> Ovenlicht:
	if wereld == null or not is_instance_valid(wereld): return null
	var z := _hier(wereld)
	if z == null:
		z = Ovenlicht.new()
		z.name = NAAM
		z._wereld = wereld
		var v: Array = Platen.punten(str(wereld.plek.get("id", ""))).get("vuur", [37, 194])
		z._vuur = Vector2(v[0], v[1])
		z.z_index = Z
		var m := ShaderMaterial.new()
		m.shader = SHADER
		z.material = m
		wereld.toneel().add_child(z)
	z.hoe = clampf(t, 0.0, 1.0)
	return z

static func naar(wereld: Scherm, t: float, s := 3.0) -> void:
	var z := _hier(wereld)
	if z == null: z = zet(wereld, 0.0)
	if z == null: return
	if Hoofd.rust or s <= 0.0 or not z.is_inside_tree():
		z.hoe = t
		return
	var boom := z.get_tree()
	var tw := z.create_tween()
	tw.tween_property(z, "hoe", t, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	while is_instance_valid(z) and z.is_inside_tree() and tw.is_running(): await boom.process_frame      # gaat het kind intussen weg, dan wacht hier niemand meer

func _draw() -> void: draw_rect(Rect2(0.0, -120.0, 270.0, 480.0), Color.WHITE)

func _process(delta: float) -> void:
	_tijd += delta
	if visible: _licht_op()

func _licht_op() -> void:
	var m := material as ShaderMaterial
	var flakker := 0.0 if Hoofd.rust else 5.0 * sin(_tijd * 5.1) * sin(_tijd * 1.9)
	var l := PackedVector4Array([Vector4(_vuur.x, _vuur.y, STRAAL + flakker, 1.0)])
	if is_instance_valid(_wereld):
		for n: Node2D in _wereld.dieren().values():
			if l.size() >= 8 or not n.visible: continue
			var v: Rect2 = n.vlak()
			l.append(Vector4(v.get_center().x, v.get_center().y, maxf(DIER[0], v.size.y * 0.8), DIER[1]))
	m.set_shader_parameter("aantal", l.size())
	l.resize(8)
	m.set_shader_parameter("lichten", l)
	var k := Color.WHITE.lerp(DONKER, hoe)
	m.set_shader_parameter("kleur", Vector3(k.r, k.g, k.b))
	m.set_shader_parameter("gloed", Vector3(1.0, lerpf(1.0, 0.86, hoe), lerpf(1.0, 0.66, hoe)))
