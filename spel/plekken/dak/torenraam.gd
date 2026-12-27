# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Het raam in de toren van dichtbij (docs/VERHAAL-3.md, hoofdstukje 5, stap 4). Vanaf het dak is het acht kunstpixels groot: te klein om iemand in te zien. Daarom gaat het beeld ernaartoe, en
## dan is het raam zo breed als een hand. De platen komen uit gereedschap/kunst/plekken/dak/torenraam.gd.
##   const Torenraam := preload("res://plekken/dak/torenraam.gd")
##   var t := await Torenraam.open(r)      op het dak: het beeld gaat naar de toren, en daar brandt licht
##   await t.schim()                       er komt iemand voor het licht langs, met een rond schild en een klein kopje. Hij duikt niet weg: hij blijft staan
##   await t.uit()                         het lichtje gaat uit
##   await t.dicht()                       terug naar het dak. In de toren is het nu donker: toren#0
## Op een lage tablet is de bovenkant van het dak niet te zien, en daar zou het raam zijn: dan zakt het zo ver als nodig (`omlaag`), ook als het toestel draait.
## Zolang het er is doet een tik niets: wat erachter ligt zie je niet. Het kleine raampje op het dak doet steeds mee. Vrij, dus ook zonder schim() of uit(): open, en dan dicht.

const TOP := 60.0                      ## hier begint de muur met het raam erin (TOP in de kunst); erboven en eronder steeds een strook van STROOK rijen
const STROOK := 48.0
const VOET := Vector2(128, 175)        ## daar staat hij, op de vensterbank
const VAN := Vector2(20, 175)          ## en daar komt hij vandaan: achter de muur
const LOOPT_S := 2.6
const KOMT_S := 0.5
const DONKER := Color(0.13, 0.15, 0.32)

var r: Regie
var licht := 1.0                       ## 0 = uit
var waar := VAN
var staat := false                     ## hij staat stil
var omlaag := 0.0                      ## kunstpixels
var _t := 0.0

static func open(regie: Regie) -> Control:
	var t: Control = load("res://plekken/dak/torenraam.gd").new()
	t.r = regie
	t.name = "torenraam"
	t.z_index = 4010                   # voor alles wat er op het dak staat en hangt
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.position = Vector2(0, -180)
	t.size = Vector2(270, 720)
	if not regie.op_plek(): return t
	regie.beeld("toren", "toren#licht")
	regie.zoom("toren")
	await regie.pauze(1.2)
	if not regie.op_plek(): return t
	regie.wereld.toneel().add_child(t)
	regie.zoom("")                     # achter het raam gaat het beeld vast terug: dan past het op elk scherm
	await t._zacht(0.0, 1.0)
	return t

func schim() -> void:
	if not is_inside_tree(): return
	r.beeld("toren", "toren#schim1")
	if Hoofd.rust: waar = VOET
	else:
		var stapjes := create_tween()                          # die stopt vanzelf als het raam weg is
		for i in 4:
			stapjes.tween_interval(0.3 if i == 0 else LOOPT_S / 4.0)
			stapjes.tween_callback(r.hoor.bind("krabbelt", -16.0))
		var t := create_tween()
		t.tween_property(self, "waar", VOET, LOOPT_S).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		await r.tot(func() -> bool: return not t.is_running(), LOOPT_S + 1.0)
	staat = true
	r.beeld("toren", "toren#schim2")
	queue_redraw()
	await r.pauze(0.8)

func uit() -> void:
	if not is_inside_tree(): return
	r.beeld("toren", "toren#0")
	r.hoor("vuur_uit", -10.0)
	if Hoofd.rust: licht = 0.0
	else:
		var t := create_tween()
		t.tween_property(self, "licht", 0.0, 0.7)
		await r.tot(func() -> bool: return not t.is_running(), 1.5)
	queue_redraw()
	await r.pauze(0.5)

func dicht() -> void:
	if not is_inside_tree(): return
	r.beeld("toren", "toren#0")
	await _zacht(1.0, 0.0)
	queue_free()

func _zacht(van: float, naar: float) -> void:
	modulate.a = naar
	if Hoofd.rust: return
	modulate.a = van
	var t := create_tween()
	t.tween_property(self, "modulate:a", naar, KOMT_S)
	await r.tot(func() -> bool: return not t.is_running(), 1.5)

## De rij waar het raam begint, met zijn lijst: die moet te zien zijn.
func _bovenkant() -> float: return 84.0

func _process(delta: float) -> void:
	if is_instance_valid(r) and r.op_plek(): omlaag = maxf(0.0, roundf(r.wereld.zicht().position.y - _bovenkant()))
	_t += delta
	queue_redraw()

func _teken(naam: String, p: Vector2, tint := Color.WHITE) -> void:
	var q: Platen.Plaat = Platen.ding("dak", naam)
	if q != null: draw_texture(q.tex, (p + Vector2(0, omlaag) - position + q.schuif).round(), tint)

func _draw() -> void:
	var flakkert := 1.0 if Hoofd.rust else 0.97 + 0.03 * sin(_t * 5.3) * sin(_t * 2.1)
	_teken("torenraam#binnen", Vector2(0, TOP), DONKER.lerp(Color.WHITE, licht * flakkert))
	if waar != VAN:
		var beeld := 2 if staat else int(_t * 3.2) % 2
		_teken("torenraam#schim%d" % beeld, waar, Color(1, 1, 1, licht))
	_teken("torenraam", Vector2(0, TOP))
	var muur := Platen.ding("dak", "torenwand")
	for i in range(-5, 11): if i < 0 or i > 2: draw_texture(muur.tex, Vector2(0, TOP + omlaag + i * STROOK) - position)
	_teken("torenraam#gloed", Vector2(0, TOP), Color(1, 1, 1, licht * flakkert))
