# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## De bel op de berg van dichtbij (verhaal 5, hoofdstukje 2, stap 3). Hij komt over de plek heen, zo groot als het beeld. De wind duwt hem opzij tot hij schuin aan zijn balk hangt, en zo is hij de letter Djiem.
## De platen komen uit gereedschap/kunst/plekken/brug/groot.gd.
##   var b := await Ophaalbrug.bel(r)     hij hangt recht, en het beeld is er
##   await b.waait()                      de wind duwt hem opzij, en zo blijft hij hangen
##   await r.verschijn("djiem", "bel")    de letter ligt er precies overheen (brug.json: bel)
##   b.klepel_weg()                       het kind zet zijn lichtje straks zelf: de klepel is er zolang niet
##   b.schommelt()                        het lichtje is de klepel geworden: de klepel is terug, en zwaait zacht heen en weer
##   await b.dicht()                      weer naar de plek
## Een tik erop is een tik op `verrebel`.

const KOMT_S := 0.4
const HANGT := Vector2(104, 210)       ## hier hangt de klepel onder de rechte bel: die zit al in de plaat

var r: Regie
var stand := 0                         ## 0 = recht, 3 = schuin: de letter
var klepel := true                     ## te zien als hij schuin hangt
var _zwaait := false
var _t := 0.0

static func open(regie: Regie) -> Control:
	var b: Control = load("res://plekken/brug/belplaat.gd").new()
	b.r = regie
	b.name = "belplaat"
	b.z_index = 4010                    # voor alles op de plek, ook voor de letters op de borden, en achter een letter met ogen
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b.position = Vector2(-60, -130)
	b.size = Vector2(390, 640)
	if not regie.op_plek(): return b
	regie.hoor("wind_berg")
	regie.wereld.toneel().add_child(b)
	await b._zacht(0.0, 1.0)
	return b

func waait() -> void:
	if not is_inside_tree(): return
	r.hoor("wind_berg")
	for s: int in [1, 0, 1, 2, 1, 2, 3]:
		_zet(s)
		if s == 2: r.hoor("bel_dof")
		await r.pauze(0.2)
		if not is_inside_tree(): return
	_zet(3)

func _zet(s: int) -> void:
	stand = s
	queue_redraw()

func klepel_weg() -> void:
	klepel = false
	queue_redraw()

func schommelt() -> void:
	klepel = true
	_zwaait = true
	queue_redraw()

func dicht() -> void:
	if not is_inside_tree(): return
	await _zacht(1.0, 0.0)
	queue_free()

func _zacht(van: float, naar: float) -> void:
	modulate.a = naar
	if Hoofd.rust: return
	modulate.a = van
	var t := create_tween()
	t.tween_property(self, "modulate:a", naar, KOMT_S)
	await r.tot(func() -> bool: return not t.is_running(), 1.2)

func _process(delta: float) -> void:
	if not _zwaait or Hoofd.rust: return
	_t += delta
	queue_redraw()

func _gui_input(e: InputEvent) -> void: if Scherm.is_tik(e) and r.op_plek(): r.wereld.getikt.emit("verrebel")

func _teken(naam: String, p := Vector2.ZERO) -> void:
	var q: Platen.Plaat = Platen.ding("brug", naam)
	if q != null: draw_texture(q.tex, (p - position + q.schuif).round())

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#9CC3E8"))      # op een lange telefoon is er boven meer lucht, en onderaan meer gras
	draw_rect(Rect2(0, 329.0 - position.y, size.x, 200), Color("#6D9D79"))
	_teken("grootachter")
	_teken("grootbel#%d" % stand)
	if stand < 3 or not klepel: return
	var k: Array = Platen.punten("brug")["bel"]["klepel"]
	var op := Vector2(k[0], k[1])
	var haak := op + Vector2(-34, -24)                         # binnenin, tegen zijn rug
	op = haak + (op - haak).rotated(0.13 * sin(_t * 2.6))
	for i in 24:
		var q := (haak.lerp(op, i / 23.0) - position).round()
		draw_rect(Rect2(q - Vector2(1, 1), Vector2(3, 3)), Color("#633C40"))
	_teken("klepel", op)
