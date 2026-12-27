# SPDX-License-Identifier: GPL-3.0-or-later
class_name Spelerplaatje
extends Button
## Het plaatje van een profiel: de kop van een dier uit het spel, op een rond stukje papier. Een kind kan niet lezen; zijn dier herkent het wel.
##   Spelerplaatje.maak("leeuw")          een rond knopje van 48 bij 48;  .dier = "haan" zet er een ander dier op;  .aan = true: dit is het gekozen dier (een gouden rand)
##   Spelerplaatje.plaat("leeuw")         alleen de kop, als textuur: voor op een gewone knop
## De dieren zelf staan in Staat.DIEREN. Hun koppen komen uit beeld/portretten, en zitten in het eerste pakket (gereedschap/spel/splits.py): het beginscherm heeft ze meteen nodig.

const MAAT := 48.0
const PORTRET := {"kat": "baba", "olifant": "nabil", "leeuw": "leeuw", "haan": "haan", "beer": "beer", "wasbeer": "wasbeer", "gans": "bakker", "schildpad": "wachter"}      ## van welk dier uit het spel de kop is
const KOP := 88.0                      ## zoveel beeldpunten van het portret, van boven af: de kop, zonder de schouders

var dier := "kat":
	set(v):
		dier = v
		queue_redraw()
var aan := false:
	set(v):
		aan = v
		queue_redraw()

static func maak(dier_: String, naam := "") -> Spelerplaatje:
	var k := Spelerplaatje.new()
	k.dier = dier_
	k.name = naam if naam != "" else "dier_" + dier_
	k.flat = true
	k.focus_mode = Control.FOCUS_NONE
	k.custom_minimum_size = Vector2(MAAT, MAAT)
	k.size = Vector2(MAAT, MAAT)
	k.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for w: String in ["normal", "hover", "pressed", "focus", "disabled"]: k.add_theme_stylebox_override(w, StyleBoxEmpty.new())
	return k

## De kop van dit dier, of null als zijn plaat er niet is.
static func plaat(dier_: String) -> AtlasTexture:
	var p: String = PORTRET.get(dier_, "")
	for g: String in ["blij", "neutraal"]: if p != "" and Platen.heeft("portretten", "%s/%s/0" % [p, g]):
		var t := Platen.plaat("portretten", "%s/%s/0" % [p, g]).tex
		var kop := AtlasTexture.new()
		kop.atlas = t.atlas
		kop.region = Rect2(t.region.position, Vector2(minf(KOP, t.region.size.x), minf(KOP, t.region.size.y)))
		return kop
	return null

func _draw() -> void:
	var m := size * 0.5
	var r := minf(size.x, size.y) * 0.5 - 1.0
	draw_circle(m, r, Stijl.GEEL.darkened(0.25) if aan else Stijl.RAND)
	draw_circle(m, r - (4.0 if aan else 2.0), Stijl.GEEL.lightened(0.35) if aan else Stijl.PAPIER)
	var t := plaat(dier)
	if t == null: return
	var z := (r - 3.0) * 2.0 * 0.86                          # de kop past in het rondje
	draw_texture_rect(t, Rect2((m - Vector2(z, z) * 0.5 + Vector2(0, 1)).round(), Vector2(z, z).round()), false)
