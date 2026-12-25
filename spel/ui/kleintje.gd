# SPDX-License-Identifier: GPL-3.0-or-later
class_name Kleintje
extends Node2D
## Het kleintje van Waaw: een heel klein wormpje, dat ergens heen kruipt. De regie roept het aan:
##   await r.kleintje("tak", r.toeter_in_beeld(), true)      het laat zich van de tak zakken, kruipt over het leitje, en rolt zich boven de letter op tot een oe-krul, zo groot als een letter
##   await r.kleintje("plant_4", "hekje")                    het glijdt langs de plant naar beneden, en gaat op het hekje zitten
## Van en naar: een dier, een ding, een plant, een punt in kunstpixels, of iets op het scherm. Zit er op de plek al een ding `kleintje` op waar het heen gaat, dan kruipt het precies daarheen, en
## blijft het er (r.beeld("kleintje", "kleintje#0")). Een krul blijft nog even staan en verdwijnt dan zelf: intussen komt de gleuf.

const KRUIPT := 46.0                   ## eenheden per s, op gewone grootte
const ZAKT := 150.0
const STAP_S := 0.17                   ## s per beeldje
const GROOT := 96.0                    ## eenheden: zo hoog wordt de krul, dan is hij zo groot als een letter
const DICHTBIJ := 2.0                  ## op het leitje is alles groter: daar groeit het onderweg een beetje mee

var r: Regie
var _beeld := "0"
var _draad := Vector2.INF              ## hier hangt het aan: een draadje van zijde, als een rupsje dat zich laat zakken
var _t := 0.0
var _loopt := false
var _maat := 1.0

static func kruip(r_: Regie, van: Variant, waarheen: Variant, krult: bool) -> void:
	var a := _punt(r_, van, true)
	var b := _punt(r_, waarheen, false)
	if a == Vector2.INF or b == Vector2.INF:
		push_error("kleintje: ik weet niet waar '%s' of '%s' is" % [van, waarheen])
		return
	var blijft := not krult and _zit_op(r_, waarheen)
	if not Hoofd.rust:
		var k := Kleintje.new()
		k.r = r_
		r_._boven.add_child(k)
		await k._ga(a, b, van is String and van.begins_with("plant_"), DICHTBIJ if waarheen is Control else 1.0)
		if krult and is_instance_valid(k) and not r_.gestopt: await k._rol_op((waarheen.vlak if waarheen is Toeter else waarheen).get_global_rect().grow(-10.0) if waarheen is Control else Rect2(Vector2.ZERO, Vector2(r_.wereld.size.x, r_.paneel.position.y)))
		if is_instance_valid(k) and (not krult or r_.gestopt): k.queue_free()
	if blijft: r_.beeld("kleintje", "kleintje#0")

## Waar iets is, op het scherm. Van een ding of een dier is dat de bovenkant; van een plant zijn kop; van de toeter de plek boven de letter op het leitje.
static func _punt(r_: Regie, wat: Variant, begin: bool) -> Vector2:
	var w := r_.wereld
	if wat is Vector2: return w.op_scherm(wat)
	if wat is Control: return _op_het_leitje(wat) if wat is Toeter and wat.vlak.bord != null else wat.get_global_rect().get_center()
	var naam := str(wat)
	if naam.begins_with("plant_"):
		var p: Dictionary = r_.punten.get("planten", {}).get(naam.trim_prefix("plant_"), {})
		return w.op_scherm(Vector2(p["voet"][0], p["voet"][1] - float(p["hoog"]))) if p.has("voet") else Vector2.INF
	var n: Node2D = w.dier(naam)
	if n != null: return w.op_scherm(Vector2(n.vlak().get_center().x, n.vlak().position.y + 6.0))
	if not begin and _zit_op(r_, naam): return w.op_scherm(w.ding_px("kleintje"))
	var d: Rect2 = w.vlak_van(naam)
	if not d.has_area(): return w.op_scherm(w.ding_px(naam)) if not w.ding(naam).is_empty() else Vector2.INF      # het is er nu even niet: dan waar het hoort
	return w.op_scherm(Vector2(d.get_center().x, d.position.y + (d.size.y * 0.5 if begin else 0.0)))

## Midden op de plek waar het klinkerteken boven de letter komt.
static func _op_het_leitje(t: Toeter) -> Vector2:
	var b: TekenBord = t.vlak.bord
	if b._s == null or not b.heeft_streepje(0): return b.vak(0).get_center() - Vector2(0.0, b.vak(0).size.y * 0.5 + 8.0)
	return b.get_global_transform() * ((b._doel + b._s.vlak_streepje(0).get_center() * b._maat) * PixelVak.PX)

