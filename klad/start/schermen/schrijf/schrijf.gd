# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## De eerste bladzijde: een letter overtrekken met je vinger. Bovenaan de letter en eronder hoe je hem zegt.
const RIJ := [["ب", "baa"], ["ت", "taa"], ["ن", "noen"]]
var nr := 0
var _vlak := TekenVlak.new()
var _kop := Label.new()
var _onder := Label.new()

func begin(_g: Dictionary) -> void:
	for l: Label in [_kop, _onder]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(l)
	_kop.add_theme_font_override("font", Hoofd.ARABISCH)
	_kop.add_theme_font_size_override("font_size", 72)
	_onder.theme_type_variation = "Kop"
	add_child(_vlak)
	resized.connect(_leg)
	_leg()
	while is_inside_tree():
		_kop.text = RIJ[nr][0]
		_onder.text = RIJ[nr][1]
		_vlak.vraag(RIJ[nr][0], "over")
		if OS.is_debug_build(): _zeg_punten.call_deferred()
		await _vlak.klaar
		print("[start] geschreven ", RIJ[nr][1])
		if not is_inside_tree(): return
		await get_tree().create_timer(0.9).timeout
		nr = (nr + 1) % RIJ.size()

func _leg() -> void:
	var v := veilig()
	_kop.position = Vector2(v.position.x, v.position.y + 6.0)
	_kop.size = Vector2(v.size.x, 120.0)
	_onder.position = Vector2(v.position.x, v.position.y + 122.0)
	_onder.size = Vector2(v.size.x, 36.0)
	_vlak.size = Vector2(minf(v.size.x - 20.0, 440.0), minf(v.size.y - 190.0, 440.0))
	_vlak.position = Vector2(v.get_center().x - _vlak.size.x * 0.5, v.position.y + 176.0)

func _draw() -> void: draw_rect(Rect2(Vector2.ZERO, size), Stijl.LUCHT)

## Alleen voor de proef: waar de streken op het scherm liggen, zodat een script er een vinger langs kan halen.
func _zeg_punten() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var uit := []
	for i in _vlak._punt.size():
		if i == 0 or _vlak._streek[i] != _vlak._streek[i - 1]: uit.append([])
		var p := _vlak.position + _vlak._punt[i]
		uit[-1].append([roundi(p.x), roundi(p.y)])
	print("[punten] ", JSON.stringify(uit))
