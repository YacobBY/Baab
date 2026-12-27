# SPDX-License-Identifier: GPL-3.0-or-later
class_name Dageraad
extends Node2D
## De nacht voor de bakker, die langzaam dag wordt (docs/VERHAAL-5.md, hoofdstukje 1). De plek zelf is een beeld, bij dag; dit legt er een donkere laag overheen, onder de letters op de borden, en tekent zelf de lucht:
## sterren, dan roze, dan de zon.
##   Dageraad.zet(r.wereld, 0.0)                    in de functie van de plek, elke keer. 0 = nacht, 0.35 = diep blauw met een streep lila, 0.6 = roze, 0.8 = de zon komt op, 1 = dag
##   await Dageraad.naar(r.wereld, 0.35, 4.0)       zacht erheen, in zoveel tellen; zonder await gaat het verhaal gewoon verder
##   Dageraad.nu(r.wereld) -> float
## Wat licht geeft kijkt hij af van de plek: de streep onder het dichte luik, het open luik, de open deur. Wie er staat krijgt een beetje licht mee, anders zoek je hem. De punten staan in bakker.json (`licht`, `daklijn`).

const NAAM := "dageraad"
const SHADER := preload("res://plekken/bakker/dageraad.gdshader")
const Z := 2990                          ## boven alles wat er staat, onder de letters op de borden (Opschrift: 3000)
const TIJD: Array[float] = [0.0, 0.35, 0.6, 0.8, 1.0]
const TINT: Array[Color] = [Color(0.38, 0.43, 0.70), Color(0.52, 0.54, 0.80), Color(0.82, 0.74, 0.86), Color(1.0, 0.92, 0.86), Color(1.0, 1.0, 1.0)]
const WARM: Array[Color] = [Color(1.0, 0.92, 0.76), Color(1.0, 0.93, 0.80), Color(1.0, 0.95, 0.86), Color(1.0, 0.97, 0.92), Color(1.0, 1.0, 1.0)]
## De lucht, van boven naar de zee. De laatste rij is die van de plek zelf (HEMEL in achter.gd van de kunst): gaat deze laag weg, dan verspringt er niets.
const LUCHT := [
	[Color("#1B2350"), Color("#202A5B"), Color("#263166"), Color("#2D3A72"), Color("#35437D"), Color("#3E4D88"), Color("#475891"), Color("#526499")],
	[Color("#2A3870"), Color("#33437F"), Color("#3F4F8D"), Color("#515C9A"), Color("#6A6AA5"), Color("#8878AE"), Color("#AB88B2"), Color("#CE9AB2")],
	[Color("#5D7DB8"), Color("#7189C0"), Color("#8A95C6"), Color("#A7A0C8"), Color("#C8AAC4"), Color("#E6B3BA"), Color("#F8BFAD"), Color("#FFD0A6")],
	[Color("#7FB4E0"), Color("#90BDE2"), Color("#A5C7E2"), Color("#BDD0DF"), Color("#D8D8D6"), Color("#F0DCC6"), Color("#FCE0B4"), Color("#FFE8AC")],
	[Color("#86C6EE"), Color("#93CDEF"), Color("#A3D5F0"), Color("#B6DEF1"), Color("#CAE7EF"), Color("#DEEEE6"), Color("#F0F1D8"), Color("#FDF0CB")]]
const EINDER := 150
const STAP := 3                          ## zoveel rijen hebben samen een tint: dan blijft het pixelwerk
const DIER := [46.0, 0.46]               ## het licht om wie er staat: straal, en hoe sterk
const STERREN := 54

var hoe := 0.0:
	set(w):
		hoe = clampf(w, 0.0, 1.0)
		_ververs()
var _punten := {}
var _daklijn: Array = [[0, 270, 66]]     ## [van, tot, rij]: tussen deze kolommen begint het huis (of de zee) op deze rij
var _wereld: Scherm
var _laag := Node2D.new()                ## de donkere laag zelf
var _t: Tween

static func _hier(wereld: Scherm) -> Dageraad: return wereld.toneel().get_node_or_null(NAAM) if wereld != null and is_instance_valid(wereld) else null
static func nu(wereld: Scherm) -> float:
	var z := _hier(wereld)
	return z.hoe if z != null else 1.0

