# SPDX-License-Identifier: GPL-3.0-or-later
class_name Blad
extends Control
## Het blad van de zesde deur (docs/REEKS.md): de zinnen van een stukje tekst onder elkaar, elk met eronder hoe je hem zegt. De zin die de stem nu leest licht op; wat nog
## komt is dof.
##   var b := Blad.new()      b.zet(["man_fataha_l_baab", "dachalat_ranaa_l_bajt"])      b.licht(0)      b.licht(-1)  (geen: alles even helder)

const PX := PixelVak.PX
const RAND := 14.0
const LATIJN := 17                     ## zo groot staat de regel eronder: het Arabisch is waar het om gaat

var zinnen: Array = []
var nu := -1

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func zet(ids: Array) -> void:
	zinnen = ids
	queue_redraw()
func licht(i: int) -> void:
	nu = i
	queue_redraw()

## De lettermaat waarmee de langste zin nog past: alle zinnen even groot.
func maat() -> int:
	if zinnen.is_empty(): return 1
	var rij := _rij()
	var m := 99
	for id: String in zinnen: m = mini(m, Schrift.woord(id).past(Vector2(size.x - 2.0 * RAND, rij - LATIJN - 7.0) / PX))
	return maxi(1, m)
func _rij() -> float: return (size.y - 2.0 * RAND) / maxi(1, zinnen.size())
func vak(i: int) -> Rect2: return Rect2(RAND, RAND + i * _rij(), size.x - 2.0 * RAND, _rij())

func _draw() -> void:
	if size.y < 60.0 or zinnen.is_empty(): return
	var alles := Rect2(Vector2.ZERO, size)
	draw_rect(alles.grow(3.0), Color("6b4630"))
	draw_rect(alles, Color("4a4468"))
	draw_rect(alles.grow(3.0), Color("8a6244"), false, 2.0)
	var m := maat()
	for i in zinnen.size():
		var v := vak(i)
		var helder := 1.0 if nu < 0 or i == nu else 0.85 if i < nu else 0.4
		if i == nu: draw_rect(v.grow_individual(RAND - 4.0, -2.0, RAND - 4.0, -2.0), Color(1.0, 0.9, 0.5, 0.14))
		var tex := Schrift.woord(str(zinnen[i])).beeld(m, "goud")
		var g := Vector2(tex.get_size()) * PX
		draw_texture_rect(tex, Rect2(Vector2(v.end.x - g.x, v.position.y + (v.size.y - LATIJN - 5.0 - g.y) * 0.5).round(), g), false, Color(1, 1, 1, helder))
		var tekst := str(Woorden.woord(str(zinnen[i]))["latijn"])
		var b := Stijl.KNOP.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, LATIJN).x
		draw_string(Stijl.KNOP, Vector2(v.end.x - b, v.end.y - 5.0).round(), tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, LATIJN, Color(1.0, 0.94, 0.78, helder))
