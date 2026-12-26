# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Je eigen bed van dichtbij, aan het eind van verhaal 3 (docs/VERHAAL-3.md, hoofdstukje 5). Het deurtje van de bedstee gaat open, en je kijkt naar binnen: een groot kussen en een heel klein
## kussen. Later liggen jij en Stip eronder. De platen komen uit gereedschap/kunst/plekken/werkplaats/bed.gd.
##   const Bed := preload("res://plekken/werkplaats/bed.gd")
##   var b := await Bed.open(r, "krab")      in de werkplaats: het deurtje open, en het bed komt naar je toe. "krab" = zijn lantaarntje hangt erin, "meeuw" = haar veer ligt op het kleine kussen, "" = geen van beide
##   await b.erin()                          jullie kruipen erin, ogen dicht, en jullie ademen. In de kamer staan jullie dan niet meer
##   await b.dicht()                         weer naar de kamer, met het deurtje op een kier. b.dicht(false) = het deurtje dicht
## Een tik op het bed is een tik op `verfkast`: await r.tik("verfkast").

## En elke keer dat het kind er binnenkomt, in de functie van de plek:
##   Bed.nacht(r)                            het is nacht buiten het raam, het fornuis gloeit na, de oude verfkast is je bed, en er zit niemand meer in de kast of in de mand te giechelen

const TOP := 30.0                      ## de rij van de plek waar de platen beginnen
const HAAK := Vector2(135, 58)
const VEER := Vector2(222, 178)
const JIJ := Vector2(98, 188)          ## daar ligt je kop, op het grote kussen ...
const STIP := Vector2(202, 189)        ## ... en die van haar, op het kleine
const KOMT_S := 0.35

var r: Regie
var _t := 0.0
var _wat := ""
var _erin := 0.0                       ## 0 = leeg, 1 = jullie liggen erin

static func nacht(regie: Regie, stand := "dicht") -> void:
	regie.beeld("raam", "raam#nacht")
	regie.beeld("fornuis", "fornuis#gloeit", true)
	regie.beeld("verfkast", "bedstee#" + stand)
	regie.beeld("mand", "mand#0")
	regie.beeld("glans_stof", "")                             # stofjes zie je alleen in de zon
	for g: String in ["raam", "verfkast", "mand"]: regie.geen_grapje(g)

static func open(regie: Regie, wat := "") -> Control:
	var b: Control = load("res://plekken/werkplaats/bed.gd").new()
	b.r = regie
	b._wat = wat
	b.name = "bed"
	b.z_index = 4010                    # voor alles wat er in de kamer staat en hangt, ook voor de letters op de borden en de werktafel
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b.position = Vector2(-60, -120)    # ook op een lange telefoon en een tablet is de kamer eromheen donker
	b.size = Vector2(390, 620)
	if not regie.op_plek(): return b
	regie.beeld("verfkast", "bedstee#open")
	regie.hoor("beddeurtje_open")
	await regie.pauze(0.5)
	if not regie.op_plek(): return b
	regie.wereld.toneel().add_child(b)
	await b._zacht(0.0, 1.0)
	return b

func erin() -> void:
	if not is_inside_tree(): return
	r.hoor("plof")
	for id: String in ["speler", "maatje"]: if r.op_plek() and r.wereld.dier(id) != null: r.wereld.dier(id).visible = false
	if Hoofd.rust: _erin = 1.0
	else:
		var t := create_tween()
		t.tween_property(self, "_erin", 1.0, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await r.tot(func() -> bool: return not t.is_running(), 1.5)
	queue_redraw()
	await r.pauze(0.4)

func dicht(op_een_kier := true) -> void:
	if not is_inside_tree(): return
	r.beeld("verfkast", "bedstee#kier" if op_een_kier else "bedstee#dicht")
	r.hoor("beddeurtje_dicht")
	await _zacht(1.0, 0.0)
	queue_free()

func _zacht(van: float, naar: float) -> void:
	modulate.a = naar
	if Hoofd.rust: return
	modulate.a = van
	var t := create_tween()
	t.tween_property(self, "modulate:a", naar, KOMT_S)
	await r.tot(func() -> bool: return not t.is_running(), 1.0)

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _gui_input(e: InputEvent) -> void: if Scherm.is_tik(e) and r.op_plek(): r.wereld.getikt.emit("verfkast")

func _teken(vel: String, naam: String, p: Vector2, tint := Color.WHITE) -> void:
	var q: Platen.Plaat = Platen.ding("werkplaats", naam) if vel == "" else Platen.plaat(vel, naam)
	if q != null: draw_texture(q.tex, (p - position + q.schuif).round(), tint)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.07, 0.07, 0.17, 0.86))
	var hout := Platen.ding("werkplaats", "bedhout")        # boven en onder de nis gaat de kast door
	if hout != null: for q: Array in [[0.0, -120.0], [150.0, 250.0]]: draw_texture_rect_region(hout.tex.atlas, Rect2(Vector2(0, q[1]) - position, Vector2(270, 150)), Rect2(hout.tex.region.position + Vector2(0, q[0]), Vector2(270, 150)))
	_teken("", "bed", Vector2(0, TOP))
	var adem := 0 if Hoofd.rust else int(_t / 1.1) % 2
	if _wat == "krab": _teken("", "bedlamp#1" if adem == 1 else "bedlamp", HAAK)
	if _wat == "meeuw": _teken("", "bedveer", VEER)
	var warm := Color(1.0, 0.94, 0.86)
	if _erin > 0.0: for q: Array in [["konijn", JIJ, 0], [Stipje.PLAAT, STIP, 3]]:
		_teken("dieren", "%s/slaapt%s/%d" % [q[0], "AB"[(adem + int(q[2] == 3)) % 2], q[2]], q[1] + Vector2(0, 34.0 * (1.0 - _erin)), warm)
	_teken("", "beddek", Vector2(0, TOP))
