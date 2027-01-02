# SPDX-License-Identifier: GPL-3.0-or-later
extends Kiesspel
## Zon en maan (de tweede deur): er hangt een woord met Alif en Laam ervoor. Smelt de Laam (er staat geen rondje op, en de letter erna heeft het dubbel-teken), dan tikt het kind op de zon.
## Hoor je hem (er staat een rondje op), dan op de maan. Pas daarna zegt de stem het woord: het kind kijkt dus naar de tekens, en luistert niet af.

var _was := ""

## Smelt de Laam in dit woord? Dan zegt hij hier niets (gereedschap/woorden/spel.py).
static func smelt(woord: String) -> bool:
	var ls: Array = Woorden.woord(woord)["letters"]
	return ls.size() > 1 and str(ls[1]["wie"]) == "laam" and str(ls[1].get("tekst", "")) == "" and str(ls[1].get("klinker", "")) == ""

func _opgave() -> Dictionary:
	var er := vormen()
	var kan: Array = er.keys().filter(func(g: String) -> bool: return er[g].has("de") and er[g]["de"] != _was).map(func(g: String) -> String: return er[g]["de"])
	if kan.is_empty(): return {}
	var zon: Array = kan.filter(smelt)
	var maan: Array = kan.filter(func(w: String) -> bool: return not smelt(w))
	var uit: Array = zon if (randf() < 0.5 and not zon.is_empty()) or maan.is_empty() else maan
	var w: String = uit.pick_random()
	_was = w
	return {"kaarten": [{"wat": "zon"}, {"wat": "maan"}], "doel": 0 if smelt(w) else 1, "woord": w, "na": "ar/woord_" + w, "oefent": "zon_maan"}

func _boven_hoog() -> float: return minf(240.0, vrij.size.y * 0.42)
func _teken_achter() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("f6d79a"))
	draw_rect(Rect2(size.x * 0.5, 0, size.x * 0.5, size.y), Color("3b3a6e"))      # links de dag, rechts de nacht

func _teken_boven(v: Rect2) -> void:
	if not _op.has("woord"): return
	var b := Rect2(vrij.position.x + 16.0, v.position.y + 62.0, vrij.size.x - 32.0, v.size.y - 62.0)
	teken_woordbord(b, str(_op["woord"]))

func _teken_kaart(_i: int, v: Rect2, d: Dictionary) -> void:
	var m := v.get_center()
	var r := minf(v.size.x, v.size.y) * 0.36 * (1.0 + 0.12 * float(d["spring"]))
	if d["wat"] == "zon":
		for k in 12:
			var h := TAU * k / 12.0 + _t * 0.3
			draw_line(m + Vector2(cos(h), sin(h)) * r * 1.15, m + Vector2(cos(h), sin(h)) * r * 1.5, Color("ffb52e"), 6.0)
		draw_circle(m, r, Color("e0891c"))
		draw_circle(m, r - 4.0, Color("ffd35a"))
	else:
		draw_circle(m, r, Color("c9cfe8"))
		draw_circle(m, r - 4.0, Color("f4f1dc"))
		draw_circle(m + Vector2(r * 0.42, -r * 0.18), r * 0.86, Color("3b3a6e"))
		for q: Vector2 in [Vector2(-1.3, -0.9), Vector2(1.25, 0.8), Vector2(-0.9, 1.2)]: draw_rect(Rect2(m + q * r - Vector2(2, 2), Vector2(4, 4)), Color("fff6cf"))