## Zit het ding `kleintje` van deze plek op dit ding, of is het dat zelf?
static func _zit_op(r_: Regie, wat: Variant) -> bool:
	if not wat is String or r_.wereld.ding("kleintje").is_empty(): return false
	return wat == "kleintje" or not r_.wereld.ding(wat).is_empty() and r_.wereld.vlak_van(wat).grow(10.0).has_point(r_.wereld.ding_px("kleintje"))

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 60

## Eerst recht naar beneden of omhoog (aan een draadje, of langs zijn plant), en dan kruipend opzij.
func _ga(a: Vector2, b: Vector2, langs_iets: bool, groter: float) -> void:
	_maat = r.wereld.maat()
	position = a
	var kant := -1.0 if b.x > a.x else 1.0
	scale = Vector2(kant, 1.0)
	create_tween().tween_property(self, "scale", Vector2(kant, 1.0) * groter, 0.8)
	var hoek := Vector2(a.x, b.y)
	if absf(b.y - a.y) > 6.0:
		if not langs_iets: _draad = a if b.y > a.y else hoek      # het laat zich zakken aan een draadje, of trekt zich eraan op
		_loopt = b.y < a.y
		_beeld = "1" if _draad != Vector2.INF else "0"
		rotation = (PI * 0.5 if b.y > a.y else -PI * 0.5) * (1.0 if scale.x < 0.0 else -1.0) if langs_iets or b.y < a.y else 0.0
		var t := create_tween()
		if not _loopt: Geluid.speel("glijdt", -7.0)          # naar beneden gaat het vanzelf: wiie
		t.tween_property(self, "position", hoek, clampf(absf(b.y - a.y) / ZAKT, 0.5, 1.8)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await r.tot(func() -> bool: return not t.is_running(), 2.5)
	_draad = Vector2.INF
	rotation = 0.0
	_loopt = true
	var s := clampf(absf(b.x - hoek.x) / (KRUIPT * _maat * groter), 0.3, 3.0)
	var t2 := create_tween()
	t2.tween_property(self, "position", b, s)
	await r.tot(func() -> bool: return not t2.is_running(), s + 1.0)
	_loopt = false
	_beeld = "0"

## Het rolt zich op, en wordt zo groot als een letter; daarna komt de gleuf, en is het weg. `binnen`: hier blijft het in.
func _rol_op(binnen: Rect2) -> void:
	Geluid.toon("tinkel", 5, -10.0)
	_beeld = "krul0"
	var m := absf(scale.y)
	scale = Vector2(m, m)
	var hoog := Platen.plaat("spul", "kleintje#krul1").maat().y * _maat
	var keer := GROOT / hoog
	var midden := position.y - hoog * m * 0.5
	var naar := Vector2(clampf(position.x, binnen.position.x + GROOT * 0.6, binnen.end.x - GROOT * 0.6), clampf(midden, binnen.position.y + GROOT * 0.5, maxf(binnen.position.y + GROOT * 0.5, binnen.end.y - GROOT * 0.5)) + GROOT * 0.5)
	var t := create_tween()
	t.tween_property(self, "scale", Vector2(1.15, 0.85) * m, 0.16)
	t.tween_callback(func() -> void: _beeld = "krul1")
	t.tween_property(self, "scale", Vector2(0.9, 1.25) * m, 0.12)
	t.tween_property(self, "scale", Vector2(m, m), 0.14)
	t.tween_interval(0.35)
	t.tween_callback(func() -> void: Geluid.speel("glinster", -8.0))
	t.tween_property(self, "scale", Vector2(keer, keer), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(self, "position", naar, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await r.tot(func() -> bool: return not t.is_running(), 2.5)
	var weg := create_tween()
	weg.tween_interval(0.6)
	weg.tween_property(self, "modulate:a", 0.0, 0.5)
	weg.tween_callback(queue_free)

func _process(delta: float) -> void:
	_t += delta
	if _loopt:
		var stap := str(int(_t / STAP_S) % 2)
		if stap == "1" and _beeld != "1": Geluid.toon("kruipt", int(_t / STAP_S / 2.0) % 2 * 3, -3.0)      # bij elke stap een pipje, om de beurt hoog en laag
		_beeld = stap
	queue_redraw()

func _draw() -> void:
	var q := Platen.plaat("spul", "kleintje#" + _beeld)
	if q == null: return
	if _draad != Vector2.INF: draw_line(Vector2.ZERO, (to_local(global_position + _draad - position)), Color(1, 1, 1, 0.55), 1.5)
	draw_texture_rect(q.tex, Rect2(q.schuif * _maat, q.maat() * _maat), false)