static func zet(wereld: Scherm, t: float) -> Dageraad:
	if wereld == null or not is_instance_valid(wereld): return null
	var z := _hier(wereld)
	if z == null:
		z = Dageraad.new()
		z.name = NAAM
		z._wereld = wereld
		z._punten = Platen.punten(str(wereld.plek.get("id", "")))
		z._daklijn = z._punten.get("daklijn", z._daklijn)
		z._bouw()
		var toneel: Node2D = wereld.toneel()
		toneel.add_child(z)
		var op := 0                                          # op de lucht, en achter alles wat ervoor staat
		for n: String in ["_achter", "_boven"]: if wereld.get(n) is Node: op = maxi(op, (wereld.get(n) as Node).get_index() + 1)
		toneel.move_child(z, op)
	if z._t != null: z._t.kill()
	z.hoe = t
	return z

static func naar(wereld: Scherm, t: float, s := 3.0) -> void:
	var z := _hier(wereld)
	if z == null: z = zet(wereld, t)
	if z == null: return
	if z._t != null: z._t.kill()
	if Hoofd.rust or s <= 0.0 or not z.is_inside_tree():
		z.hoe = t
		return
	var boom := z.get_tree()
	z._t = z.create_tween()
	z._t.tween_property(z, "hoe", t, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var ik := z._t
	while is_instance_valid(z) and z.is_inside_tree() and ik.is_valid() and ik.is_running(): await boom.process_frame

func _bouw() -> void:
	_laag.z_as_relative = false
	_laag.z_index = Z
	var m := ShaderMaterial.new()
	m.shader = SHADER
	_laag.material = m
	# onder de daklijn: de lucht kleurt deze laag niet, want die tekent hij zelf
	_laag.draw.connect(func() -> void: for q: Array in _daklijn: _laag.draw_rect(Rect2(q[0], q[2], q[1] - q[0], 360.0 - q[2]), Color.WHITE))
	add_child(_laag)

## Een rij kleuren, tussen de standen in.
static func _tussen(rij: Array[Color], t: float) -> Color:
	for i in TIJD.size() - 1: if t <= TIJD[i + 1]: return rij[i].lerp(rij[i + 1], (t - TIJD[i]) / (TIJD[i + 1] - TIJD[i]))
	return rij[-1]

func _ververs() -> void:
	visible = hoe < 1.0
	_licht_op()
	queue_redraw()

func _process(_delta: float) -> void: if visible: _licht_op()

func _beeld_van(id: String) -> String: return str(_wereld.ding(id)["naam"]) if is_instance_valid(_wereld) and _wereld.dingen().has(id) else ""

## De toren steekt boven de daklijn uit, en de bloempot vooraan ligt boven alles: die krijgen hun donker zelf. De lichtjes om de toren niet, want die geven licht.
func _ver_weg(k: Color) -> void:
	if not is_instance_valid(_wereld): return
	if _wereld.dingen().has("toren"): (_wereld.ding("toren")["s"] as CanvasItem).modulate = k
	if _wereld.get("_voor") is CanvasItem: (_wereld.get("_voor") as CanvasItem).modulate = k

func _licht_op() -> void:
	var m := _laag.material as ShaderMaterial
	var tint := _tussen(TINT, hoe)
	var warm := _tussen(WARM, hoe)
	_ver_weg(tint)
	var p: Dictionary = _punten.get("licht", {})
	var l := PackedVector4Array()
	var luik := _beeld_van("luik")
	var open := luik in ["luik#open", "luik#half"]
	if open: for q: Array in p.get("luik", []): l.append(Vector4(q[0], q[1], q[2], q[3]))
	else: for q: Array in p.get("kier", []): l.append(Vector4(q[0], q[1], q[2], q[3]))
	var deur := _beeld_van("deur") in ["deur#open", "deur#kier"]
	if deur: for q: Array in p.get("deur", []): l.append(Vector4(q[0], q[1], q[2], q[3]))
	if is_instance_valid(_wereld):
		for n: Node2D in _wereld.dieren().values():
			if l.size() >= 12 or not n.visible: continue
			var v: Rect2 = n.vlak()
			l.append(Vector4(v.get_center().x, v.get_center().y, maxf(DIER[0], v.size.y * 0.8), DIER[1]))
	m.set_shader_parameter("aantal", mini(12, l.size()))
	l.resize(12)
	m.set_shader_parameter("lichten", l)
	m.set_shader_parameter("kleur", Vector3(tint.r, tint.g, tint.b))
	m.set_shader_parameter("warm", Vector3(warm.r, warm.g, warm.b))
	var o: Array = p.get("opening", [82, 126, 202, 206])
	var d: Array = p.get("gang", [11, 156, 67, 258])
	var weg := Vector4(0, 0, 0, 0)
	m.set_shader_parameter("vakken", PackedVector4Array([Vector4(o[0], o[1], o[2], o[3]) if luik == "luik#open" else Vector4(o[0], o[3] - 6, o[2], o[3] + 1) if not open else weg, Vector4(d[0] + 13, d[1] + 12, d[2] - 1, d[3]) if deur and _beeld_van("deur") == "deur#open" else weg]))
	var s: Array = p.get("streep", [142, 206, 57, 90])
	m.set_shader_parameter("streep", Vector4(s[0], s[1], s[2], s[3]) if not open else weg)

# ------------------------------------------------------------------ de lucht

func _draw() -> void:
	if hoe >= 1.0: return
	var i := 0
	while i < TIJD.size() - 2 and hoe > TIJD[i + 1]: i += 1
	var u := (hoe - TIJD[i]) / (TIJD[i + 1] - TIJD[i])
	for y in range(-120, EINDER, STAP):
		var t := clampf(0.6 + 7.2 * maxf(0.0, y) / EINDER, 0.0, 7.0)
		var a := int(t)
		var k: Color = (LUCHT[i][a] as Color).lerp(LUCHT[i + 1][a], u)
		for q: Array in _daklijn: if y < q[2]: draw_rect(Rect2(q[0], y, q[1] - q[0], minf(STAP, q[2] - y)), k)
	var ster := clampf(1.0 - hoe / 0.55, 0.0, 1.0)
	if ster > 0.0:
		for n in STERREN:
			var x := floorf(_toeval(n, 1) * 270.0)
			var y := floorf(_toeval(n, 2) * 215.0) - 118.0
			if x > 138.0 and x < 188.0 and y < 56.0 or not _boven_dak(x, y): continue      # daar hangt de rook
			draw_rect(Rect2(x, y, 1, 1), Color(1.0, 0.97, 0.85, ster * (0.95 if n % 3 == 0 else 0.5)))
			if n % 9 == 0: for d: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: draw_rect(Rect2(x + d.x, y + d.y, 1, 1), Color(1.0, 0.97, 0.85, ster * 0.35))
	# de zon komt naast de toren uit zee
	var z: Array = _punten.get("zon", [224, 160, 108])
	var op := clampf((hoe - 0.55) / 0.45, 0.0, 1.0)
	if op > 0.0:
		var m := Vector2(z[0], roundf(lerpf(z[1], z[2], op)))
		var weg := clampf((1.0 - hoe) / 0.12, 0.0, 1.0)       # en is het dag, dan is hij te licht om naar te kijken
		for r: Array in [[24.0, 0.16], [16.0, 0.26]]: _schijf(m, r[0], Color(1.0, 0.93, 0.62, r[1] * weg))
		_schijf(m, 8.4, Color(Color("#FFF6CE"), weg))

static func _toeval(n: int, wat: int) -> float:
	var q := sin(n * 127.1 + wat * 311.7) * 43758.5453
	return q - floorf(q)

func _boven_dak(x: float, y: float) -> bool: return _daklijn.any(func(q: Array) -> bool: return x >= q[0] and x < q[1] and y < q[2] - 6)

## Een schijf in kunstpixels, tot aan de zee en tot aan het huis.
func _schijf(m: Vector2, straal: float, k: Color) -> void:
	for j in range(-ceili(straal), ceili(straal) + 1):
		if absf(j) > straal or m.y + j >= EINDER: continue
		var half := roundf(sqrt(straal * straal - j * j))
		var links := maxf(m.x - half, float(_daklijn[-1][0]))
		draw_rect(Rect2(links, m.y + j, m.x + half + 1.0 - links, 1.0), k)
