# SPDX-License-Identifier: GPL-3.0-or-later
extends WaarSpel
## Spring, Rana! (de derde deur): er hangt een bord, "op de kist". Eronder staat de kist, met om haar heen een paar lichtjes: in, op, achter, voor. Het kind leest het bord en tikt op het
## lichtje waar Rana heen moet. Dan springt ze erheen, en zegt de stem wat er stond. Een ander lichtje schudt alleen.

var _was := ""
var _beeld := WaarBeeld.new()

func _opgave() -> Dictionary:
	var er := borden()
	var kan := er.filter(func(x: Dictionary) -> bool: return x["zin"] != _was and er.filter(func(y: Dictionary) -> bool: return y["ding"] == x["ding"]).size() >= 2)
	if kan.is_empty(): return {}
	var b: Dictionary = kan.pick_random()
	_was = b["zin"]
	if _beeld.ding != b["ding"]: _beeld.zet(b["ding"], "", true)
	var kaarten: Array = er.filter(func(x: Dictionary) -> bool: return x["ding"] == b["ding"]).map(func(x: Dictionary) -> Dictionary: return {"zin": x["zin"], "rel": x["rel"]})
	var doel_ := 0
	for i in kaarten.size(): if kaarten[i]["zin"] == b["zin"]: doel_ = i
	return {"kaarten": kaarten, "doel": doel_, "zin": b["zin"], "help": b["zegt"], "na": b["zegt"], "oefent": "spring_rana"}

func _goed(i: int) -> void:
	_beeld.zet(_beeld.ding, str(_kaarten[i]["rel"]))
	Geluid.speel("plop", -4.0)
	super(i)

func _boven_hoog() -> float: return minf(200.0, vrij.size.y * 0.3)
func _boven_vak() -> Rect2: return Rect2(vrij.position.x + 100.0, vrij.position.y + 8.0, vrij.size.x - 112.0, _boven_hoog() - 16.0)
## Het bordje met het ding erop, onder het bord met de woorden.
func _lei() -> Rect2:
	var top := vrij.position.y + _boven_hoog() + 6.0
	var m := Vector2(minf(vrij.size.x - 24.0, 460.0), vrij.end.y - top - 16.0)
	m.y = minf(m.y, m.x * 1.15)
	return Rect2(Vector2(vrij.get_center().x - m.x * 0.5, top).round(), m.round())
## Een lichtje: daar kan ze heen.
func _vak(i: int) -> Rect2:
	var v := _lei()
	var k := keer(v)
	var p: Array = WaarBeeld.DING[_beeld.ding].get(str(_kaarten[i]["rel"]), [0, -40])
	var r := maxf(24.0, 9.5 * k)
	return Rect2(voet(v) + Vector2(p[0], p[1]) * k - Vector2(r, r), Vector2(r, r) * 2.0)

func _teken_achter() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("efd9b4"))
	if doel >= 0: teken_waar(_lei(), _beeld)

func _teken_boven(v: Rect2) -> void:
	if _op.has("zin"): teken_woordbord(v, str(_op["zin"]))

func _teken_kaart(i: int, v: Rect2, d: Dictionary) -> void:
	if str(d["rel"]) == _beeld.rel and _over < 0.0 and not _beeld.springt(): return      # daar zit ze al
	var m := v.get_center()
	var r := v.size.x * 0.5 * (0.62 + 0.06 * sin(_t * 3.0 + i * 1.7) * (0.0 if Hoofd.rust else 1.0))
	draw_arc(m, r, 0.0, TAU, 28, Color(1.0, 0.94, 0.69, 0.35), 6.0)
	draw_arc(m, r, 0.0, TAU, 28, Color("fff0b0"), 2.5)
	draw_circle(m, 3.5, Color("fff0b0"))
