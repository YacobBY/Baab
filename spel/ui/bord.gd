# SPDX-License-Identifier: GPL-3.0-or-later
class_name Bord
extends Control
## Een houten bord met een Arabisch woord, van dichtbij: doffe letters, losse lichtjes, hokjes eronder en rechts de groene pijl.  (Plaatsvervanger; van: schrift.)
const KLANK := Color("1f7a72")         ## zo zeg je het: de kleur van de hokjes, overal in het spel
signal wijst(x: float)                ## hier (op het scherm) hoort Stip nu onder te staan
signal praat(ja: bool)                ## het bord zegt iets: dan is het oor dicht
signal getikt(soort: String, nr: int) ## "letter", "woord", "pijl" of "hokje"; het bord doet er zelf al iets mee
var woord := ""
var ondertitel := "hokjes"            ## hokjes regel geen
var tikbaar := true
var _standen: Array = []
func zet(woord_: String, standen := []) -> void:
	woord = woord_
	_standen = standen if not standen.is_empty() else Woorden.woord(woord)["letters"].map(func(_l: Dictionary) -> String: return "dof")
	queue_redraw()
func zet_letter(i: int, stand: String, _meteen := false) -> void:
	_standen[i] = stand
	queue_redraw()
func letter_stand(i: int) -> String: return _standen[i]
func zet_hokje(_i: int, _sterkte: float) -> void: pass
func vak(i: int) -> Rect2:
	var n := maxi(1, _standen.size())
	var b := size.x / n
	return Rect2(global_position + Vector2(size.x - (i + 1) * b, size.y * 0.2), Vector2(b, size.y * 0.5))
func lichtje_plek(i: int) -> Array[Vector2]: return [vak(i).get_center() + Vector2(0, 40)]
func wijs_letter(i: int) -> void: wijst.emit(vak(maxi(i, 0)).get_center().x)
func wijs_stuk(_k: int) -> void: pass
func wijs_niets() -> void: pass
func lees_voor(rondes: PackedStringArray = ["namen", "stukjes", "woord"]) -> bool:
	praat.emit(true)
	for r in rondes: await get_tree().create_timer(0.01 if Hoofd.rust else 0.6).timeout
	praat.emit(false)
	return true
func stop_voorlezen() -> void: pass
func toon_plaatje(_naam: String) -> void: pass
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("a8713f"))
	draw_rect(Rect2(Vector2.ZERO, size).grow(-6), Color("f3dfb8"))
	var w := Woorden.woord(woord)
	if w.is_empty(): return
	draw_string(Hoofd.ARABISCH, Vector2(10, size.y * 0.6), w["teken"], HORIZONTAL_ALIGNMENT_CENTER, size.x - 20, 90, Color("4b3f52"), TextServer.JUSTIFICATION_NONE, TextServer.DIRECTION_RTL)
