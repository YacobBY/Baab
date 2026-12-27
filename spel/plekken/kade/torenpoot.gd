# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Het cadeau komt aan bij de toren (docs/VERHAAL-5.md, hoofdstukje 5, stap 4): het raam van dichtbij, een pakje dat van onderen aan komt hupsen, en een poot die het naar binnen trekt. De muur en het raam
## zijn die van verhaal 3 (plekken/dak/torenraam.gd), de poot staat in beeld/figuren11.
##   const Torenpoot := preload("res://plekken/kade/torenpoot.gd")
##   await Torenpoot.speel(r)      het beeld gaat naar de toren, en komt terug op de kade
## Zolang het er is doet een tik niets.

const TOP := 60.0                      ## zoals in torenraam.gd: hier begint de muur met het raam, en erboven en eronder steeds een strook van STROOK rijen
const STROOK := 48.0
const VOET := Vector2(128, 172)        ## midden op de vensterbank
const HAND: Array[Vector2] = [Vector2(12, 12), Vector2(27, 18), Vector2(57, 43)]      ## hier hangt het pakje aan zijn poot, bij poot 0, 1 en 2: midden onder, vanaf VOET
const NEUS := VOET + Vector2(57, 43)   ## en zo hoog tilt Dana het
const KOMT_S := 0.5

var r: Regie
var poot := -1                         ## -1 = nog binnen
var pakje := Vector2.INF
var schim := 0.0

static func speel(regie: Regie) -> void:
	if not regie.op_plek(): return
	var t: Control = load("res://plekken/kade/torenpoot.gd").new()
	t.r = regie
	t.name = "torenpoot"
	t.z_index = 4010
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.position = Vector2(0, -180)
	t.size = Vector2(270, 720)
	regie.zoom("toren")
	await regie.pauze(1.0)
	if not regie.op_plek():
		t.free()
		return
	regie.wereld.toneel().add_child(t)
	regie.zoom("")                     # achter het raam gaat het beeld vast terug: dan past het op elk scherm
	await t._zacht(0.0, 1.0)
	if t.is_inside_tree(): await t._gebeurt()
	if t.is_inside_tree(): await t._zacht(1.0, 0.0)
	if is_instance_valid(t): t.queue_free()

func _gebeurt() -> void:
	r.hoor("krabbelt", -10.0)
	await _loop(0.5, func(q: float) -> void: schim = q)
	r.hoor("plonsje", -4.0)
	for hoog: float in [0.45, 1.0]:                          # Dana gooit het op: een keer net niet, en dan wel
		if hoog == 1.0:
			r.hoor("dolfijn_kek", -8.0)
			_strek(1)
			await r.pauze(0.25)
			_strek(2)
		var onder := NEUS + Vector2(0, 190)
		await _loop(0.7 if hoog < 1.0 else 0.55, func(q: float) -> void: pakje = onder.lerp(NEUS, hoog * (sin(q * PI) if hoog < 1.0 else sin(q * PI * 0.5))))
		if not is_inside_tree() or r.gestopt: return
	r.hoor("plop")
	await r.pauze(0.45)
	for i: int in [1, 0]:
		var van := pakje
		_strek(i)
		await _loop(0.3, func(q: float) -> void: pakje = van.lerp(VOET + HAND[i], q))
		await r.pauze(0.12)
		if not is_inside_tree() or r.gestopt: return
	poot = -1
	pakje = Vector2.INF
	r.hoor("klop", -4.0)
	queue_redraw()
	await r.pauze(0.5)
	r.hoor("papier", -10.0)
	await r.pauze(0.6)
	r.hoor("belletje_klein")
	await r.pauze(0.9)

func _strek(i: int) -> void:
	poot = i
	if i > 0: r.hoor("krabbelt", -14.0)
	queue_redraw()

func _loop(s: float, f: Callable) -> void:
	if Hoofd.rust:
		f.call(1.0)
		queue_redraw()
		return
	var t := create_tween()
	t.tween_method(func(q: float) -> void:
		f.call(q)
		queue_redraw(), 0.0, 1.0, s)
	await r.tot(func() -> bool: return not t.is_running(), s + 1.0)

func _zacht(van: float, naar: float) -> void:
	modulate.a = van
	await _loop(KOMT_S, func(q: float) -> void: modulate.a = lerpf(van, naar, q))

func _teken(naam: String, p: Vector2, tint := Color.WHITE, van := "dak") -> void:
	var q: Platen.Plaat = Platen.ding(van, naam) if van != "figuren" else Platen.plaat("figuren", naam)
	if q != null: draw_texture(q.tex, (p - position + q.schuif).round(), tint)

func _draw() -> void:
	_teken("torenraam#binnen", Vector2(0, TOP))
	if schim > 0.0: _teken("torenraam#schim2", VOET + Vector2(0, 3), Color(1, 1, 1, schim))
	_teken("torenraam", Vector2(0, TOP))
	var muur := Platen.ding("dak", "torenwand")
	for i in range(-5, 11): if i < 0 or i > 2: draw_texture(muur.tex, Vector2(0, TOP + i * STROOK) - position)
	_teken("torenraam#gloed", Vector2(0, TOP))
	if pakje.is_finite(): _teken("pakje5", pakje, Color.WHITE, "kade")
	if poot >= 0: _teken("schildpad/poot_groot#%d" % poot, VOET, Color.WHITE, "figuren")
